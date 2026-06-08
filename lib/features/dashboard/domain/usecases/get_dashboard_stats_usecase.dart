import 'package:network_app/features/dashboard/domain/entities/dashboard_stats_entity.dart';
import 'package:network_app/features/dashboard/domain/repositories/dashboard_repository.dart';

/// Retrieves aggregated dashboard statistics.
class GetDashboardStatsUseCase {
  GetDashboardStatsUseCase(this._repository);

  final DashboardRepository _repository;

  Future<DashboardStatsEntity> call() => _repository.getStats();
}
