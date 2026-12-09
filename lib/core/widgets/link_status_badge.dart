import 'package:flutter/material.dart';
import 'package:network_app/core/constants/link_status.dart';
import 'package:network_app/core/theme/app_colors.dart';
import 'package:network_app/l10n/app_localizations.dart';

class LinkStatusBadge extends StatelessWidget {
  const LinkStatusBadge({super.key, required this.status});
  final LinkStatus status;
  static String label(LinkStatus s, AppLocalizations l) => switch (s) {
    LinkStatus.online => l.online,
    LinkStatus.offline => l.offline,
    LinkStatus.highLatency => l.highLatency,
    LinkStatus.stale => l.stale,
    LinkStatus.paused => l.paused,
    LinkStatus.unknown => l.notChecked,
  };
  static Color color(LinkStatus s) => switch (s) {
    LinkStatus.online => AppColors.success,
    LinkStatus.offline => AppColors.error,
    LinkStatus.highLatency => AppColors.warning,
    _ => AppColors.textSecondary,
  };
  @override
  Widget build(BuildContext context) {
    final c = color(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: c.withValues(alpha: .08),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            switch (status) {
              LinkStatus.online => Icons.check_circle_outline,
              LinkStatus.offline => Icons.error_outline,
              LinkStatus.paused => Icons.pause_circle_outline,
              LinkStatus.stale => Icons.schedule,
              LinkStatus.highLatency => Icons.speed,
              _ => Icons.help_outline,
            },
            size: 15,
            color: c,
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label(status, AppLocalizations.of(context)!),
              style: TextStyle(
                color: c,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
