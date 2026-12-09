import 'dart:async';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:network_app/database/drift_database.dart';
import 'package:network_app/core/constants/link_status.dart';
import 'package:network_app/core/services/ping_monitor_service.dart';
import 'package:network_app/core/services/ping_service.dart';
import 'package:network_app/core/services/notification_service.dart';
import 'package:network_app/core/services/backup_service.dart';
import 'package:network_app/features/settings/data/datasources/settings_local_datasource.dart';
import 'package:network_app/features/settings/domain/entities/app_settings_entity.dart';
import 'package:network_app/features/links/data/datasources/link_local_datasource.dart';
import 'package:network_app/features/links/data/models/link_model.dart';

class FakePing extends PingService {
  bool reachable = false;
  String? error;
  final hosts = <String>[];
  Completer<PingResult>? pending;
  @override
  Future<PingResult> ping(String host) async {
    hosts.add(host);
    return pending == null
        ? PingResult(
            isReachable: reachable,
            latencyMs: reachable ? 10 : null,
            error: error,
          )
        : pending!.future;
  }
}

class FakeSettings extends SettingsLocalDataSource {
  bool enabled = true;
  int failureThreshold = 1, recoveryThreshold = 1;
  int concurrency = 2;
  @override
  AppSettingsEntity get cached => super.cached.copyWith(
    monitoringEnabled: enabled,
    notificationsEnabled: false,
    failureThreshold: failureThreshold,
    recoveryThreshold: recoveryThreshold,
    maxConcurrentPings: concurrency,
  );
}

