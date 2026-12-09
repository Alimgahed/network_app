import 'dart:async';
import 'package:drift/drift.dart' as drift;
import 'package:network_app/core/constants/link_status.dart';
import 'package:network_app/database/drift_database.dart';
import 'package:network_app/core/services/notification_service.dart';
import 'package:network_app/core/services/ping_service.dart';
import 'package:network_app/features/events/data/models/event_model.dart';
import 'package:network_app/features/settings/data/datasources/settings_local_datasource.dart';

class MonitorHealth {
  const MonitorHealth({
    required this.running,
    required this.active,
    required this.queued,
    required this.total,
    required this.completed,
    required this.errors,
    this.lastCheck,
    this.lastError,
  });
  final bool running;
  final int active, queued, total, completed, errors;
  final DateTime? lastCheck;
  final String? lastError;
}

/// A bounded scheduler. Only one probe per link and at most N OS processes.
class PingMonitorService {
  PingMonitorService({
    required AppDatabase database,
    required PingService pingService,
    required NotificationService notificationService,
    required SettingsLocalDataSource settingsDataSource,
  }) : _db = database,
       _pingService = pingService,
       _notifications = notificationService,
       _settings = settingsDataSource;
  final AppDatabase _db;
  final PingService _pingService;
  final NotificationService _notifications;
  final SettingsLocalDataSource _settings;
  final _links = <int, Link>{};
  final _due = <int, DateTime>{};
  final _active = <int, Future<void>>{};
  final _failures = <int, int>{}, _successes = <int, int>{};
  final _health = StreamController<MonitorHealth>.broadcast();
  StreamSubscription<List<Link>>? _subscription;
  Timer? _scheduler;
  bool _running = false, _maintenance = false;
  int _generation = 0, _completed = 0, _errors = 0;
  DateTime? _lastCheck;
  String? _lastError;
  Future<void>? _pruning;
  DateTime _nextPrune = DateTime.now();
  bool get isRunning => _running;
  MonitorHealth get health => MonitorHealth(
    running: _running,
    active: _active.length,
    queued: _due.entries
        .where(
          (e) =>
              !e.value.isAfter(DateTime.now()) && !_active.containsKey(e.key),
        )
        .length,
    total: _links.length,
    completed: _completed,
    errors: _errors,
    lastCheck: _lastCheck,
    lastError: _lastError,
  );
  Stream<MonitorHealth> watchHealth() async* {
    yield health;
    yield* _health.stream;
  }

  MonitorHealth? _lastEmitted;
  void _emit() {
    if (_health.isClosed) return;
    final next = health;
    final previous = _lastEmitted;
    if (previous != null &&
        previous.running == next.running &&
        previous.active == next.active &&
        previous.queued == next.queued &&
        previous.total == next.total &&
        previous.completed == next.completed &&
        previous.errors == next.errors &&
        previous.lastCheck == next.lastCheck &&
        previous.lastError == next.lastError) {
      return;
    }
    _lastEmitted = next;
    _health.add(next);
  }

  void _error(Object error) {
    _errors++;
    _lastError = error.toString();
    _emit();
  }

  Future<void> start() async {
    if (_maintenance || !_settings.cached.monitoringEnabled || _running) return;
    _running = true;
    final generation = ++_generation;
    try {
      final links = await _db.getAllLinks();
      if (!_running || generation != _generation) return;
      _sync(links);
      _subscription = _db.watchAllLinks().listen(
        _sync,
        onError: (Object e) => _error(e),
      );
      _scheduler = Timer.periodic(
        const Duration(milliseconds: 250),
        (_) => _tick(),
      );
      _tick();
    } catch (e) {
      _running = false;
      _error(e);
      rethrow;
    }
  }

  void _sync(List<Link> links) {
    if (!_running) return;
    final incoming = {for (final link in links) link.id: link};
    for (final id
        in _links.keys.where((id) => !incoming.containsKey(id)).toList()) {
      _due.remove(id);
      _failures.remove(id);
      _successes.remove(id);
    }
    var offset = 0;
    for (final link in links) {
      final previous = _links[link.id];
      if (!link.monitoringEnabled) {
        _due.remove(link.id);
        _failures.remove(link.id);
        _successes.remove(link.id);
        continue;
      }
      if (previous == null ||
          !previous.monitoringEnabled ||
          previous.ipAddress != link.ipAddress ||
          previous.interval != link.interval) {
        _due[link.id] = DateTime.now().add(
          Duration(milliseconds: offset++ * 30),
        );
        _failures.remove(link.id);
        _successes.remove(link.id);
      }
    }
    _links
      ..clear()
      ..addAll(incoming);
    _emit();
  }

  Future<void> stop() async {
    _running = false;
    ++_generation;
    _scheduler?.cancel();
    _scheduler = null;
    final subscription = _subscription;
    _subscription = null;
    await subscription?.cancel();
    _pingService.cancelAll();
    await Future.wait(_active.values.toList());
    await _pruning;
    _due.clear();
    _links.clear();
    _failures.clear();
    _successes.clear();
    _emit();
  }

