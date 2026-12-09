import 'package:flutter/material.dart';
import 'package:network_app/core/services/ping_monitor_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:network_app/core/providers/app_providers.dart';
import 'package:network_app/core/theme/app_colors.dart';
import 'package:network_app/core/utils/date_formatter.dart';
import 'package:network_app/l10n/app_localizations.dart';

class MonitorHealthCard extends ConsumerWidget {
  const MonitorHealthCard({super.key, this.hero = false, this.compact = false});
  final bool hero, compact;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    return ref
        .watch(monitorHealthProvider)
        .when(
          loading: () => const LinearProgressIndicator(),
          error: (e, _) => Text(e.toString()),
          data: (health) => compact
              ? _strip(context, health, l)
              : Card(
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (hero)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(24),
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              colors: [Color(0xFF174886), Color(0xFF2E7DCA)],
                              begin: AlignmentDirectional.centerStart,
                              end: AlignmentDirectional.centerEnd,
                            ),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.dns_rounded,
                                color: Color(0xFF9DDEFF),
                                size: 46,
                              ),
                              const SizedBox(width: 20),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      l.monitorHealth,
                                      style: const TextStyle(
                                        fontSize: 24,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.white,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      l.networkWorkspace,
                                      style: const TextStyle(
                                        color: Color(0xFFDCEEFF),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Wrap(
                              alignment: WrapAlignment.spaceBetween,
                              spacing: 16,
                              runSpacing: 12,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.monitor_heart_outlined,
                                      color: AppColors.primary,
                                    ),
                                    const SizedBox(width: 10),
                                    Flexible(
                                      child: Text(
                                        l.monitorHealth,
                                        style: Theme.of(
                                          context,
                                        ).textTheme.titleMedium,
                                      ),
                                    ),
                                  ],
                                ),
                                Text(
                                  health.running
                                      ? l.monitoringActive
                                      : l.monitoringInactive,
                                  style: TextStyle(
                                    color: health.running
                                        ? AppColors.success
                                        : AppColors.textSecondary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Wrap(
                              spacing: 32,
                              runSpacing: 16,
                              children: [
                                for (final entry in [
                                  (l.activeProbes, '${health.active}'),
                                  (l.queuedProbes, '${health.queued}'),
                                  (l.completedProbes, '${health.completed}'),
                                  (l.probeErrors, '${health.errors}'),
                                ])
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        entry.$1,
                                        style: Theme.of(
                                          context,
                                        ).textTheme.labelSmall,
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        entry.$2,
                                        style: Theme.of(
                                          context,
                                        ).textTheme.titleLarge,
                                      ),
                                    ],
                                  ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      l.lastPing,
                                      style: Theme.of(
                                        context,
                                      ).textTheme.labelSmall,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      health.lastCheck == null
                                          ? l.never
                                          : DateFormatter.formatDateTime(
                                              health.lastCheck!,
                                              locale: Localizations.localeOf(
                                                context,
                                              ).languageCode,
                                            ),
                                      style: Theme.of(
                                        context,
                                      ).textTheme.titleMedium,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            if (health.lastError != null) ...[
                              const SizedBox(height: 12),
                              ExpansionTile(
                                tilePadding: EdgeInsets.zero,
                                title: Text(
                                  l.lastError,
                                  style: const TextStyle(
                                    color: AppColors.error,
                                  ),
                                ),
                                children: [SelectableText(health.lastError!)],
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
        );
  }

  Widget _strip(BuildContext context, MonitorHealth h, AppLocalizations l) {
    final metrics = [
      (
        l.activeProbes,
        '${h.active}',
        Icons.play_circle_outline,
        AppColors.primary,
      ),
      (l.queuedProbes, '${h.queued}', Icons.schedule, AppColors.warning),
      (
        l.completedProbes,
        '${h.completed}',
        Icons.check_circle_outline,
        AppColors.success,
      ),
      (l.probeErrors, '${h.errors}', Icons.highlight_off, AppColors.error),
      if (h.lastCheck != null)
        (
          l.lastCheck,
          DateFormatter.formatDateTime(
            h.lastCheck!,
            locale: Localizations.localeOf(context).languageCode,
          ),
          Icons.calendar_today_outlined,
          AppColors.textSecondary,
        ),
    ];
    final heading = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.dns_outlined, color: AppColors.primary, size: 28),
        const SizedBox(width: 10),
        Flexible(
          child: Text(
            l.monitorHealth,
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
      ],
    );
    final status = Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: (h.running ? AppColors.success : AppColors.textMuted).withValues(
          alpha: .10,
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Text(
        '●  ${h.running ? l.monitoringActive : l.monitoringInactive}',
        style: TextStyle(
          fontWeight: FontWeight.w700,
          color: h.running ? AppColors.success : AppColors.textSecondary,
        ),
      ),
    );
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LayoutBuilder(
              builder: (context, c) {
                final values = metrics
                    .map(
                      (m) => Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(m.$3, color: m.$4, size: 18),
                              const SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  m.$1,
                                  style: Theme.of(context).textTheme.labelSmall,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            m.$2,
                            textDirection: TextDirection.ltr,
                            style: TextStyle(
                              fontSize: m.$3 == Icons.calendar_today_outlined
                                  ? 14
                                  : 20,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    )
                    .toList();
                if (c.maxWidth >= 1050) {
                  return Row(
                    children: [
                      SizedBox(width: 145, child: heading),
                      const SizedBox(width: 12),
                      ...values.map((v) => Expanded(child: v)),
                      const SizedBox(width: 12),
                      status,
                    ],
                  );
                }
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(child: heading),
                        status,
                      ],
                    ),
                    const SizedBox(height: 16),
                    Wrap(spacing: 24, runSpacing: 16, children: values),
                  ],
                );
              },
            ),
            if (h.lastError != null)
              ExpansionTile(
                title: Text(
                  l.lastError,
                  style: const TextStyle(color: AppColors.error),
                ),
                children: [SelectableText(h.lastError!)],
              ),
          ],
        ),
      ),
    );
  }
}
