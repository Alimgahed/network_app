import 'dart:io';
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
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onCreate: (Migrator m) async {
        await m.createAll();
      },
      onUpgrade: (Migrator m, int from, int to) async {
        if (from < 2) {
          await m.addColumn(links, links.notificationsEnabled);
        }
      },
    );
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
            ..orderBy([(p) => OrderingTerm.desc(p.timestamp)])
            ..limit(1))
          .getSingleOrNull();

  Stream<PingLog?> watchLatestPingLog(int linkId) =>
      (select(pingLogs)
            ..where((p) => p.linkId.equals(linkId))
            ..orderBy([(p) => OrderingTerm.desc(p.timestamp)])
            ..limit(1))
          .watchSingleOrNull();

  Future<double?> getAverageLatency(int linkId, {int limit = 100}) async {
    final logs =
        await (select(pingLogs)
              ..where((p) => p.linkId.equals(linkId) & p.latency.isNotNull())
              ..orderBy([(p) => OrderingTerm.desc(p.timestamp)])
              ..limit(limit))
            .get();
    if (logs.isEmpty) return null;
    final sum = logs.fold<double>(0, (acc, log) => acc + (log.latency ?? 0));
    return sum / logs.length;
  }

  Future<int> pruneOldPingLogs({int keepPerLink = 1000}) async {
    final allLinks = await getAllLinks();
    var deleted = 0;
    for (final link in allLinks) {
      final logs =
          await (select(pingLogs)
                ..where((p) => p.linkId.equals(link.id))
                ..orderBy([(p) => OrderingTerm.desc(p.timestamp)]))
              .get();
      if (logs.length > keepPerLink) {
        final toDelete = logs.skip(keepPerLink).map((l) => l.id).toList();
        deleted += await (delete(
          pingLogs,
        )..where((p) => p.id.isIn(toDelete))).go();
      }
    }
    return deleted;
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
    final rows = await (select(
      outages,
    )..where((o) => o.linkId.equals(linkId))).get();
    return rows.length;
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
