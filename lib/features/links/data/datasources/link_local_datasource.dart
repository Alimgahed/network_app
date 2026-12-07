import 'dart:async';

import 'package:collection/collection.dart';
import 'package:drift/drift.dart';
import 'package:network_app/core/constants/link_status.dart';
import 'package:network_app/core/utils/enum_extensions.dart';
import 'package:network_app/database/drift_database.dart';
import 'package:network_app/features/links/data/models/link_model.dart';
import 'package:network_app/features/links/domain/entities/link_details_entity.dart';
import 'package:network_app/features/links/domain/entities/link_entity.dart';

/// Local data source for link CRUD operations via Drift.
class LinkLocalDataSource {
  LinkLocalDataSource(this._db, this._highLatencyThresholdMs);

  final AppDatabase _db;
  final int Function() _highLatencyThresholdMs;

  /// Emits whenever links or ping results change (live monitoring updates).
  Stream<List<LinkEntity>> watchLinks() {
    return Stream.multi((controller) {
      Timer? debounceTimer;
      StreamSubscription<List<Link>>? linksSub;
      StreamSubscription<List<PingLog>>? pingsSub;

      Future<void> emitLatest() async {
        try {
          final enriched = await _enrichLinks(await _db.getAllLinks());
          if (!controller.isClosed) {
            controller.add(enriched);
          }
        } catch (error, stackTrace) {
          if (!controller.isClosed) {
            controller.addError(error, stackTrace);
          }
        }
      }

      void scheduleEmit() {
        debounceTimer?.cancel();
        debounceTimer = Timer(const Duration(milliseconds: 250), emitLatest);
      }

      unawaited(emitLatest());

      linksSub = _db.watchAllLinks().listen((_) => scheduleEmit());
      pingsSub = _db.select(_db.pingLogs).watch().listen((_) => scheduleEmit());

      controller.onCancel = () {
        debounceTimer?.cancel();
        linksSub?.cancel();
        pingsSub?.cancel();
      };
    });
  }

  /// Live stream for a single link's details (status, latency, outages).
  Stream<LinkDetailsEntity?> watchLinkDetails(int id) {
    return Stream.multi((controller) {
      Timer? debounceTimer;
      StreamSubscription<Link?>? linkSub;
      StreamSubscription<List<PingLog>>? pingsSub;
      StreamSubscription<List<Outage>>? outagesSub;
      StreamSubscription<List<Event>>? eventsSub;

      Future<void> emitLatest() async {
        try {
          final details = await getLinkDetails(id);
          if (!controller.isClosed) {
            controller.add(details);
          }
        } catch (error, stackTrace) {
          if (!controller.isClosed) {
            controller.addError(error, stackTrace);
          }
        }
      }

      void scheduleEmit() {
        debounceTimer?.cancel();
        debounceTimer = Timer(const Duration(milliseconds: 250), emitLatest);
      }

      unawaited(emitLatest());

      linkSub = (_db.select(_db.links)..where((l) => l.id.equals(id)))
          .watchSingleOrNull()
          .listen((_) => scheduleEmit());
      pingsSub = (_db.select(_db.pingLogs)..where((p) => p.linkId.equals(id)))
          .watch()
          .listen((_) => scheduleEmit());
      outagesSub = (_db.select(_db.outages)..where((o) => o.linkId.equals(id)))
          .watch()
          .listen((_) => scheduleEmit());
      eventsSub = (_db.select(_db.events)..where((e) => e.linkId.equals(id)))
          .watch()
          .listen((_) => scheduleEmit());

      controller.onCancel = () {
        debounceTimer?.cancel();
        linkSub?.cancel();
        pingsSub?.cancel();
        outagesSub?.cancel();
        eventsSub?.cancel();
      };
    });
  }

  Future<List<LinkEntity>> getLinks() async {
    return _enrichLinks(await _db.getAllLinks());
  }

  Future<LinkEntity?> getLinkById(int id) async {
    final link = await _db.getLinkById(id);
    if (link == null) return null;
    final enriched = await _enrichLinks([link]);
    return enriched.first;
  }

