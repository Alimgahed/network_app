import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:network_app/core/routes/app_routes.dart';
import 'package:network_app/core/widgets/app_sidebar.dart';
import 'package:network_app/l10n/app_localizations.dart';

class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.child});
  final Widget child;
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
              if (c.maxWidth >= 700) AppSidebar(compact: c.maxWidth < 1100),
              Expanded(child: child),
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