void main() {
  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);
  late AppDatabase db;
  late int id;
  late FakePing ping;
  late FakeSettings settings;
  late PingMonitorService monitor;
  late LinkLocalDataSource source;
  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    id = await db.insertLink(
      LinkModel.toCompanion(
        name: 'test',
        ipAddress: '127.0.0.1',
        site: 'test',
        type: 'fiber',
        interval: 5,
        createdAt: DateTime(2020),
        notificationsEnabled: false,
      ),
    );
    ping = FakePing();
    settings = FakeSettings();
    monitor = PingMonitorService(
      database: db,
      pingService: ping,
      notificationService: NotificationService(),
      settingsDataSource: settings,
    );
    source = LinkLocalDataSource(db, () => 150);
  });
  tearDown(() async {
    if (ping.pending != null && !ping.pending!.isCompleted) {
      ping.pending!.complete(const PingResult(isReachable: true));
    }
    await monitor.stop();
    await db.close();
  });
  test('foreign keys cascade all child tables', () async {
    await monitor.checkNow(id);
    expect(await db.getActiveOutage(id), isNotNull);
    await db.deleteLink(id);
    expect(await db.select(db.pingLogs).get(), isEmpty);
    expect(await db.select(db.events).get(), isEmpty);
    expect(await db.select(db.outages).get(), isEmpty);
  });
  test(
    'editing preserves creation date and supplied notification setting',
    () async {
      await source.updateLink(
        id: id,
        name: 'edited',
        ipAddress: '127.0.0.1',
        site: 'test',
        type: 'fiber',
        interval: 30,
        notificationsEnabled: false,
      );
      final link = (await db.getLinkById(id))!;
      expect(link.createdAt.year, 2020);
      expect(link.notificationsEnabled, false);
    },
  );
  test('fresh monitor closes persisted outage after recovery', () async {
    await db.insertOutage(
      OutagesCompanion(linkId: Value(id), downTime: Value(DateTime(2020))),
    );
    ping.reachable = true;
    await monitor.checkNow(id);
    expect(await db.getActiveOutage(id), isNull);
    expect((await db.getAllEvents()).single.eventType, 'linkUp');
  });
  test('fresh offline monitor does not duplicate an outage', () async {
    await db.insertOutage(
      OutagesCompanion(linkId: Value(id), downTime: Value(DateTime(2020))),
    );
    await monitor.checkNow(id);
    expect(await db.countOutages(id), 1);
  });
  test('failure and recovery alerts require consecutive samples', () async {
    settings.failureThreshold = 3;
    settings.recoveryThreshold = 2;
    await monitor.checkNow(id);
    await monitor.checkNow(id);
    expect(await db.getActiveOutage(id), isNull);
    ping.reachable = true;
    await monitor.checkNow(id);
    ping.reachable = false;
    await monitor.checkNow(id);
    await monitor.checkNow(id);
    expect(await db.getActiveOutage(id), isNull);
    await monitor.checkNow(id);
    expect(await db.getActiveOutage(id), isNotNull);
    ping.reachable = true;
    await monitor.checkNow(id);
    expect(await db.getActiveOutage(id), isNotNull);
    await monitor.checkNow(id);
    expect(await db.getActiveOutage(id), isNull);
    expect((await db.getAllEvents()).length, 2);
  });
  test('startup disabled then enable schedules probes', () async {
    settings.enabled = false;
    await monitor.start();
    expect(monitor.isRunning, false);
    settings.enabled = true;
    await monitor.start();
    await Future<void>.delayed(const Duration(milliseconds: 100));
    expect(ping.hosts, isNotEmpty);
    expect(monitor.isRunning, true);
  });
  test('changed address schedules the new target', () async {
    ping.reachable = true;
    await monitor.start();
    await Future<void>.delayed(const Duration(milliseconds: 100));
    await source.updateLink(
      id: id,
      name: 'new',
      ipAddress: '127.0.0.2',
      site: 'test',
      type: 'fiber',
      interval: 30,
    );
    await Future<void>.delayed(const Duration(milliseconds: 400));
    expect(ping.hosts.last, '127.0.0.2');
  });
  test('stop drains a probe and discards its late result', () async {
    ping.pending = Completer<PingResult>();
    final probe = monitor.checkNow(id);
    await Future<void>.delayed(const Duration(milliseconds: 20));
    final stop = monitor.stop();
    ping.pending!.complete(const PingResult(isReachable: false));
    await Future.wait([probe, stop]);
    expect(await db.select(db.pingLogs).get(), isEmpty);
  });
  test('scheduler bounds simultaneous probes', () async {
    for (var i = 0; i < 8; i++) {
      await db.insertLink(
        LinkModel.toCompanion(
          name: '$i',
          ipAddress: '127.0.0.1',
          site: 'test',
          type: 'fiber',
          interval: 5,
        ),
      );
    }
    ping.pending = Completer<PingResult>();
    await monitor.start();
    await Future<void>.delayed(const Duration(milliseconds: 700));
    expect(ping.hosts.length, 2);
    expect(monitor.health.active, 2);
    ping.pending!.complete(const PingResult(isReachable: true, latencyMs: 1));
  });
  test('execution errors do not manufacture outages', () async {
    ping.error = 'Cannot execute ping';
    await monitor.checkNow(id);
    expect(await db.select(db.pingLogs).get(), isEmpty);
    expect(monitor.health.errors, 1);
  });
  test('indexed summaries compute sample success and stale state', () async {
    final now = DateTime.now();
    for (var i = 0; i < 4; i++) {
      await db.insertPingLog(
        PingLogsCompanion(
          linkId: Value(id),
          latency: const Value(10),
          status: Value(i == 0 ? 'offline' : 'online'),
          timestamp: Value(now.add(Duration(seconds: i))),
        ),
      );
    }
    final link = (await source.getLinks()).single;
    expect(link.uptimePercentage, 75);
    expect(link.currentStatus, LinkStatus.online);
    await db.customStatement(
      'UPDATE ping_logs SET timestamp = timestamp - 3600',
    );
    expect((await source.getLinks()).single.currentStatus, LinkStatus.stale);
    final plan = await db
        .customSelect(
          'EXPLAIN QUERY PLAN SELECT * FROM ping_logs WHERE link_id = ? ORDER BY timestamp DESC, id DESC LIMIT 1',
          variables: [Variable.withInt(id)],
        )
        .get();
    expect(
      plan.any(
        (r) =>
            r.data.values.any((v) => v.toString().contains('ping_link_time')),
      ),
      true,
    );
  });
  test('retention keeps last 500 without loading history', () async {
    await db.customStatement(
      "WITH RECURSIVE seq(n) AS (SELECT 1 UNION ALL SELECT n+1 FROM seq WHERE n<1600) INSERT INTO ping_logs(link_id,status,timestamp) SELECT $id,'online',1700000000+n FROM seq",
    );
    expect(await db.pruneOldPingLogs(keepPerLink: 500), 1100);
    expect((await db.select(db.pingLogs).get()).length, 500);
  });
  test('backup restores transactionally on the same live database', () async {
    final dir = await Directory.systemTemp.createTemp('network-backup-test');
    try {
      final backup = BackupService(
        db,
        monitor,
        databaseFile: () async => File('${dir.path}/live.db'),
      );
      await monitor.checkNow(id);
      await backup.backupTo('${dir.path}/backup.db');
      await db.updateLinkData(id, const LinksCompanion(name: Value('changed')));
      await backup.restoreFrom(
        '${dir.path}/backup.db',
        recoveryPath: '${dir.path}/recovery.db',
      );
      expect((await db.getLinkById(id))!.name, 'test');
      expect(await File('${dir.path}/recovery.db').exists(), true);
      await db.updateLinkData(
        id,
        const LinksCompanion(name: Value('still usable')),
      );
      expect((await db.getLinkById(id))!.name, 'still usable');
    } finally {
      await dir.delete(recursive: true);
    }
  });
  test('invalid backup leaves data and connection intact', () async {
    final dir = await Directory.systemTemp.createTemp(
      'network-bad-backup-test',
    );
    try {
      final bad = File('${dir.path}/bad.db');
      await bad.writeAsString('not sqlite');
      final backup = BackupService(
        db,
        monitor,
        databaseFile: () async => File('${dir.path}/live.db'),
      );
      await expectLater(backup.restoreFrom(bad.path), throwsA(anything));
      expect((await db.getLinkById(id))!.name, 'test');
    } finally {
      await dir.delete(recursive: true);
    }
  });
  test(
    'last online is the last successful probe, not a recovery event',
    () async {
      ping.reachable = true;
      await monitor.checkNow(id);
      ping.reachable = false;
      await monitor.checkNow(id);
      expect((await source.getLinkDetails(id))!.lastOnlineTime, isNotNull);
    },
  );
  test('pause persists across edits and suppresses probes', () async {
    await source.updateLink(
      id: id,
      name: 'test',
      ipAddress: '127.0.0.1',
      site: 'test',
      type: 'fiber',
      interval: 5,
      monitoringEnabled: false,
    );
    await source.updateLink(
      id: id,
      name: 'renamed',
      ipAddress: '127.0.0.1',
      site: 'test',
      type: 'fiber',
      interval: 5,
    );
    expect((await source.getLinks()).single.currentStatus, LinkStatus.paused);
    expect((await db.getLinkById(id))!.notificationsEnabled, false);
    await monitor.start();
    await Future<void>.delayed(const Duration(milliseconds: 300));
    expect(ping.hosts, isEmpty);
    await source.updateLink(
      id: id,
      name: 'test',
      ipAddress: '127.0.0.1',
      site: 'test',
      type: 'fiber',
      interval: 5,
      monitoringEnabled: true,
    );
    await Future<void>.delayed(const Duration(milliseconds: 400));
    expect(ping.hosts, isNotEmpty);
  });
  test('continuous database updates do not starve the UI stream', () async {
    var emitted = 0;
    final subscription = source.watchLinks().listen((_) => emitted++);
    for (var i = 0; i < 12; i++) {
      await db.insertPingLog(
        PingLogsCompanion(
          linkId: Value(id),
          status: const Value('online'),
          latency: const Value(1),
          timestamp: Value(DateTime.now()),
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 60));
    }
    expect(emitted, greaterThan(1));
    await subscription.cancel();
  });
  test(
    'restore rolls back if a valid SQLite file has broken references',
    () async {
      final dir = await Directory.systemTemp.createTemp(
        'network-rollback-test',
      );
      try {
        final path = '${dir.path}/bad-relations.db';
        final other = AppDatabase.forTesting(NativeDatabase(File(path)));
        await other.getAllLinks();
        await other.customStatement('PRAGMA foreign_keys=OFF');
        await other.customStatement(
          "INSERT INTO ping_logs(link_id,status,timestamp) VALUES(999,'offline',1700000000)",
        );
        await other.close();
        final backup = BackupService(
          db,
          monitor,
          databaseFile: () async => File('${dir.path}/live.db'),
        );
        await expectLater(
          backup.restoreFrom(path, recoveryPath: '${dir.path}/recovery.db'),
          throwsA(anything),
        );
        expect((await db.getLinkById(id))!.name, 'test');
        expect(await db.select(db.pingLogs).get(), isEmpty);
      } finally {
        await dir.delete(recursive: true);
      }
    },
  );
  test('legacy backup skips orphan history without modifying source', () async {
    final dir = await Directory.systemTemp.createTemp('legacy-restore-');
    try {
      final path = '${dir.path}/legacy.db';
      final old = AppDatabase.forTesting(NativeDatabase(File(path)));
      await old.getAllLinks();
      await old.customStatement('PRAGMA foreign_keys=OFF');
      await old.customStatement(
        "INSERT INTO ping_logs(link_id,status,timestamp) VALUES(999,'offline',1700000000)",
      );
      await old.customStatement('PRAGMA user_version=2');
      await old.close();
      final originalBytes = await File(path).readAsBytes();
      final service = BackupService(
        db,
        monitor,
        databaseFile: () async => File('${dir.path}/live.db'),
      );
      await service.restoreFrom(path);
      expect(await db.getAllLinks(), isEmpty);
      expect(await db.select(db.pingLogs).get(), isEmpty);
      expect(await File(service.lastRecoveryPath!).exists(), isTrue);
      expect(await File(path).readAsBytes(), originalBytes);
    } finally {
      await dir.delete(recursive: true);
    }
  });
  test('idle scheduler does not repeatedly repaint unchanged health', () async {
    await db.clearAllData();
    final updates = <MonitorHealth>[];
    final subscription = monitor.watchHealth().listen(updates.add);
    try {
      await monitor.start();
      await Future<void>.delayed(const Duration(milliseconds: 100));
      final settled = updates.length;
      await Future<void>.delayed(const Duration(milliseconds: 800));
      expect(updates.length, settled);
      await monitor.stop();
      await Future<void>.delayed(Duration.zero);
      expect(updates.last.running, isFalse);
    } finally {
      await subscription.cancel();
    }
  });
  final suppliedBackup = Platform.environment['NETWORK_APP_RESTORE_TEST_FILE'];
  if (suppliedBackup != null) {
    test('supplied backup restores into isolated database', () async {
      final dir = await Directory.systemTemp.createTemp('supplied-restore-');
      try {
        final service = BackupService(
          db,
          monitor,
          databaseFile: () async => File('${dir.path}/live.db'),
        );
        await service.restoreFrom(suppliedBackup);
        expect(await db.getAllLinks(), isNotEmpty);
        expect(
          await db.customSelect('PRAGMA foreign_key_check').get(),
          isEmpty,
        );
      } finally {
        await dir.delete(recursive: true);
      }
    });
  }
}
