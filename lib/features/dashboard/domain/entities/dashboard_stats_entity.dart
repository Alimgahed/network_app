import 'package:equatable/equatable.dart';

/// Aggregated statistics for the dashboard overview.
class DashboardStatsEntity extends Equatable {
  const DashboardStatsEntity({
    required this.totalLinks,
    required this.onlineLinks,
    required this.offlineLinks,
    required this.highLatencyLinks,
    required this.availabilityPercentage,
    required this.lastUpdate,
  });

  final int totalLinks;
  final int onlineLinks;
  final int offlineLinks;
  final int highLatencyLinks;
  final double availabilityPercentage;
  final DateTime? lastUpdate;

  @override
  List<Object?> get props => [
        totalLinks,
        onlineLinks,
        offlineLinks,
        highLatencyLinks,
        availabilityPercentage,
        lastUpdate,
      ];
}
