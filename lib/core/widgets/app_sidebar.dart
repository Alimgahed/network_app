import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:network_app/core/routes/app_routes.dart';
import 'package:network_app/core/theme/app_colors.dart';
import 'package:network_app/l10n/app_localizations.dart';

class AppSidebar extends StatelessWidget {
  const AppSidebar({super.key, this.compact = false, this.onClose});
  final bool compact;
  final VoidCallback? onClose;
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final location = GoRouterState.of(context).uri.path;
    final routes = [
      AppRoutes.dashboard,
      AppRoutes.links,
      AppRoutes.events,
      AppRoutes.settings,
    ];
    final labels = [l.dashboard, l.links, l.events, l.settings];
    final icons = [
      Icons.space_dashboard_outlined,
      Icons.lan_outlined,
      Icons.history_outlined,
      Icons.tune_outlined,
    ];
    return Container(
      width: compact ? 80 : 232,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [Color(0xFF103D70), AppColors.sidebar, Color(0xFF12458A)],
        ),
      ),
      child: SafeArea(
        child: Column(
          children: [
            if (onClose != null)
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: IconButton(
                  tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                  onPressed: onClose,
                  icon: const Icon(Icons.menu_open, color: Colors.white),
                ),
              ),
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: compact ? 16 : 24,
                vertical: 28,
              ),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: const Color(0xFF1A5599),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.wifi_rounded,
                      color: Colors.white,
                      size: 26,
                    ),
                  ),
                  if (!compact) ...[
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        l.appTitle,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          height: 1.3,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (!compact)
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    l.networkWorkspace,
                    style: const TextStyle(
                      color: Color(0xFFB8CDD9),
                      fontSize: 12,
                    ),
                  ),
                ),
              ),
            for (var i = 0; i < routes.length; i++)
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                child: Builder(
                  builder: (context) {
                    final selected =
                        location == routes[i] ||
                        (routes[i] != '/' &&
                            location.startsWith('${routes[i]}/'));
                    final item = Material(
                      color: selected
                          ? const Color(0xFF1E5598)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(10),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(10),
                        onTap: () => context.go(routes[i]),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 16,
                          ),
                          child: Row(
                            mainAxisAlignment: compact
                                ? MainAxisAlignment.center
                                : MainAxisAlignment.start,
                            children: [
                              Icon(
                                icons[i],
                                color: selected
                                    ? Colors.white
                                    : const Color(0xFFB8CDD9),
                                size: 22,
                              ),
                              if (!compact) ...[
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Text(
                                    labels[i],
                                    style: TextStyle(
                                      color: selected
                                          ? Colors.white
                                          : const Color(0xFFB8CDD9),
                                      fontWeight: selected
                                          ? FontWeight.w700
                                          : FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    );
                    return Semantics(
                      selected: selected,
                      button: true,
                      label: labels[i],
                      child: compact
                          ? Tooltip(message: labels[i], child: item)
                          : item,
                    );
                  },
                ),
              ),
            const Spacer(),
            if (!compact)
              Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Divider(color: Color(0xFF39566B)),
                    const SizedBox(height: 18),
                    Text(
                      l.desktopMonitoring,
                      style: const TextStyle(
                        color: Color(0xFFB8CDD9),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
