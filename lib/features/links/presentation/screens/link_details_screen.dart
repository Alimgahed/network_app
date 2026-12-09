import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:network_app/core/providers/app_providers.dart';
import 'package:network_app/core/theme/app_colors.dart';
import 'package:network_app/core/utils/date_formatter.dart';
import 'package:network_app/core/widgets/page_header.dart';
import 'package:network_app/core/widgets/link_status_badge.dart';
import 'package:network_app/core/widgets/recent_probes_card.dart';
import 'package:network_app/core/widgets/stat_card.dart';
import 'package:network_app/core/widgets/error_state.dart';
import 'package:network_app/features/links/presentation/widgets/link_form_dialog.dart';
import 'package:network_app/features/links/presentation/widgets/link_ping_dialog.dart';
import 'package:network_app/features/links/presentation/widgets/link_trace_dialog.dart';
import 'package:network_app/l10n/app_localizations.dart';

class LinkDetailsScreen extends ConsumerStatefulWidget {
  const LinkDetailsScreen({super.key, required this.linkId});
  final int linkId;
  @override
  ConsumerState<LinkDetailsScreen> createState() => _LinkDetailsScreenState();
}

class _LinkDetailsScreenState extends ConsumerState<LinkDetailsScreen> {
  bool _checking = false;
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).languageCode;
    String date(DateTime? value) => value == null
        ? l.never
        : DateFormatter.formatDateTime(value, locale: locale);
    return ref
        .watch(linkDetailsProvider(widget.linkId))
        .when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => ErrorState(
            message: e.toString(),
            onRetry: () => ref.invalidate(linkDetailsProvider(widget.linkId)),
          ),
          data: (d) {
            if (d == null) {
              return Center(
                child: TextButton.icon(
                  onPressed: () => context.go('/links'),
                  icon: const Icon(Icons.arrow_back),
                  label: Text(l.links),
                ),
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                PageHeader(
                  title: d.name,
                  subtitle: '${d.ipAddress}  •  ${d.site}',
                  actions: [
                    OutlinedButton.icon(
                      onPressed: () => context.go('/links'),
                      icon: const BackButtonIcon(),
                      label: Text(l.links),
                    ),
                    FilledButton.icon(
                      icon: const Icon(Icons.edit_outlined),
                      label: Text(l.edit),
                      onPressed: () async {
                        try {
                          final link = await ref
                              .read(linkRepositoryProvider)
                              .getLinkById(widget.linkId);
                          if (link != null && context.mounted) {
                            await showDialog(
                              context: context,
                              builder: (_) => LinkFormDialog(link: link),
                            );
                          }
                        } catch (e) {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(e.toString())),
                            );
                          }
                        }
                      },
                    ),
                  ],
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(24),
                    children: [
                      Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          LinkStatusBadge(status: d.currentStatus),
                          OutlinedButton.icon(
                            onPressed: _checking
                                ? null
                                : () async {
                                    setState(() => _checking = true);
                                    try {
                                      await ref
                                          .read(pingMonitorProvider)
                                          .checkNow(widget.linkId);
                                    } catch (e) {
                                      if (context.mounted) {
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          SnackBar(content: Text(e.toString())),
                                        );
                                      }
                                    } finally {
                                      if (mounted) {
                                        setState(() => _checking = false);
                                      }
                                    }
                                  },
                            icon: _checking
                                ? const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Icon(Icons.refresh),
                            label: Text(l.checkNow),
                          ),
                          OutlinedButton.icon(
                            onPressed: () => showDialog(
                              context: context,
                              builder: (_) => LinkPingDialog(
                                linkName: d.name,
                                ipAddress: d.ipAddress,
                              ),
                            ),
                            icon: const Icon(Icons.network_ping),
                            label: Text(l.ping),
                          ),
                          OutlinedButton.icon(
                            onPressed: () => showDialog(
                              context: context,
                              builder: (_) => LinkTraceDialog(
                                linkName: d.name,
                                ipAddress: d.ipAddress,
                              ),
                            ),
                            icon: const Icon(Icons.route_outlined),
                            label: Text(l.trace),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      LayoutBuilder(
                        builder: (context, c) {
                          final count = c.maxWidth >= 1000
                              ? 4
                              : c.maxWidth >= 480
                              ? 2
                              : 1;
                          final cards = [
                            if (d.averageLatency != null)
                              StatCard(
                                title: l.averageLatency,
                                value: d.averageLatency == null
                                    ? '—'
                                    : '${d.averageLatency!.toStringAsFixed(1)} ${l.ms}',
                                icon: Icons.speed,
                                accentColor: AppColors.primary,
                              ),
                            if (d.uptimePercentage.isFinite)
                              StatCard(
                                title: l.uptime,
                                value: DateFormatter.formatUptime(
                                  d.uptimePercentage,
                                ),
                                icon: Icons.check_circle_outline,
                                accentColor: AppColors.success,
                              ),
                            StatCard(
                              title: l.numberOfOutages,
                              value: '${d.outageCount}',
                              icon: Icons.warning_amber_outlined,
                              accentColor: AppColors.warning,
                            ),
                            if (d.currentDowntime != null)
                              StatCard(
                                title: l.currentDowntime,
                                value: d.currentDowntime == null
                                    ? '—'
                                    : DateFormatter.formatDuration(
                                        d.currentDowntime!,
                                      ),
                                icon: Icons.timer_outlined,
                                accentColor: AppColors.error,
                              ),
                          ];
                          return Wrap(
                            spacing: 16,
                            runSpacing: 16,
                            children: cards
                                .map(
                                  (card) => SizedBox(
                                    width:
                                        (c.maxWidth - (count - 1) * 16) / count,
                                    child: card,
                                  ),
                                )
                                .toList(),
                          );
                        },
                      ),
                      const SizedBox(height: 24),
                      RecentProbesCard(linkId: widget.linkId),
                      const SizedBox(height: 24),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l.connectionDetails,
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                              const SizedBox(height: 20),
                              LayoutBuilder(
                                builder: (context, c) {
                                  final values = [
                                    (l.ipAddress, d.ipAddress),
                                    (l.site, d.site),
                                    (
                                      l.pingInterval,
                                      '${d.interval} ${l.seconds}',
                                    ),
                                    (l.lastPing, date(d.lastPing)),
                                    (l.lastOnlineTime, date(d.lastOnlineTime)),
                                  ];
                                  return Wrap(
                                    spacing: 24,
                                    runSpacing: 24,
                                    children: values
                                        .map(
                                          (v) => SizedBox(
                                            width: c.maxWidth > 650
                                                ? (c.maxWidth - 48) / 3
                                                : c.maxWidth > 400
                                                ? (c.maxWidth - 24) / 2
                                                : c.maxWidth,
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  v.$1,
                                                  style: Theme.of(
                                                    context,
                                                  ).textTheme.labelSmall,
                                                ),
                                                const SizedBox(height: 6),
                                                SelectableText(
                                                  v.$2,
                                                  style: Theme.of(
                                                    context,
                                                  ).textTheme.titleMedium,
                                                ),
                                              ],
                                            ),
                                          ),
                                        )
                                        .toList(),
                                  );
                                },
                              ),
                              if (d.notes.isNotEmpty) ...[
                                const SizedBox(height: 24),
                                const Divider(),
                                const SizedBox(height: 16),
                                Text(
                                  l.notes,
                                  style: Theme.of(
                                    context,
                                  ).textTheme.titleMedium,
                                ),
                                const SizedBox(height: 8),
                                Text(d.notes),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        );
  }
}
