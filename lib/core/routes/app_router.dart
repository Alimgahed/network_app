import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:network_app/core/routes/app_routes.dart';
import 'package:network_app/core/widgets/app_shell.dart';
import 'package:network_app/features/dashboard/presentation/screens/dashboard_screen.dart';
import 'package:network_app/features/events/presentation/screens/events_screen.dart';
import 'package:network_app/features/links/presentation/screens/link_details_screen.dart';
import 'package:network_app/features/links/presentation/screens/links_screen.dart';
import 'package:network_app/features/settings/presentation/screens/settings_screen.dart';

/// Application router with persistent sidebar navigation.
class AppRouter {
  AppRouter._();

  static final _rootNavigatorKey = GlobalKey<NavigatorState>();
  static final _shellNavigatorKey = GlobalKey<NavigatorState>();

  static final GoRouter router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: AppRoutes.dashboard,
    routes: [
      ShellRoute(
        navigatorKey: _shellNavigatorKey,
        builder: (context, state, child) => AppShell(child: child),
        routes: [
          GoRoute(
            path: AppRoutes.dashboard,
            pageBuilder: (context, state) => const NoTransitionPage(
              child: DashboardScreen(),
            ),
          ),
          GoRoute(
            path: AppRoutes.links,
            pageBuilder: (context, state) => const NoTransitionPage(
              child: LinksScreen(),
            ),
            routes: [
              GoRoute(
                path: ':id',
                pageBuilder: (context, state) {
                  final id = int.parse(state.pathParameters['id']!);
                  return NoTransitionPage(
                    child: LinkDetailsScreen(linkId: id),
                  );
                },
              ),
            ],
          ),
          GoRoute(
            path: AppRoutes.events,
            pageBuilder: (context, state) => const NoTransitionPage(
              child: EventsScreen(),
            ),
          ),
          GoRoute(
            path: AppRoutes.settings,
            pageBuilder: (context, state) => const NoTransitionPage(
              child: SettingsScreen(),
            ),
          ),
        ],
      ),
    ],
  );
}