  /// Serializes backup/restore/clear with probes, including manual checks.
  Future<T> maintenance<T>(Future<T> Function() action) async {
    if (_maintenance) {
      throw StateError('Database maintenance is already running');
    }
    _maintenance = true;
    final resume = _running;
    try {
      await stop();
      return await action();
    } finally {
      _maintenance = false;
      if (resume && _settings.cached.monitoringEnabled) await start();
    }
  }

  void _tick() {
    if (!_running || _maintenance || !_settings.cached.monitoringEnabled) {
      return;
    }
    final now = DateTime.now();
    final pending = _due.entries.where((e) => !e.value.isAfter(now)).toList()
      ..sort((a, b) => a.value.compareTo(b.value));
    for (final entry in pending) {
      if (_active.length >= _settings.cached.maxConcurrentPings) break;
      final link = _links[entry.key];
      if (link == null || _active.containsKey(link.id)) continue;
      _due[link.id] = now.add(
        Duration(seconds: link.interval < 5 ? 5 : link.interval),
      );
      unawaited(_launch(link));
    }
    if (_pruning == null && !now.isBefore(_nextPrune)) {
      _nextPrune = now.add(const Duration(hours: 1));
      _pruning = _db
          .pruneOldPingLogs(keepPerLink: _settings.cached.keepPingSamples)
          .then<void>((_) {})
          .catchError((Object e) => _error(e))
          .whenComplete(() => _pruning = null);
    }
    _emit();
  }

  Future<void> checkNow(int linkId) async {
    if (_maintenance) throw StateError('Database maintenance is running');
    final existing = _active[linkId];
    if (existing != null) return existing;
    if (_active.length >= _settings.cached.maxConcurrentPings) {
      throw StateError('All probe slots are busy. Try again shortly.');
    }
    final generation = _generation;
    final link = await _db.getLinkById(linkId);
    if (link == null || _maintenance || generation != _generation) return;
    if (!link.monitoringEnabled) {
      throw StateError('Resume monitoring for this link first');
    }
    // Recheck after the asynchronous lookup.
    if (_active.containsKey(linkId)) return _active[linkId];
    if (_active.length >= _settings.cached.maxConcurrentPings) {
      throw StateError('All probe slots are busy');
    }
    await _launch(link);
  }

  Future<void> _launch(Link link) {
    final generation = _generation;
    final future = _probe(link, generation)
        .catchError((Object e) => _error(e))
        .whenComplete(() {
          _active.remove(link.id);
          _emit();
        });
    _active[link.id] = future;
    _emit();
    return future;
  }

  Future<void> _probe(Link original, int generation) async {
    final result = await _pingService.ping(original.ipAddress);
    if (generation != _generation || _maintenance) return;
    if (result.error != null) {
      _error(result.error!);
      return;
    }
    String? event;
    Link? current;
    final now = DateTime.now();
    await _db.transaction(() async {
      current = await _db.getLinkById(original.id);
      if (current == null ||
          !current!.monitoringEnabled ||
          current!.ipAddress != original.ipAddress ||
          current!.interval != original.interval ||
          generation != _generation) {
        return;
      }
      final status = !result.isReachable
          ? LinkStatus.offline
          : (result.latencyMs ?? 0) > _settings.cached.highLatencyThresholdMs
          ? LinkStatus.highLatency
          : LinkStatus.online;
      await _db.insertPingLog(
        PingLogsCompanion(
          linkId: drift.Value(original.id),
          latency: drift.Value(result.latencyMs),
          status: drift.Value(status.name),
          timestamp: drift.Value(now),
        ),
      );
      final outage = await _db.getActiveOutage(original.id);
      if (!result.isReachable) {
        _successes[original.id] = 0;
        final count = (_failures[original.id] ?? 0) + 1;
        _failures[original.id] = count;
        if (outage == null && count >= _settings.cached.failureThreshold) {
          await _db.insertOutage(
            OutagesCompanion(
              linkId: drift.Value(original.id),
              downTime: drift.Value(now),
            ),
          );
          event = 'linkDown';
        }
      } else {
        _failures[original.id] = 0;
        final count = (_successes[original.id] ?? 0) + 1;
        _successes[original.id] = count;
        if (outage != null && count >= _settings.cached.recoveryThreshold) {
          await _db.closeOutage(
            outage.id,
            now,
            now.difference(outage.downTime).inSeconds.clamp(0, 2147483647),
          );
          event = 'linkUp';
        }
      }
      if (event != null) {
        await _db.insertEvent(
          EventModel.toCompanion(
            linkId: original.id,
            eventType: event!,
            message:
                '${current!.name} (${current!.ipAddress}) ${event == 'linkDown' ? 'went offline' : 'is back online'}',
          ),
        );
      }
      _completed++;
      _lastCheck = now;
    });
    if (event != null &&
        current!.notificationsEnabled &&
        _settings.cached.notificationsEnabled) {
      try {
        if (event == 'linkDown') {
          await _notifications.showLinkDown(
            linkName: current!.name,
            ipAddress: current!.ipAddress,
          );
        } else {
          await _notifications.showLinkUp(
            linkName: current!.name,
            ipAddress: current!.ipAddress,
          );
        }
      } catch (e) {
        _error(e);
      }
    }
  }
}
