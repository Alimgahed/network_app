import 'package:network_app/features/dashboard/domain/entities/dashboard_stats_entity.dart';

/// Contract for dashboard statistics.
abstract class DashboardRepository {
  Stream<DashboardStatsEntity> watchStats();

  Future<DashboardStatsEntity> getStats();
}
