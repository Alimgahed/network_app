import 'dart:io';
import 'package:network_app/core/utils/ll_order_parser.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:network_app/database/tables/events_table.dart';
import 'package:network_app/database/tables/links_table.dart';
import 'package:network_app/database/tables/outages_table.dart';
import 'package:network_app/database/tables/ping_logs_table.dart';
part 'drift_database.g.dart';

/// Application SQLite database managed by Drift.
@DriftDatabase(tables: [Links, PingLogs, Events, Outages])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  AppDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 5;

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onCreate: (Migrator m) async {
        await m.createAll();
        await _createIndexes();
      },
      onUpgrade: (Migrator m, int from, int to) async {
        if (from < 5) {
          await m.addColumn(links, links.branchName);
          await m.addColumn(links, links.branchLlOrder);
          await m.addColumn(links, links.stationName);
          await m.addColumn(links, links.stationLlOrder);
        }
        if (from < 2) {
          await m.addColumn(links, links.notificationsEnabled);
        }
        if (from < 4) {
          await m.addColumn(links, links.monitoringEnabled);
        }
        if (from < 3) {
          // Repair orphan rows left by older connections without FK enforcement.
          for (final table in ['ping_logs', 'events', 'outages']) {
            await customStatement(
              'DELETE FROM $table WHERE link_id NOT IN (SELECT id FROM links)',
            );
          }
          // Old monitor restarts could open the same outage more than once.
          await customStatement(
            'DELETE FROM outages WHERE up_time IS NULL AND id NOT IN (SELECT MIN(id) FROM outages WHERE up_time IS NULL GROUP BY link_id)',
          );
          await _createIndexes();
        }
      },
      beforeOpen: (_) async {
        await customStatement('PRAGMA foreign_keys = ON');
        await customStatement('PRAGMA busy_timeout = 5000');
        await populateMissingLlOrders();
      },
    );
  }

  /// Populate only missing identifiers from explicit existing notes.
  Future<int> populateMissingLlOrders() async {
    final rows = await customSelect(
      "SELECT id, notes FROM links WHERE trim(branch_ll_order) = '' AND notes != ''",
    ).get();
    var updated = 0;
    for (final row in rows) {
      final order = LlOrderParser.fromNotes(row.read<String>('notes'));
      if (order.isEmpty) continue;
      updated += await customUpdate(
        "UPDATE links SET branch_ll_order = ? WHERE id = ? AND trim(branch_ll_order) = ''",
        variables: [
          Variable.withString(order),
          Variable.withInt(row.read<int>('id')),
        ],
        updates: {links},
      );
    }
    return updated;
  }

  Future<void> _createIndexes() async {
    for (final sql in [
      'CREATE INDEX IF NOT EXISTS ping_link_time ON ping_logs(link_id, timestamp DESC, id DESC)',
      'CREATE INDEX IF NOT EXISTS event_time ON events(timestamp DESC, id DESC)',
      'CREATE INDEX IF NOT EXISTS event_link_time ON events(link_id, timestamp DESC)',
      'CREATE INDEX IF NOT EXISTS outage_link_time ON outages(link_id, down_time DESC)',
      'CREATE UNIQUE INDEX IF NOT EXISTS one_open_outage ON outages(link_id) WHERE up_time IS NULL',
    ]) {
      await customStatement(sql);
    }
  }

  // --- Links ---

  Future<List<Link>> getAllLinks() => select(links).get();

  Stream<List<Link>> watchAllLinks() => select(links).watch();

  Future<Link?> getLinkById(int id) =>
      (select(links)..where((l) => l.id.equals(id))).getSingleOrNull();

  Future<int> insertLink(LinksCompanion link) => into(links).insert(link);

  Future<int> updateLinkData(int id, LinksCompanion companion) =>
      (update(links)..where((l) => l.id.equals(id))).write(companion);

  Future<int> deleteLink(int id) =>
      (delete(links)..where((l) => l.id.equals(id))).go();

  // --- Ping Logs ---

  Future<int> insertPingLog(PingLogsCompanion log) =>
      into(pingLogs).insert(log);

  Future<PingLog?> getLatestPingLog(int linkId) =>
      (select(pingLogs)
            ..where((p) => p.linkId.equals(linkId))
            ..orderBy([
              (p) => OrderingTerm.desc(p.timestamp),
              (p) => OrderingTerm.desc(p.id),
            ])
            ..limit(1))
          .getSingleOrNull();

  Stream<PingLog?> watchLatestPingLog(int linkId) =>
      (select(pingLogs)
            ..where((p) => p.linkId.equals(linkId))
            ..orderBy([
              (p) => OrderingTerm.desc(p.timestamp),
              (p) => OrderingTerm.desc(p.id),
            ])
            ..limit(1))
          .watchSingleOrNull();

  Future<double?> getAverageLatency(int linkId, {int limit = 100}) async {
    final logs =
        await (select(pingLogs)
              ..where((p) => p.linkId.equals(linkId) & p.latency.isNotNull())
              ..orderBy([
                (p) => OrderingTerm.desc(p.timestamp),
                (p) => OrderingTerm.desc(p.id),
              ])
              ..limit(limit))
            .get();
    if (logs.isEmpty) return null;
    final sum = logs.fold<double>(0, (acc, log) => acc + (log.latency ?? 0));
    return sum / logs.length;
  }

  /// Bounded batches keep retention work off the UI and limit write locks.
  Future<int> pruneOldPingLogs({int keepPerLink = 10000}) async {
    if (keepPerLink < 500) throw ArgumentError('Keep at least 500 samples');
    var deleted = 0;
    for (final link in await getAllLinks()) {
      int batch;
      do {
        batch = await customUpdate(
          'DELETE FROM ping_logs WHERE id IN (SELECT id FROM ping_logs WHERE link_id = ? ORDER BY timestamp DESC, id DESC LIMIT 1000 OFFSET ?)',
          variables: [Variable.withInt(link.id), Variable.withInt(keepPerLink)],
          updates: {pingLogs},
        );
        deleted += batch;
        await Future<void>.delayed(Duration.zero);
      } while (batch == 1000);
    }
    return deleted;
  }

  /// One indexed query for the list; no history rows are transferred to Dart.
  Future<List<QueryRow>> getLinkSummaries({int? linkId}) => customSelect(
    """
    SELECT l.*, p.status AS ping_status, p.latency AS ping_latency,
      p.timestamp AS ping_timestamp,
      (SELECT AVG(CASE WHEN status IN ('online', 'highLatency') THEN 100.0 ELSE 0.0 END)
       FROM (SELECT status FROM ping_logs WHERE link_id = l.id AND status != 'unknown' ORDER BY timestamp DESC, id DESC LIMIT 500)) AS success_rate
    FROM links l LEFT JOIN ping_logs p ON p.id = (
      SELECT id FROM ping_logs WHERE link_id = l.id ORDER BY timestamp DESC, id DESC LIMIT 1
    )
    ${linkId == null ? '' : 'WHERE l.id = ?'}
    """,
    variables: [if (linkId != null) Variable.withInt(linkId)],
    readsFrom: {links, pingLogs},
  ).get();

  Future<DateTime?> getLastSuccessfulPing(int linkId) async {
    final row =
        await (select(pingLogs)
              ..where(
                (p) =>
                    p.linkId.equals(linkId) &
                    p.status.isIn(['online', 'highLatency']),
              )
              ..orderBy([
                (p) => OrderingTerm.desc(p.timestamp),
                (p) => OrderingTerm.desc(p.id),
              ])
              ..limit(1))
            .getSingleOrNull();
    return row?.timestamp;
  }

  // --- Events ---

  Future<int> insertEvent(EventsCompanion event) => into(events).insert(event);

  Future<List<Event>> getAllEvents({int? limit}) {
    final query = select(events)
      ..orderBy([(e) => OrderingTerm.desc(e.timestamp)]);
    if (limit != null) {
      query.limit(limit);
    }
    return query.get();
  }

  Stream<List<Event>> watchAllEvents({int? limit}) {
    final query = select(events)
      ..orderBy([(e) => OrderingTerm.desc(e.timestamp)]);
    if (limit != null) {
      query.limit(limit);
    }
    return query.watch();
  }

  Future<List<Event>> getEventsByLinkId(int linkId) =>
      (select(events)
            ..where((e) => e.linkId.equals(linkId))
            ..orderBy([(e) => OrderingTerm.desc(e.timestamp)]))
          .get();

  // --- Outages ---

  Future<int> insertOutage(OutagesCompanion outage) =>
      into(outages).insert(outage);

  Future<int> closeOutage(int outageId, DateTime upTime, int durationSeconds) =>
      (update(outages)..where((o) => o.id.equals(outageId))).write(
        OutagesCompanion(
          upTime: Value(upTime),
          duration: Value(durationSeconds),
        ),
      );

  Future<Outage?> getActiveOutage(int linkId) =>
      (select(outages)
            ..where((o) => o.linkId.equals(linkId) & o.upTime.isNull())
            ..orderBy([(o) => OrderingTerm.desc(o.downTime)])
            ..limit(1))
          .getSingleOrNull();

  Future<int> countOutages(int linkId) async {
    final count = outages.id.count();
    final row =
        await (selectOnly(outages)
              ..addColumns([count])
              ..where(outages.linkId.equals(linkId)))
            .getSingle();
    return row.read(count) ?? 0;
  }

  Future<List<Outage>> getOutagesByLinkId(int linkId) =>
      (select(outages)
            ..where((o) => o.linkId.equals(linkId))
            ..orderBy([(o) => OrderingTerm.desc(o.downTime)]))
          .get();

  // --- Database Management ---

  Future<void> clearAllData() async {
    await transaction(() async {
      await delete(pingLogs).go();
      await delete(events).go();
      await delete(outages).go();
      await delete(links).go();
    });
  }
}

Future<File> getDatabaseFile() async {
  final dir = await getApplicationSupportDirectory();
  return File(p.join(dir.path, 'network_monitor.db'));
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final file = await getDatabaseFile();
    return NativeDatabase.createInBackground(file);
  });
}
