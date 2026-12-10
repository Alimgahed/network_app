import 'dart:io';
import 'dart:ui' as ui;
import 'package:drift/native.dart';
import 'package:drift/drift.dart' show OrderingTerm;
import 'package:network_app/core/widgets/recent_probes_card.dart';
import 'package:network_app/features/links/presentation/screens/link_details_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:network_app/core/providers/app_providers.dart';
import 'package:network_app/core/services/ping_monitor_service.dart';
import 'package:network_app/core/services/ping_service.dart';
import 'package:network_app/core/services/notification_service.dart';
import 'package:network_app/core/theme/app_theme.dart';
import 'package:network_app/core/widgets/app_shell.dart';
import 'package:network_app/core/widgets/app_sidebar.dart';
import 'package:network_app/database/drift_database.dart';
import 'package:network_app/features/dashboard/presentation/screens/dashboard_screen.dart';
import 'package:network_app/features/events/data/datasources/event_local_datasource.dart';
import 'package:network_app/features/events/presentation/screens/events_screen.dart';
import 'package:network_app/features/links/data/datasources/link_local_datasource.dart';
import 'package:network_app/features/links/presentation/screens/links_screen.dart';
import 'package:network_app/features/links/presentation/widgets/link_form_dialog.dart';
import 'package:network_app/features/settings/data/datasources/settings_local_datasource.dart';
import 'package:network_app/features/settings/domain/entities/app_settings_entity.dart';
import 'package:network_app/features/settings/presentation/screens/settings_screen.dart';
import 'package:network_app/l10n/app_localizations.dart';

