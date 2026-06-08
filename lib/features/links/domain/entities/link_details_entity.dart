import 'package:equatable/equatable.dart';
import 'package:network_app/core/constants/link_status.dart';

/// Extended link information for the details screen.
class LinkDetailsEntity extends Equatable {
  const LinkDetailsEntity({
    required this.id,
    required this.name,
    required this.ipAddress,
    required this.site,
    required this.type,
    required this.interval,
    required this.notes,
    required this.currentStatus,
    required this.lastPing,
    required this.averageLatency,
    required this.outageCount,
    required this.currentDowntime,
    required this.lastOnlineTime,
    required this.uptimePercentage,
  });

  final int id;
  final String name;
  final String ipAddress;
  final String site;
  final LinkType type;
  final int interval;
  final String notes;
  final LinkStatus currentStatus;
  final DateTime? lastPing;
  final double? averageLatency;
  final int outageCount;
  final Duration? currentDowntime;
  final DateTime? lastOnlineTime;
  final double uptimePercentage;

  @override
  List<Object?> get props => [
        id,
        name,
        ipAddress,
        site,
        type,
        interval,
        notes,
        currentStatus,
        lastPing,
        averageLatency,
        outageCount,
        currentDowntime,
        lastOnlineTime,
        uptimePercentage,
      ];
}
