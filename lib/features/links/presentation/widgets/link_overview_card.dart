import 'package:flutter/material.dart';
import 'package:network_app/core/theme/app_colors.dart';
import 'package:network_app/core/utils/date_formatter.dart';
import 'package:network_app/core/widgets/link_status_badge.dart';
import 'package:network_app/features/links/domain/entities/link_entity.dart';
import 'package:network_app/l10n/app_localizations.dart';

/// Compact summary; actions share the same menu as the table view.
class LinkOverviewCard extends StatelessWidget {
  const LinkOverviewCard({
    super.key,
    required this.link,
    required this.actions,
    required this.onTap,
  });
  final LinkEntity link;
  final Widget actions;
  final VoidCallback onTap;
  static int columnsFor(double width, double textScale) =>
      ((width + 10) / (340 * textScale + 10)).floor().clamp(1, 1000);
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final color = LinkStatusBadge.color(link.currentStatus);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            border: BorderDirectional(
              start: BorderSide(color: color, width: 3),
            ),
          ),
          padding: const EdgeInsetsDirectional.fromSTEB(10, 6, 4, 6),
          child: Row(
            children: [
              const Icon(
                Icons.lan_outlined,
                size: 23,
                color: AppColors.primary,
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 5,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Tooltip(
                      message: link.name,
                      child: Text(
                        link.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      link.ipAddress,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textDirection: TextDirection.ltr,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 5,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    LinkStatusBadge(status: link.currentStatus, compact: true),
                    if (link.currentStatus.isReachable &&
                        link.lastLatency != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 3),
                        child: Text(
                          '${link.lastLatency!.toStringAsFixed(1)} ${l.ms}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                    if (link.lastCheck != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 3),
                        child: Tooltip(
                          message: DateFormatter.formatDateTime(
                            link.lastCheck!,
                            locale: Localizations.localeOf(
                              context,
                            ).languageCode,
                          ),
                          child: Text(
                            DateFormatter.formatRelative(
                              link.lastCheck!,
                              locale: Localizations.localeOf(
                                context,
                              ).languageCode,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.labelSmall,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              actions,
            ],
          ),
        ),
      ),
    );
  }
}