// Uses an empty database or an explicitly supplied isolated snapshot.
void main() {
  final snapshot = Platform.environment['NETWORK_APP_AUDIT_SNAPSHOT'];
  for (final language in ['en', 'ar']) {
    for (final width in [390.0, 850.0, 1440.0, 1920.0]) {
      testWidgets('navigation and form $language $width', (tester) async {
        await tester.binding.setSurfaceSize(Size(width, 1000));
        addTearDown(() => tester.binding.setSurfaceSize(null));
        final db = AppDatabase.forTesting(
          snapshot == null
              ? NativeDatabase.memory()
              : NativeDatabase(File(snapshot)),
        );
        final source = LinkLocalDataSource(db, () => 150);
        final events = EventLocalDataSource(db);
        final monitor = PingMonitorService(
          database: db,
          pingService: PingService(),
          notificationService: NotificationService(),
          settingsDataSource: SettingsLocalDataSource(),
        );
        final links = await tester.runAsync(source.getLinks);
        final history = await tester.runAsync(
          () => events.getEvents(limit: 10),
        );
        final detail = links!.isEmpty
            ? null
            : await tester.runAsync(
                () => source.getLinkDetails(links.first.id),
              );
        final probes = detail == null
            ? <PingLog>[]
            : await tester.runAsync(
                () =>
                    (db.select(db.pingLogs)
                          ..where((p) => p.linkId.equals(detail.id))
                          ..orderBy([(p) => OrderingTerm.desc(p.timestamp)])
                          ..limit(120))
                        .get(),
              );
        final boundary = GlobalKey();
        final router = GoRouter(
          initialLocation: '/',
          routes: [
            ShellRoute(
              builder: (_, state, child) => AppShell(child: child),
              routes: [
                GoRoute(
                  path: '/',
                  builder: (_, state) => const DashboardScreen(),
                ),
                GoRoute(
                  path: '/links',
                  builder: (_, state) => const LinksScreen(),
                ),
                GoRoute(
                  path: '/links/:id',
                  builder: (_, state) => LinkDetailsScreen(
                    linkId: int.parse(state.pathParameters['id']!),
                  ),
                ),
                GoRoute(
                  path: '/events',
                  builder: (_, state) => const EventsScreen(),
                ),
                GoRoute(
                  path: '/settings',
                  builder: (_, state) => const SettingsScreen(),
                ),
              ],
            ),
          ],
        );
        if (Platform.isMacOS) {
          await tester.runAsync(() async {
            await (FontLoader('MaterialIcons')..addFont(
                  Future.value(
                    ByteData.sublistView(
                      await File(
                        '${File(Platform.resolvedExecutable).parent.parent.parent.path}/material_fonts/MaterialIcons-Regular.otf',
                      ).readAsBytes(),
                    ),
                  ),
                ))
                .load();
            final font = File('/System/Library/Fonts/Supplemental/Tahoma.ttf');
            if (await font.exists()) {
              await (FontLoader('Tahoma')..addFont(
                    Future.value(
                      ByteData.sublistView(await font.readAsBytes()),
                    ),
                  ))
                  .load();
            }
          });
        }
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              if (detail != null)
                linkDetailsProvider(
                  detail.id,
                ).overrideWith((ref) => Stream.value(detail)),
              if (detail != null)
                recentProbesProvider(
                  detail.id,
                ).overrideWith((ref) => Stream.value(probes!)),
              linksStreamProvider.overrideWith((ref) => Stream.value(links)),
              recentEventsProvider.overrideWith(
                (ref) => Stream.value(history!),
              ),
              eventPageProvider.overrideWith(
                (ref, query) => Stream.value(history!),
              ),
              monitorHealthProvider.overrideWith(
                (ref) => Stream.value(monitor.health),
              ),
              settingsProvider.overrideWith(
                (ref) => Stream.value(
                  AppSettingsEntity(
                    locale: Locale(language),
                    highLatencyThresholdMs: 150,
                    notificationsEnabled: true,
                    monitoringEnabled: false,
                  ),
                ),
              ),
            ],
            child: RepaintBoundary(
              key: boundary,
              child: MaterialApp.router(
                debugShowCheckedModeBanner: false,
                theme: AppTheme.light,
                locale: Locale(language),
                routerConfig: router,
                supportedLocales: AppLocalizations.supportedLocales,
                localizationsDelegates: const [
                  AppLocalizations.delegate,
                  GlobalMaterialLocalizations.delegate,
                  GlobalWidgetsLocalizations.delegate,
                  GlobalCupertinoLocalizations.delegate,
                ],
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        Future<void> capture(String name) async {
          if (language != 'ar' || width != 1440) return;
          await tester.runAsync(() async {
            final render =
                boundary.currentContext!.findRenderObject()!
                    as RenderRepaintBoundary;
            final image = await render.toImage();
            final bytes = await image.toByteData(
              format: ui.ImageByteFormat.png,
            );
            final file = File(
              'build/${snapshot == null ? 'ui-previews' : 'audit/ui'}/$name-ar.png',
            );
            await file.parent.create(recursive: true);
            await file.writeAsBytes(bytes!.buffer.asUint8List());
            image.dispose();
          });
        }

        await capture('dashboard');
        for (final route in [
          '/links',
          if (detail != null) '/links/${detail.id}',
          '/events',
          '/settings',
        ]) {
          router.go(route);
          await tester.pumpAndSettle();
          expect(
            tester.takeException(),
            isNull,
            reason: '$route at $width $language',
          );
          if (route == '/links' && width >= 700) {
            await tester.tap(
              find.descendant(
                of: find.byType(AppSidebar),
                matching: find.byIcon(Icons.menu_open),
              ),
            );
            await tester.pumpAndSettle();
            expect(find.byType(AppSidebar), findsNothing);
            expect(tester.takeException(), isNull);
            await tester.tap(find.byIcon(Icons.menu));
            await tester.pumpAndSettle();
            expect(find.byType(AppSidebar), findsOneWidget);
          }
          await capture(route.substring(1));
          if (route == '/links' && links.isNotEmpty) {
            final grid = tester.widget<GridView>(find.byType(GridView));
            final layout =
                grid.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount;
            if (width == 390) expect(layout.crossAxisCount, 1);
            if (width == 1920) expect(layout.crossAxisCount, greaterThan(3));
            expect(grid.childrenDelegate.estimatedChildCount, links.length);
          }

          if (route == '/events' && width == 1440) {
            final l = AppLocalizations.of(
              tester.element(find.byType(EventsScreen)),
            )!;
            await tester.tap(find.byTooltip(l.filterByType));
            await tester.pumpAndSettle();
            await tester.tap(find.byType(PopupMenuItem<String>).at(2));
            await tester.pumpAndSettle();
            expect(
              tester
                  .widget<ChoiceChip>(
                    find.widgetWithText(ChoiceChip, l.linkDown),
                  )
                  .selected,
              isTrue,
            );
            await tester.tap(find.byTooltip(l.filterByType));
            await tester.pumpAndSettle();
            await tester.tap(find.byType(PopupMenuItem<String>).first);
            await tester.pumpAndSettle();
            expect(
              tester
                  .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, l.all))
                  .selected,
              isTrue,
            );
          }
          if (route == '/links' && width == 1440 && links.isNotEmpty) {
            final labels = AppLocalizations.of(
              tester.element(find.byType(LinksScreen)),
            )!;
            await tester.tap(find.byTooltip(labels.listView));
            await tester.pumpAndSettle();
            expect(find.byType(GridView), findsNothing);
            await tester.tap(find.byTooltip(labels.gridView));
            await tester.pumpAndSettle();
            expect(find.byType(GridView), findsOneWidget);

            await tester.enterText(
              find.byType(TextField).first,
              links.first.ipAddress,
            );
            await tester.pumpAndSettle();
            final matched = links
                .where((link) => link.ipAddress.contains(links.first.ipAddress))
                .length;
            expect(
              tester
                  .widget<GridView>(find.byType(GridView))
                  .childrenDelegate
                  .estimatedChildCount,
              matched,
            );
            await tester.enterText(find.byType(TextField).first, '');
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull);
          }
        }
        router.go('/links');
        await tester.pumpAndSettle();
        final context = tester.element(find.byType(LinksScreen));
        showDialog<void>(
          context: context,
          builder: (_) => const LinkFormDialog(),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await capture('create-link');
        await tester.pumpWidget(const SizedBox());
        router.dispose();
        await tester.runAsync(db.close);
      });
    }
  }
}
