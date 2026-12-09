import 'package:flutter/material.dart';
import 'package:network_app/core/widgets/workspace_header.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:network_app/core/constants/link_status.dart';
import 'package:network_app/core/providers/app_providers.dart';
import 'package:network_app/core/theme/app_colors.dart';
import 'package:network_app/core/utils/date_formatter.dart';
import 'package:network_app/core/widgets/monitor_health_card.dart';
import 'package:network_app/core/widgets/link_status_badge.dart';
import 'package:network_app/features/dashboard/presentation/widgets/dashboard_banner.dart';
import 'package:network_app/features/links/domain/entities/link_entity.dart';
import 'package:network_app/features/events/domain/entities/event_entity.dart';
import 'package:network_app/core/widgets/stat_card.dart';
import 'package:network_app/core/widgets/error_state.dart';
import 'package:network_app/features/links/presentation/widgets/link_form_dialog.dart';
import 'package:network_app/l10n/app_localizations.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final stats = ref.watch(dashboardStatsProvider);
    final links = ref.watch(linksStreamProvider);
    final events = ref.watch(recentEventsProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const WorkspaceHeader(),
        Expanded(
          child: stats.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => ErrorState(
              message: e.toString(),
              onRetry: () => ref.invalidate(linksStreamProvider),
            ),
            data: (s) => ListView(
              padding: const EdgeInsets.all(24),
              children: [
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: FilledButton.icon(
                    onPressed: () => showDialog(
                      context: context,
                      builder: (_) => const LinkFormDialog(),
                    ),
                    icon: const Icon(Icons.add),
                    label: Text(l.addLink),
                  ),
                ),
                const SizedBox(height: 16),
                const DashboardBanner(),
                const SizedBox(height: 16),
                const MonitorHealthCard(compact: true),
                const SizedBox(height: 16),
                LayoutBuilder(
                  builder: (context, c) {
                    var count = c.maxWidth >= 950
                        ? 4
                        : c.maxWidth >= 480
                        ? 2
                        : 1;
                    final cards = [
                      StatCard(
                        waves: true,
                        title: l.totalLinks,
                        value: '${s.totalLinks}',
                        icon: Icons.lan_outlined,
                        accentColor: AppColors.primary,
                      ),
                      StatCard(
                        waves: true,
                        title: l.onlineLinks,
                        value: '${s.onlineLinks}',
                        icon: Icons.check_circle_outline,
                        accentColor: AppColors.success,
                      ),
                      StatCard(
                        waves: true,
                        title: l.offlineLinks,
                        value: '${s.offlineLinks}',
                        icon: Icons.error_outline,
                        accentColor: AppColors.error,
                      ),
                      if (s.availabilityPercentage.isFinite)
                        StatCard(
                          waves: true,
                          title: l.availability,
                          value: DateFormatter.formatUptime(
                            s.availabilityPercentage,
                          ),
                          icon: Icons.monitor_heart_outlined,
                          accentColor: AppColors.primary,
                        ),
                    ];
                    count = count.clamp(1, cards.length);
                    return Wrap(
                      spacing: 16,
                      runSpacing: 16,
                      children: cards
                          .map(
                            (card) => SizedBox(
                              width: (c.maxWidth - 16 * (count - 1)) / count,
                              child: card,
                            ),
                          )
                          .toList(),
                    );
                  },
                ),
                const SizedBox(height: 24),

                LayoutBuilder(
                  builder: (context, c) {
                    final attention = _Panel(
                      icon: Icons.warning_amber_rounded,
                      color: AppColors.error,
                      title: l.needsAttention,
                      action: TextButton(
                        onPressed: () => context.go('/links'),
                        child: Text(l.viewAll),
                      ),
                      child: links.when(
                        loading: () => const LinearProgressIndicator(),
                        error: (e, _) => Text(l.error),
                        data: (items) {
                          final pending =
                              items
                                  .where(
                                    (i) => [
                                      LinkStatus.offline,
                                      LinkStatus.highLatency,
                                      LinkStatus.stale,
                                      LinkStatus.unknown,
                                    ].contains(i.currentStatus),
                                  )
                                  .toList()
                                ..sort(
                                  (a, b) =>
                                      (a.currentStatus == LinkStatus.offline
                                              ? 0
                                              : 1)
                                          .compareTo(
                                            b.currentStatus ==
                                                    LinkStatus.offline
                                                ? 0
                                                : 1,
                                          ),
                                );
                          if (pending.isEmpty) {
                            return Padding(
                              padding: const EdgeInsets.all(24),
                              child: Column(
                                children: [
                                  const Icon(
                                    Icons.verified_outlined,
                                    size: 36,
                                    color: AppColors.success,
                                  ),
                                  const SizedBox(height: 12),
                                  Text(l.noAttention),
                                ],
                              ),
                            );
                          }
                          return Column(
                            children: pending
                                .take(6)
                                .map((link) => _AttentionRow(link: link))
                                .toList(),
                          );
                        },
                      ),
                    );
                    final history = _Panel(
                      icon: Icons.monitor_heart_outlined,
                      color: AppColors.primary,
                      title: l.recentEvents,
                      action: TextButton(
                        onPressed: () => context.go('/events'),
                        child: Text(l.viewAll),
                      ),
                      child: events.when(
                        loading: () => const LinearProgressIndicator(),
                        error: (e, _) => Text(l.error),
                        data: (items) => items.isEmpty
                            ? Padding(
                                padding: const EdgeInsets.all(24),
                                child: Text(l.noEventsDescription),
                              )
                            : Column(
                                children: items
                                    .take(5)
                                    .map((event) => _EventRow(event: event))
                                    .toList(),
                              ),
                      ),
                    );
                    return c.maxWidth >= 900
                        ? Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(child: attention),
                              const SizedBox(width: 20),
                              Expanded(child: history),
                            ],
                          )
                        : Column(
                            children: [
                              attention,
                              const SizedBox(height: 20),
                              history,
                            ],
                          );
                  },
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({
    required this.icon,
    required this.color,
    required this.title,
    required this.action,
    required this.child,
  });
  final IconData icon;
  final Color color;
  final String title;
  final Widget action, child;
  @override
  Widget build(BuildContext context) => Card(
    clipBehavior: Clip.antiAlias,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 12, 12),
          child: Row(
            children: [
              Icon(icon, color: color, size: 26),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              action,
            ],
          ),
        ),
        const Divider(),
        child,
        const SizedBox(height: 8),
      ],
    ),
  );
}

