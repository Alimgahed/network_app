import 'package:network_app/core/constants/link_status.dart';
import 'package:network_app/features/dashboard/domain/entities/dashboard_stats_entity.dart';
import 'package:network_app/features/dashboard/domain/repositories/dashboard_repository.dart';
import 'package:network_app/features/links/domain/entities/link_entity.dart';
import 'package:network_app/features/links/domain/repositories/link_repository.dart';

/// Implementation of [DashboardRepository] derived from link data.
class DashboardRepositoryImpl implements DashboardRepository {
  DashboardRepositoryImpl(this._linkRepository);

  final LinkRepository _linkRepository;

  @override
  Stream<DashboardStatsEntity> watchStats() {
    return _linkRepository.watchLinks().map(computeStats);
  }

  @override
  Future<DashboardStatsEntity> getStats() async {
    final links = await _linkRepository.getLinks();
    return computeStats(links);
  }

  static DashboardStatsEntity computeStats(List<LinkEntity> links) {
    final total = links.length;
    final online = links
        .where((l) => l.currentStatus == LinkStatus.online)
        .length;
    final offline = links
        .where((l) => l.currentStatus == LinkStatus.offline)
        .length;
    final highLatency = links
        .where((l) => l.currentStatus == LinkStatus.highLatency)
        .length;

    final reachable = online + highLatency;
    final availability = total == 0 ? double.nan : (reachable / total) * 100;

    DateTime? lastUpdate;
    for (final link in links) {
      if (link.lastCheck != null) {
        if (lastUpdate == null || link.lastCheck!.isAfter(lastUpdate)) {
          lastUpdate = link.lastCheck;
        }
      }
    }

    return DashboardStatsEntity(
      totalLinks: total,
      onlineLinks: online,
      offlineLinks: offline,
      highLatencyLinks: highLatency,
      availabilityPercentage: availability,
      lastUpdate: lastUpdate,
    );
  }
}
