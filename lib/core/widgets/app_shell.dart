import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:network_app/core/routes/app_routes.dart';
import 'package:network_app/core/widgets/app_sidebar.dart';
import 'package:network_app/l10n/app_localizations.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key, required this.child});
  final Widget child;
  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  bool _sidebarOpen = true;

  void _toggleSidebar() => setState(() => _sidebarOpen = !_sidebarOpen);

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) {
      final l = AppLocalizations.of(context)!;
      final routes = [
        AppRoutes.dashboard,
        AppRoutes.links,
        AppRoutes.events,
        AppRoutes.settings,
      ];
      final path = GoRouterState.of(context).uri.path;
      final index = routes.indexWhere(
        (route) =>
            path == route || (route != '/' && path.startsWith('$route/')),
      );
      return Scaffold(
        body: SafeArea(
          child: Row(
            children: [
              if (c.maxWidth >= 700 && _sidebarOpen)
                AppSidebar(compact: c.maxWidth < 1100, onClose: _toggleSidebar),
              if (c.maxWidth >= 700 && !_sidebarOpen)
                SizedBox(
                  width: 48,
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: IconButton(
                      tooltip: MaterialLocalizations.of(
                        context,
                      ).openAppDrawerTooltip,
                      onPressed: _toggleSidebar,
                      icon: const Icon(Icons.menu),
                    ),
                  ),
                ),
              Expanded(child: widget.child),
            ],
          ),
        ),
        bottomNavigationBar: c.maxWidth < 700
            ? NavigationBar(
                selectedIndex: index < 0 ? 0 : index,
                onDestinationSelected: (i) => context.go(routes[i]),
                destinations: [
                  NavigationDestination(
                    icon: const Icon(Icons.space_dashboard_outlined),
                    label: l.dashboard,
                  ),
                  NavigationDestination(
                    icon: const Icon(Icons.lan_outlined),
                    label: l.links,
                  ),
                  NavigationDestination(
                    icon: const Icon(Icons.history),
                    label: l.events,
                  ),
                  NavigationDestination(
                    icon: const Icon(Icons.tune),
                    label: l.settings,
                  ),
                ],
              )
            : null,
      );
    },
  );
}