  Future<LinkDetailsEntity?> getLinkDetails(int id) async {
    final link = await _db.getLinkById(id);
    if (link == null) return null;

    final latestPing = await _db.getLatestPingLog(id);
    final avgLatency = await _db.getAverageLatency(id);
    final outageCount = await _db.countOutages(id);
    final activeOutage = await _db.getActiveOutage(id);

    final status = latestPing != null
        ? _resolveStatus(LinkStatusX.fromString(latestPing.status), latestPing.latency)
        : LinkStatus.unknown;

    Duration? currentDowntime;
    if (activeOutage != null) {
      currentDowntime = DateTime.now().difference(activeOutage.downTime);
    }

    DateTime? lastOnlineTime;
    if (status.isReachable) {
      lastOnlineTime = latestPing?.timestamp;
    } else {
      final upEvents = await _db.getEventsByLinkId(id);
      final lastUp = upEvents.where((e) => e.eventType == 'linkUp').firstOrNull;
      lastOnlineTime = lastUp?.timestamp;
    }

    final uptime = await _calculateUptime(id);

    return LinkDetailsEntity(
      id: link.id,
      name: link.name,
      ipAddress: link.ipAddress,
      site: link.site,
      type: LinkTypeX.fromString(link.type),
      interval: link.interval,
      notes: link.notes,
      currentStatus: status,
      lastPing: latestPing?.timestamp,
      averageLatency: avgLatency,
      outageCount: outageCount,
      currentDowntime: currentDowntime,
      lastOnlineTime: lastOnlineTime,
      uptimePercentage: uptime,
    );
  }

  Future<int> insertLink({
    required String name,
    required String ipAddress,
    required String site,
    required String type,
    required int interval,
    String notes = '',
    bool notificationsEnabled = true,
  }) {
    return _db.insertLink(
      LinkModel.toCompanion(
        name: name,
        ipAddress: ipAddress,
        site: site,
        type: type,
        interval: interval,
        notes: notes,
        notificationsEnabled: notificationsEnabled,
      ),
    );
  }

  Future<void> updateLink({
    required int id,
    required String name,
    required String ipAddress,
    required String site,
    required String type,
    required int interval,
    String notes = '',
    bool notificationsEnabled = true,
  }) async {
    final existing = await _db.getLinkById(id);
    if (existing == null) return;

    await _db.updateLinkData(
      id,
      LinkModel.toCompanion(
        name: name,
        ipAddress: ipAddress,
        site: site,
        type: type,
        interval: interval,
        notes: notes,
        notificationsEnabled: notificationsEnabled,
      ),
    );
  }

  Future<void> deleteLink(int id) => _db.deleteLink(id);

  Future<List<LinkEntity>> _enrichLinks(List<Link> links) async {
    final result = <LinkEntity>[];
    for (final link in links) {
      final latestPing = await _db.getLatestPingLog(link.id);
      final status = latestPing != null
          ? _resolveStatus(LinkStatusX.fromString(latestPing.status), latestPing.latency)
          : LinkStatus.unknown;
      final uptime = await _calculateUptime(link.id);
      result.add(
        LinkModel.toEntity(
          link,
          status: status,
          latency: latestPing?.latency,
          lastCheck: latestPing?.timestamp,
          uptimePercentage: uptime,
        ),
      );
    }
    return result;
  }

  LinkStatus _resolveStatus(LinkStatus baseStatus, double? latency) {
    if (baseStatus == LinkStatus.online &&
        latency != null &&
        latency > _highLatencyThresholdMs()) {
      return LinkStatus.highLatency;
    }
    return baseStatus;
  }

  Future<double> _calculateUptime(int linkId) async {
    final logs = await (_db.select(_db.pingLogs)
          ..where((p) => p.linkId.equals(linkId))
          ..orderBy([(p) => OrderingTerm.desc(p.timestamp)])
          ..limit(500))
        .get();
    if (logs.isEmpty) return 100;
    final online = logs.where((l) => l.status != 'offline').length;
    return (online / logs.length) * 100;
  }
}
