import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:network_app/core/constants/link_status.dart';
import 'package:network_app/features/links/domain/entities/link_entity.dart';
import 'package:network_app/features/links/presentation/widgets/link_overview_card.dart';
import 'ui_regression_test.dart' show app;

void main() {
  for (final locale in ['ar', 'en']) {
    for (final scale in [1.0, 2.0]) {
      testWidgets('compact cards preserve status and actions $locale $scale', (
        tester,
      ) async {
        await tester.binding.setSurfaceSize(const Size(900, 700));
        addTearDown(() => tester.binding.setSurfaceSize(null));
        for (final status in LinkStatus.values) {
          var opened = false, menu = false;
          final link = LinkEntity(
            id: 1,
            name: 'محطة مياه ذات اسم طويل لاختبار عرض الكارت',
            ipAddress: '172.24.100.100',
            site: 'موقع الاختبار',
            type: LinkType.fiber,
            interval: 30,
            notes: '',
            createdAt: DateTime(2026),
            currentStatus: status,
            lastLatency: 213.6,
            lastCheck: DateTime.now(),
          );
          await tester.pumpWidget(
            app(
              locale,
              MediaQuery(
                data: MediaQueryData(textScaler: TextScaler.linear(scale)),
                child: Center(
                  child: SizedBox(
                    width: 340 * scale,
                    height: 84 * scale,
                    child: LinkOverviewCard(
                      link: link,
                      onTap: () => opened = true,
                      actions: IconButton(
                        onPressed: () => menu = true,
                        icon: const Icon(Icons.more_vert),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: status.name);
          await tester.tap(find.byType(IconButton));
          expect(menu, isTrue);
          expect(opened, isFalse);
          await tester.tap(find.text(link.ipAddress));
          expect(opened, isTrue);
        }
      });
    }
  }
}
