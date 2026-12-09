import 'package:drift/drift.dart' as drift;
import 'package:network_app/core/constants/link_status.dart';
import 'package:network_app/core/utils/enum_extensions.dart';
import 'package:network_app/database/drift_database.dart';
import 'package:network_app/features/links/domain/entities/link_entity.dart';

/// Data model mapping between Drift and domain entities.
class LinkModel {
  LinkModel._();

  static LinkEntity toEntity(
    Link link, {
    LinkStatus status = LinkStatus.unknown,
    double? latency,
    DateTime? lastCheck,
    double uptimePercentage = 100,
  }) {
    return LinkEntity(
      id: link.id,
      name: link.name,
      ipAddress: link.ipAddress,
      site: link.site,
      type: LinkTypeX.fromString(link.type),
      interval: link.interval,
      notes: link.notes,
      createdAt: link.createdAt,
      currentStatus: status,
      lastLatency: latency,
      lastCheck: lastCheck,
      uptimePercentage: uptimePercentage,
      notificationsEnabled: link.notificationsEnabled,
      monitoringEnabled: link.monitoringEnabled,
      branchName: link.branchName,
      branchLlOrder: link.branchLlOrder,
      stationName: link.stationName,
      stationLlOrder: link.stationLlOrder,
    );
  }

  static LinksCompanion toCompanion({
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
    bool monitoringEnabled = true,
    int? id,
    DateTime? createdAt,
  }) {
    return LinksCompanion(
      id: id != null ? drift.Value(id) : const drift.Value.absent(),
      name: drift.Value(name),
      ipAddress: drift.Value(ipAddress),
      site: drift.Value(site),
      type: drift.Value(type),
      interval: drift.Value(interval),
      notes: drift.Value(notes),
      branchName: drift.Value(branchName),
      branchLlOrder: drift.Value(branchLlOrder),
      stationName: drift.Value(stationName),
      stationLlOrder: drift.Value(stationLlOrder),

      notificationsEnabled: drift.Value(notificationsEnabled),
      monitoringEnabled: drift.Value(monitoringEnabled),
      createdAt: drift.Value(createdAt ?? DateTime.now()),
    );
  }
}
