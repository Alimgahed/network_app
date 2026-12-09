import 'package:equatable/equatable.dart';
import 'package:network_app/core/constants/link_status.dart';

/// Domain entity representing a monitored network link.
class LinkEntity extends Equatable {
  const LinkEntity({
    required this.id,
    required this.name,
    required this.ipAddress,
    required this.site,
    required this.type,
    required this.interval,
    required this.notes,
    required this.createdAt,
    this.currentStatus = LinkStatus.unknown,
    this.lastLatency,
    this.lastCheck,
    this.uptimePercentage = 100,
    this.notificationsEnabled = true,
    this.monitoringEnabled = true,
    this.branchName = '',
    this.branchLlOrder = '',
    this.stationName = '',
    this.stationLlOrder = '',
  });

  final int id;
  final String name;
  final String ipAddress;
  final String site;
  final LinkType type;
  final int interval;
  final String notes;
  final DateTime createdAt;
  final LinkStatus currentStatus;
  final double? lastLatency;
  final DateTime? lastCheck;
  final double uptimePercentage;
  final bool notificationsEnabled;
  final bool monitoringEnabled;
  final String branchName;
  final String branchLlOrder;
  final String stationName;
  final String stationLlOrder;

  LinkEntity copyWith({
    int? id,
    String? name,
    String? ipAddress,
    String? site,
    LinkType? type,
    int? interval,
    String? notes,
    DateTime? createdAt,
    LinkStatus? currentStatus,
    double? lastLatency,
    DateTime? lastCheck,
    double? uptimePercentage,
    bool? notificationsEnabled,
    bool? monitoringEnabled,
    String? branchName,
    String? branchLlOrder,
    String? stationName,
    String? stationLlOrder,
  }) {
    return LinkEntity(
      id: id ?? this.id,
      name: name ?? this.name,
      ipAddress: ipAddress ?? this.ipAddress,
      site: site ?? this.site,
      type: type ?? this.type,
      interval: interval ?? this.interval,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      currentStatus: currentStatus ?? this.currentStatus,
      lastLatency: lastLatency ?? this.lastLatency,
      lastCheck: lastCheck ?? this.lastCheck,
      uptimePercentage: uptimePercentage ?? this.uptimePercentage,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      monitoringEnabled: monitoringEnabled ?? this.monitoringEnabled,
      branchName: branchName ?? this.branchName,
      branchLlOrder: branchLlOrder ?? this.branchLlOrder,
      stationName: stationName ?? this.stationName,
      stationLlOrder: stationLlOrder ?? this.stationLlOrder,
    );
  }

  @override
  List<Object?> get props => [
    id,
    name,
    ipAddress,
    site,
    type,
    interval,
    notes,
    createdAt,
    currentStatus,
    lastLatency,
    lastCheck,
    uptimePercentage,
    notificationsEnabled,
    monitoringEnabled,
    branchName,
    branchLlOrder,
    stationName,
    stationLlOrder,
  ];
}
