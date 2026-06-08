import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:network_app/core/constants/link_status.dart';
import 'package:network_app/core/providers/app_providers.dart';
import 'package:network_app/core/theme/app_colors.dart';
import 'package:network_app/core/theme/app_spacing.dart';
import 'package:network_app/core/utils/date_formatter.dart';
import 'package:network_app/core/widgets/error_state.dart';
import 'package:network_app/core/widgets/skeleton_loader.dart';
import 'package:network_app/core/widgets/status_indicator.dart';
import 'package:network_app/features/links/presentation/widgets/link_form_dialog.dart';
import 'package:network_app/l10n/app_localizations.dart';

/// Detailed view for a single monitored link.
class LinkDetailsScreen extends ConsumerWidget {
  const LinkDetailsScreen({super.key, required this.linkId});

  final int linkId;

  String _statusLabel(LinkStatus status, AppLocalizations l10n) => switch (status) {
        LinkStatus.online => l10n.online,
        LinkStatus.offline => l10n.offline,
        LinkStatus.highLatency => l10n.highLatency,
        LinkStatus.unknown => '—',
      };

  String _typeLabel(LinkType type, AppLocalizations l10n) => switch (type) {
        LinkType.fiber => l10n.fiber,
        LinkType.wireless => l10n.wireless,
        LinkType.microwave => l10n.microwave,
        LinkType.satellite => l10n.satellite,
        LinkType.other => l10n.other,
      };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final detailsAsync = ref.watch(linkDetailsProvider(linkId));
    final locale = Localizations.localeOf(context).languageCode;

    return detailsAsync.when(
      loading: () => const Padding(
        padding: EdgeInsets.all(AppSpacing.lg),
        child: SkeletonLoader(height: 400, borderRadius: 12),
      ),
      error: (e, _) => ErrorState(
        message: e.toString(),
        onRetry: () => ref.invalidate(linkDetailsProvider(linkId)),
      ),
      data: (details) {
        if (details == null) {
          return Center(child: Text(l10n.error));
        }
        return SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back),
                    onPressed: () => context.go('/links'),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(details.name, style: Theme.of(context).textTheme.headlineMedium),
                        Text(
                          '${details.ipAddress} • ${details.site}',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                  FilledButton.icon(
                    onPressed: () async {
                      final link = await ref.read(linkRepositoryProvider).getLinkById(linkId);
                      if (link != null && context.mounted) {
                        await showDialog(
                          context: context,
                          builder: (_) => LinkFormDialog(link: link),
                        );
                      }
                    },
                    icon: const Icon(Icons.edit_outlined),
                    label: Text(l10n.edit),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xl),
              LayoutBuilder(
                builder: (context, constraints) {
                  final crossAxisCount = constraints.maxWidth > 900 ? 3 : constraints.maxWidth > 600 ? 2 : 1;
                  return GridView.count(
                    crossAxisCount: crossAxisCount,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: AppSpacing.md,
                    crossAxisSpacing: AppSpacing.md,
                    childAspectRatio: 2.5,
                    children: [
                      _DetailCard(
                        title: l10n.currentStatus,
                        value: _statusLabel(details.currentStatus, l10n),
                        leading: StatusIndicator(status: details.currentStatus, size: 12),
                      ),
                      _DetailCard(
                        title: l10n.lastPing,
                        value: details.lastPing != null
                            ? DateFormatter.formatDateTime(details.lastPing!, locale: locale)
                            : l10n.never,
                        icon: Icons.network_ping,
                      ),
                      _DetailCard(
                        title: l10n.averageLatency,
                        value: details.averageLatency != null
                            ? '${details.averageLatency!.toStringAsFixed(1)} ${l10n.ms}'
                            : '—',
                        icon: Icons.speed,
                      ),
                      _DetailCard(
                        title: l10n.numberOfOutages,
                        value: '${details.outageCount}',
                        icon: Icons.warning_amber_outlined,
                        accent: AppColors.warning,
                      ),
                      _DetailCard(
                        title: l10n.currentDowntime,
                        value: details.currentDowntime != null
                            ? DateFormatter.formatDuration(details.currentDowntime!)
                            : '—',
                        icon: Icons.timer_off_outlined,
                        accent: AppColors.error,
                      ),
                      _DetailCard(
                        title: l10n.lastOnlineTime,
                        value: details.lastOnlineTime != null
                            ? DateFormatter.formatDateTime(details.lastOnlineTime!, locale: locale)
                            : l10n.never,
                        icon: Icons.check_circle_outline,
                        accent: AppColors.success,
                      ),
                      _DetailCard(
                        title: l10n.uptime,
                        value: DateFormatter.formatUptime(details.uptimePercentage),
                        icon: Icons.trending_up,
                      ),
                      _DetailCard(
                        title: l10n.linkType,
                        value: _typeLabel(details.type, l10n),
                        icon: Icons.category_outlined,
                      ),
                      _DetailCard(
                        title: l10n.pingInterval,
                        value: '${details.interval} ${l10n.seconds}',
                        icon: Icons.schedule,
                      ),
                    ],
                  );
                },
              ),
              if (details.notes.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.xl),
                Text(l10n.notes, style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: AppSpacing.sm),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Text(details.notes),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _DetailCard extends StatefulWidget {
  const _DetailCard({
    required this.title,
    required this.value,
    this.icon,
    this.leading,
    this.accent,
  });

  final String title;
  final String value;
  final IconData? icon;
  final Widget? leading;
  final Color? accent;

  @override
  State<_DetailCard> createState() => _DetailCardState();
}

class _DetailCardState extends State<_DetailCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final accent = widget.accent ?? AppColors.primary;
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: _hovered
                ? accent.withValues(alpha: 0.4)
                : AppColors.border.withValues(alpha: 0.3),
          ),
        ),
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              children: [
                if (widget.leading != null)
                  widget.leading!
                else if (widget.icon != null)
                  Icon(widget.icon, color: accent, size: 20),
                const Spacer(),
                Text(widget.title, style: Theme.of(context).textTheme.labelSmall),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              widget.value,
              style: Theme.of(context).textTheme.titleLarge,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
