import 'dart:async';

import 'package:drift/drift.dart' as drift;
import 'package:network_app/core/constants/link_status.dart';
import 'package:network_app/database/drift_database.dart';
import 'package:network_app/core/services/notification_service.dart';
import 'package:network_app/core/services/ping_service.dart';
import 'package:network_app/core/utils/enum_extensions.dart';
import 'package:network_app/features/events/data/models/event_model.dart';
import 'package:network_app/features/settings/data/datasources/settings_local_datasource.dart';

/// Background engine that pings all configured links on their intervals.
class PingMonitorService {
  PingMonitorService({
    required AppDatabase database,
    required PingService pingService,
    required NotificationService notificationService,
    required SettingsLocalDataSource settingsDataSource,
  })  : _db = database,
        _pingService = pingService,
        _notificationService = notificationService,
        _settings = settingsDataSource;

  final AppDatabase _db;
  final PingService _pingService;
  final NotificationService _notificationService;
  final SettingsLocalDataSource _settings;

  final Map<int, Timer> _timers = {};
  final Map<int, LinkStatus> _lastKnownStatus = {};
  final Set<int> _activePings = {};
  bool _running = false;

  bool get isRunning => _running;

  /// Starts monitoring all links and reacts to link list changes.
  Future<void> start() async {
    if (_running) return;
    _running = true;
    await _refreshTimers();
    _db.watchAllLinks().listen((_) => _refreshTimers());
  }

  void stop() {
    _running = false;
    for (final timer in _timers.values) {
      timer.cancel();
    }
    _timers.clear();
  }

  Future<void> _refreshTimers() async {
    if (!_running) return;
    final settings = _settings.cached;
    if (!settings.monitoringEnabled) {
      for (final timer in _timers.values) {
        timer.cancel();
      }
      _timers.clear();
      return;
    }

    final links = await _db.getAllLinks();
    final activeIds = links.map((l) => l.id).toSet();

    final toRemove = _timers.keys.where((id) => !activeIds.contains(id)).toList();
    for (final id in toRemove) {
      _timers.remove(id)?.cancel();
      _lastKnownStatus.remove(id);
    }

    for (final link in links) {
      if (_timers.containsKey(link.id)) continue;
      _scheduleLink(link.id, link.interval, link.ipAddress, link.name);
    }
  }

  void _scheduleLink(int linkId, int intervalSeconds, String ip, String name) {
    _timers[linkId]?.cancel();
    _timers[linkId] = Timer.periodic(
      Duration(seconds: intervalSeconds),
      (_) => _pingLink(linkId, ip, name),
    );
    unawaited(_pingLink(linkId, ip, name));
  }

  /// Runs an immediate ping check for a single link (manual "Check Now").
  Future<void> checkNow(int linkId) async {
    final link = await _db.getLinkById(linkId);
    if (link == null) return;
    await _pingLink(link.id, link.ipAddress, link.name, force: true);
  }

  Future<void> _pingLink(
    int linkId,
    String ip,
    String name, {
    bool force = false,
  }) async {
    if (!force && (!_running || !_settings.cached.monitoringEnabled)) return;

    if (_activePings.contains(linkId)) return;
    _activePings.add(linkId);

    try {
      final result = await _pingService.ping(ip);
      final threshold = _settings.cached.highLatencyThresholdMs;

      LinkStatus status;
      if (!result.isReachable) {
        status = LinkStatus.offline;
      } else if (result.latencyMs != null && result.latencyMs! > threshold) {
        status = LinkStatus.highLatency;
      } else {
        status = LinkStatus.online;
      }

      await _db.insertPingLog(
        PingLogsCompanion(
          linkId: drift.Value(linkId),
          latency: drift.Value(result.latencyMs),
          status: drift.Value(status.name),
          timestamp: drift.Value(DateTime.now()),
        ),
      );

      final previous = _lastKnownStatus[linkId];
      if (previous != null && previous != status) {
        _lastKnownStatus[linkId] = status;
        await _handleStatusChange(
          linkId: linkId,
          linkName: name,
          ip: ip,
          previous: previous,
          current: status,
        );
      } else if (previous == null && status == LinkStatus.offline) {
        _lastKnownStatus[linkId] = status;
        await _handleStatusChange(
          linkId: linkId,
          linkName: name,
          ip: ip,
          previous: LinkStatus.unknown,
          current: status,
        );
      } else {
        _lastKnownStatus[linkId] = status;
      }
    } finally {
      _activePings.remove(linkId);
    }
  }

  Future<void> _handleStatusChange({
    required int linkId,
    required String linkName,
    required String ip,
    required LinkStatus previous,
    required LinkStatus current,
  }) async {
    final link = await _db.getLinkById(linkId);
    if (link == null) return;

    final wasReachable = previous.isReachable;
    final isReachable = current.isReachable;
    final shouldNotify = _settings.cached.notificationsEnabled && link.notificationsEnabled;
    final isInitialOffline = previous == LinkStatus.unknown && current == LinkStatus.offline;

    if ((wasReachable && !isReachable) || isInitialOffline) {
      await _db.insertOutage(
        OutagesCompanion(
          linkId: drift.Value(linkId),
          downTime: drift.Value(DateTime.now()),
        ),
      );
      await _db.insertEvent(
        EventModel.toCompanion(
          linkId: linkId,
          eventType: EventType.linkDown.name,
          message: '$linkName ($ip) went offline',
        ),
      );
      if (shouldNotify) {
        await _notificationService.showLinkDown(
          linkName: linkName,
          ipAddress: ip,
        );
      }
    } else if (!wasReachable && isReachable) {
      final activeOutage = await _db.getActiveOutage(linkId);
      if (activeOutage != null) {
        final now = DateTime.now();
        final duration = now.difference(activeOutage.downTime).inSeconds;
        await _db.closeOutage(activeOutage.id, now, duration);
      }
      await _db.insertEvent(
        EventModel.toCompanion(
          linkId: linkId,
          eventType: EventType.linkUp.name,
          message: '$linkName ($ip) is back online',
        ),
      );
      if (shouldNotify) {
        await _notificationService.showLinkUp(
          linkName: linkName,
          ipAddress: ip,
        );
      }
    }
  }
}