class _AttentionRow extends StatelessWidget {
  const _AttentionRow({required this.link});
  final LinkEntity link;
  @override
  Widget build(BuildContext context) => InkWell(
    onTap: () => context.go('/links/${link.id}'),
    child: Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.symmetric(vertical: 13),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: LayoutBuilder(
        builder: (context, c) {
          final identity = Row(
            children: [
              const Icon(
                Icons.dns_outlined,
                color: AppColors.textSecondary,
                size: 23,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      link.name,
                      style: Theme.of(context).textTheme.titleMedium,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      link.ipAddress,
                      textDirection: TextDirection.ltr,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          );
          final badge = LinkStatusBadge(status: link.currentStatus);
          if (c.maxWidth < 360) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [identity, const SizedBox(height: 10), badge],
            );
          }
          return Row(
            children: [
              Expanded(child: identity),
              const SizedBox(width: 12),
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: c.maxWidth * .43),
                child: badge,
              ),
            ],
          );
        },
      ),
    ),
  );
}

class _EventRow extends StatelessWidget {
  const _EventRow({required this.event});
  final EventEntity event;
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final down = event.eventType == EventType.linkDown;
    final color = down ? AppColors.error : AppColors.success;
    final date = DateFormatter.formatDateTime(
      event.timestamp,
      locale: Localizations.localeOf(context).languageCode,
    );
    return InkWell(
      onTap: () => context.go('/links/${event.linkId}'),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 20),
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: AppColors.border)),
        ),
        child: LayoutBuilder(
          builder: (context, c) {
            final identity = Row(
              textDirection: TextDirection.ltr,
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: color.withValues(alpha: .10),
                  child: Icon(
                    down ? Icons.arrow_downward : Icons.arrow_upward,
                    color: color,
                    size: 21,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        event.linkName,
                        style: Theme.of(context).textTheme.titleMedium,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 3),
                      Text(
                        down ? l.linkDown : l.linkUp,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            );
            final timestamp = Text(
              date,
              textDirection: TextDirection.ltr,
              style: Theme.of(context).textTheme.bodySmall,
            );
            if (c.maxWidth < 470) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [identity, const SizedBox(height: 8), timestamp],
              );
            }
            return Row(
              textDirection: TextDirection.ltr,
              children: [
                Expanded(child: identity),
                const SizedBox(width: 12),
                timestamp,
              ],
            );
          },
        ),
      ),
    );
  }
}
