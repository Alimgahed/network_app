import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:network_app/core/constants/link_status.dart';
import 'package:network_app/core/providers/app_providers.dart';
import 'package:network_app/core/routes/app_routes.dart';
import 'package:network_app/core/theme/app_colors.dart';
import 'package:network_app/core/theme/app_spacing.dart';
import 'package:network_app/core/utils/date_formatter.dart';
import 'package:network_app/core/widgets/empty_state.dart';
import 'package:network_app/core/widgets/error_state.dart';
import 'package:network_app/core/widgets/page_header.dart';
import 'package:network_app/core/widgets/skeleton_loader.dart';
import 'package:network_app/core/widgets/stat_card.dart';
import 'package:network_app/core/widgets/status_indicator.dart';
import 'package:network_app/l10n/app_localizations.dart';

/// Main dashboard overview screen.
class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final statsAsync = ref.watch(dashboardStatsProvider);
    final linksAsync = ref.watch(linksStreamProvider);
    final eventsAsync = ref.watch(recentEventsProvider);
    final locale = Localizations.localeOf(context).languageCode;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PageHeader(
          title: l10n.dashboard,
          subtitle: l10n.overview,
        ),
        Expanded(
          child: statsAsync.when(
            loading: () => const DashboardSkeleton(),
            error: (e, _) => ErrorState(
              message: e.toString(),
              onRetry: () => ref.invalidate(dashboardStatsProvider),
            ),
            data: (stats) => SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final crossAxisCount = constraints.maxWidth > 1200
                          ? 4
                          : constraints.maxWidth > 800
                              ? 2
                              : 1;
                      return GridView.count(
                        crossAxisCount: crossAxisCount,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        mainAxisSpacing: AppSpacing.md,
                        crossAxisSpacing: AppSpacing.md,
                        childAspectRatio: 2.2,
                        children: [
                          StatCard(
                            title: l10n.totalLinks,
                            value: '${stats.totalLinks}',
                            icon: Icons.link,
                            accentColor: AppColors.primary,
                          ),
                          StatCard(
                            title: l10n.onlineLinks,
                            value: '${stats.onlineLinks}',
                            icon: Icons.check_circle_outline,
                            accentColor: AppColors.success,
                          ),
                          StatCard(
                            title: l10n.offlineLinks,
                            value: '${stats.offlineLinks}',
                            icon: Icons.error_outline,
                            accentColor: AppColors.error,
                          ),
                          StatCard(
                            title: l10n.availability,
                            value: DateFormatter.formatUptime(stats.availabilityPercentage),
                            icon: Icons.speed,
                            accentColor: AppColors.warning,
                            subtitle: stats.lastUpdate != null
                                ? DateFormatter.formatDateTime(stats.lastUpdate!, locale: locale)
                                : l10n.never,
                          ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  Row(
                    children: [
                      Text(l10n.recentEvents, style: Theme.of(context).textTheme.titleLarge),
                      const Spacer(),
                      TextButton(
                        onPressed: () => context.go(AppRoutes.events),
                        child: Text(l10n.viewAll),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _RecentEventsSection(eventsAsync: eventsAsync),
                  const SizedBox(height: AppSpacing.xl),
                  Text(l10n.links, style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: AppSpacing.md),
                  _LinksOverview(linksAsync: linksAsync),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _RecentEventsSection extends StatelessWidget {
  const _RecentEventsSection({required this.eventsAsync});

  final AsyncValue eventsAsync;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return eventsAsync.when(
      loading: () => const SkeletonLoader(height: 200, borderRadius: 12),
      error: (_, _) => const SizedBox.shrink(),
      data: (events) {
        if (events.isEmpty) {
          return Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Text(l10n.noEventsDescription, style: Theme.of(context).textTheme.bodyMedium),
            ),
          );
        }
        return Card(
          child: ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: events.length,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final event = events[index];
              final isDown = event.eventType == EventType.linkDown;
              return ListTile(
                leading: Icon(
                  isDown ? Icons.arrow_downward : Icons.arrow_upward,
                  color: isDown ? AppColors.error : AppColors.success,
                ),
                title: Text(event.linkName),
                subtitle: Text(event.message),
                trailing: Text(
                  DateFormatter.formatRelative(event.timestamp),
                  style: Theme.of(context).textTheme.labelSmall,
                ),
              );
            },
          ),
        );
      },
    );
  }
}

class _LinksOverview extends StatelessWidget {
  const _LinksOverview({required this.linksAsync});

  final AsyncValue linksAsync;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return linksAsync.when(
      loading: () => const SkeletonLoader(height: 200, borderRadius: 12),
      error: (e, _) => Text(e.toString()),
      data: (links) {
        if (links.isEmpty) {
          return EmptyState(
            icon: Icons.link_off,
            title: l10n.noLinks,
            description: l10n.noLinksDescription,
          );
        }
        final topLinks = links.take(5).toList();
        return Card(
          child: ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: topLinks.length,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final link = topLinks[index];
              return ListTile(
                leading: StatusIndicator(status: link.currentStatus),
                title: Text(link.name),
                subtitle: Text('${link.ipAddress} • ${link.site}'),
                trailing: Text(
                  link.lastLatency != null
                      ? '${link.lastLatency!.toStringAsFixed(1)} ${l10n.ms}'
                      : '—',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                onTap: () => context.go('${AppRoutes.links}/${link.id}'),
              );
            },
          ),
        );
      },
    );
  }
}
