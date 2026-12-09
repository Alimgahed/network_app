import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:network_app/core/providers/app_providers.dart';
import 'package:network_app/core/services/ping_monitor_service.dart';
import 'package:network_app/core/theme/app_theme.dart';
import 'package:network_app/core/widgets/recent_probes_card.dart';
import 'package:network_app/database/drift_database.dart';
import 'package:network_app/features/settings/domain/entities/app_settings_entity.dart';
import 'package:network_app/features/settings/presentation/screens/settings_screen.dart';
import 'package:network_app/l10n/app_localizations.dart';

Widget app(String language, Widget child) => MaterialApp(
  locale: Locale(language),
  theme: AppTheme.light,
  supportedLocales: AppLocalizations.supportedLocales,
  localizationsDelegates: const [
    AppLocalizations.delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ],
  home: Scaffold(body: child),
);
void main() {
  for (final language in ['en', 'ar']) {
    for (final width in [390.0, 700.0, 1200.0]) {
      testWidgets(
        'settings $language at width $width renders without overflow',
        (tester) async {
          await tester.binding.setSurfaceSize(Size(width, 900));
          addTearDown(() => tester.binding.setSurfaceSize(null));
          await tester.pumpWidget(
            ProviderScope(
              overrides: [
                settingsProvider.overrideWith(
                  (ref) => Stream.value(
                    AppSettingsEntity(
                      locale: Locale(language),
                      highLatencyThresholdMs: 150,
                      notificationsEnabled: true,
                      monitoringEnabled: true,
                    ),
                  ),
                ),
                monitorHealthProvider.overrideWith(
                  (ref) => Stream.value(
                    const MonitorHealth(
                      running: true,
                      active: 2,
                      queued: 4,
                      total: 10,
                      completed: 60,
                      errors: 0,
                    ),
                  ),
                ),
              ],
              child: app(language, const SettingsScreen()),
            ),
          );
          await tester.pumpAndSettle();
          expect(
            find.text(
              language == 'en' ? 'Monitoring health' : 'صحة محرك المراقبة',
            ),
            findsOneWidget,
          );
          expect(tester.takeException(), isNull);
          await tester.drag(find.byType(ListView), const Offset(0, -1200));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          await tester.pumpWidget(const SizedBox());
        },
      );
    }
    testWidgets('probe chart $language renders empty and populated states', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(700, 650));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final samples = List.generate(
        20,
        (i) => PingLog(
          id: i,
          linkId: 1,
          status: i % 4 == 0 ? 'offline' : 'online',
          timestamp: DateTime(2026, 12, 7).add(Duration(seconds: i * 30)),
          latency: i % 4 == 0 ? null : 10 + i.toDouble(),
        ),
      );
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            recentProbesProvider(
              1,
            ).overrideWith((ref) => Stream.value(samples)),
          ],
          child: app(language, const RecentProbesCard(linkId: 1)),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.textContaining('25.00%'), findsOneWidget);
      expect(
        tester.getCenter(find.byKey(const ValueKey('probe-axis-start'))).dx,
        lessThan(
          tester.getCenter(find.byKey(const ValueKey('probe-axis-end'))).dx,
        ),
      );
      await tester.pumpWidget(const SizedBox());
    });
  }
}
