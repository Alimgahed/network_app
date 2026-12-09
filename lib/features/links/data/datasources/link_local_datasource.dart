import 'dart:async';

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

  /// Listen to invalidations, not entire history tables. Throttle without
  /// starvation and serialize refreshes so older results cannot win a race.
  Stream<T> _watch<T>(Future<T> Function() read) {
    return Stream.multi((controller) {
      Timer? timer;
      var busy = false;
      var dirty = false;
      var cancelled = false;
      late void Function() schedule;
      Future<void> emit() async {
        if (cancelled) return;
        if (busy) {
          dirty = true;
          return;
        }
        busy = true;
        dirty = false;
        try {
          final value = await read();
          if (!cancelled) controller.add(value);
        } catch (error, stack) {
          if (!cancelled) controller.addError(error, stack);
        } finally {
          busy = false;
          if (dirty && !cancelled) schedule();
        }
      }

      schedule = () {
        dirty = true;
        timer ??= Timer(const Duration(milliseconds: 250), () {
          timer = null;
          unawaited(emit());
        });
      };
      final sub = _db
          .tableUpdates(
            TableUpdateQuery.onAllTables([
              _db.links,
              _db.pingLogs,
              _db.outages,
              _db.events,
            ]),
          )
          .listen((_) => schedule(), onError: controller.addError);
      final clock = Timer.periodic(
        const Duration(seconds: 5),
        (_) => schedule(),
      );
      unawaited(emit());
      controller.onCancel = () {
        cancelled = true;
        timer?.cancel();
        clock.cancel();
        unawaited(sub.cancel());
      };
    });
  }

  Stream<List<LinkEntity>> watchLinks() => _watch(getLinks);
  Stream<LinkDetailsEntity?> watchLinkDetails(int id) =>
      _watch(() => getLinkDetails(id));

  Future<List<LinkEntity>> getLinks() async =>
      (await _db.getLinkSummaries()).map(_summaryToEntity).toList();

  Future<LinkEntity?> getLinkById(int id) async {
    final rows = await _db.getLinkSummaries(linkId: id);
    return rows.isEmpty ? null : _summaryToEntity(rows.first);
  }

  LinkEntity _summaryToEntity(QueryRow row) {
    final data = row.data;
    final lastCheck = row.readNullable<DateTime>('ping_timestamp');
    final latency = row.readNullable<double>('ping_latency');
    final interval = row.read<int>('interval');
    return LinkEntity(
      id: row.read<int>('id'),
      name: row.read<String>('name'),
      ipAddress: row.read<String>('ip_address'),
      site: row.read<String>('site'),
      type: LinkTypeX.fromString(row.read<String>('type')),
      interval: interval,
      notes: row.read<String>('notes'),
      branchName: row.read<String>('branch_name'),
      branchLlOrder: row.read<String>('branch_ll_order'),
      stationName: row.read<String>('station_name'),
      stationLlOrder: row.read<String>('station_ll_order'),

      createdAt: row.read<DateTime>('created_at'),
      notificationsEnabled:
          data['notifications_enabled'] == 1 ||
          data['notifications_enabled'] == true,
      monitoringEnabled:
          data['monitoring_enabled'] == 1 || data['monitoring_enabled'] == true,
      currentStatus: data['monitoring_enabled'] == 0
          ? LinkStatus.paused
          : _resolveStatus(
              LinkStatusX.fromString(
                data['ping_status'] as String? ?? 'unknown',
              ),
              latency,
              lastCheck,
              interval,
            ),
      lastLatency: latency,
      lastCheck: lastCheck,
      uptimePercentage: row.readNullable<double>('success_rate') ?? double.nan,
    );
  }

  Future<LinkDetailsEntity?> getLinkDetails(int id) async {
    final link = await getLinkById(id);
    if (link == null) return null;

    final latestPing = await _db.getLatestPingLog(id);
    final avgLatency = await _db.getAverageLatency(id);
    final outageCount = await _db.countOutages(id);
    final activeOutage = await _db.getActiveOutage(id);

    final status = link.currentStatus;

    Duration? currentDowntime;
    if (activeOutage != null) {
      currentDowntime = DateTime.now().difference(activeOutage.downTime);
    }

    final lastOnlineTime = await _db.getLastSuccessfulPing(id);
    final uptime = link.uptimePercentage;

    return LinkDetailsEntity(
      id: link.id,
      name: link.name,
      ipAddress: link.ipAddress,
      site: link.site,
      type: link.type,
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
    String branchName = '',
    String branchLlOrder = '',
    String stationName = '',
    String stationLlOrder = '',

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
        branchName: branchName.trim(),
        branchLlOrder: branchLlOrder.trim(),
        stationName: stationName.trim(),
        stationLlOrder: stationLlOrder.trim(),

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
    String? branchName,
    String? branchLlOrder,
    String? stationName,
    String? stationLlOrder,

    bool? notificationsEnabled,
    bool? monitoringEnabled,
  }) async {
    final existing = await _db.getLinkById(id);
    if (existing == null) return;

    await _db.transaction(() async {
      if (existing.ipAddress != ipAddress) {
        await _db.insertPingLog(
          PingLogsCompanion(
            linkId: Value(id),
            status: const Value('unknown'),
            timestamp: Value(DateTime.now()),
          ),
        );
        final outage = await _db.getActiveOutage(id);
        if (outage != null) {
          final now = DateTime.now();
          await _db.closeOutage(
            outage.id,
            now,
            now.difference(outage.downTime).inSeconds,
          );
        }
      }
      await _db.updateLinkData(
        id,
        LinkModel.toCompanion(
          name: name,
          ipAddress: ipAddress,
          site: site,
          type: type,
          interval: interval,
          notes: notes,
          branchName: branchName?.trim() ?? existing.branchName,
          branchLlOrder: branchLlOrder?.trim() ?? existing.branchLlOrder,
          stationName: stationName?.trim() ?? existing.stationName,
          stationLlOrder: stationLlOrder?.trim() ?? existing.stationLlOrder,

          notificationsEnabled:
              notificationsEnabled ?? existing.notificationsEnabled,
          monitoringEnabled: monitoringEnabled ?? existing.monitoringEnabled,
          createdAt: existing.createdAt,
        ),
      );
    });
  }

  Future<void> deleteLink(int id) => _db.deleteLink(id);

  LinkStatus _resolveStatus(
    LinkStatus base,
    double? latency,
    DateTime? lastCheck,
    int interval,
  ) {
    if (lastCheck == null) return LinkStatus.unknown;
    if (DateTime.now().difference(lastCheck).inSeconds > interval * 3 + 20) {
      return LinkStatus.stale;
    }
    if (base.isReachable && latency != null) {
      return latency > _highLatencyThresholdMs()
          ? LinkStatus.highLatency
          : LinkStatus.online;
    }
    return base;
  }
}
