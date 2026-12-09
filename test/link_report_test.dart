import 'dart:io';
import 'package:network_app/core/utils/ll_order_parser.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:network_app/core/constants/link_status.dart';
import 'package:network_app/core/services/backup_service.dart';
import 'package:network_app/core/services/email_service.dart';
import 'package:network_app/core/services/link_report_template.dart';
import 'package:network_app/core/services/notification_service.dart';
import 'package:network_app/core/services/ping_monitor_service.dart';
import 'package:network_app/database/drift_database.dart';
import 'package:network_app/features/links/data/datasources/link_local_datasource.dart';
import 'package:network_app/features/links/data/models/link_model.dart';
import 'package:network_app/features/links/data/repositories/link_repository_impl.dart';
import 'package:network_app/features/links/domain/entities/link_entity.dart';
import 'package:network_app/features/links/domain/usecases/add_link_usecase.dart';
import 'package:network_app/features/links/domain/usecases/update_link_usecase.dart';
import 'package:network_app/features/links/presentation/widgets/link_report_preview_dialog.dart';
import 'monitoring_regression_test.dart' show FakePing, FakeSettings;
import 'ui_regression_test.dart' show app;

LinkEntity example() => LinkEntity(
  id: 1,
  name: 'فرع ملوي',
  ipAddress: '127.0.0.1',
  site: 'فرع ملوي',
  type: LinkType.fiber,
  interval: 30,
  notes: '',
  createdAt: DateTime(2026),
  branchName: 'ملوي',
  branchLlOrder: '6203846',
  stationName: 'محطة معصرة ملوي',
  stationLlOrder: '6203863',
);

void main() {
  test('LL Order is extracted only from explicit unambiguous note lines', () {
    expect(LlOrderParser.fromNotes('LL Order: 00123\n3G order: 999'), '00123');
    expect(
      LlOrderParser.fromNotes(r'LL Order: 6203846\r\n3G order: 6203848'),
      '6203846',
    );
    expect(LlOrderParser.fromNotes('ll order: \n3G order: 6203848'), '');
    expect(LlOrderParser.fromNotes('phone: 12345\nIP: 10.1.2.3'), '');
    expect(LlOrderParser.fromNotes('LL Order: 123\nLL Order: 456'), '');
  });
  test(
    'letter reuses current name and site with order from existing notes',
    () {
      final link = example().copyWith(
        name: 'محطة موجودة',
        site: 'موقع محفوظ',
        branchName: 'اسم قديم',
        branchLlOrder: '',
        stationName: '',
        stationLlOrder: '',
        notes: 'll order: 00079',
      );
      final body = LinkReportTemplate.body(link);
      expect(body, contains('بمحطة موجودة'));
      expect(body, contains('الموقع: موقع محفوظ'));
      expect(body, contains('(LL Order): 00079'));
      expect(body, isNot(contains('اسم قديم')));
      expect(LinkReportTemplate.missingFields(link), isEmpty);
    },
  );
  test(
    'missing note identifiers are persisted without replacing explicit values',
    () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      try {
        final source = LinkLocalDataSource(db, () => 150);
        final id = await source.insertLink(
          name: 'Saved',
          ipAddress: '127.0.0.1',
          site: 'Saved site',
          type: 'fiber',
          interval: 30,
          notes: 'll order: 00123',
        );
        expect(await db.populateMissingLlOrders(), 1);
        expect((await source.getLinkById(id))!.branchLlOrder, '00123');
        expect(await db.populateMissingLlOrders(), 0);
        await db.customStatement(
          "UPDATE links SET branch_ll_order='999' WHERE id=?",
          [id],
        );
        expect(await db.populateMissingLlOrders(), 0);
        expect((await source.getLinkById(id))!.branchLlOrder, '999');
      } finally {
        await db.close();
      }
    },
  );
  testWidgets(
    'preview uses a related existing link and returns exactly the previewed draft',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(1000, 1200));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final main = example().copyWith(stationName: '', stationLlOrder: '');
      final related = example().copyWith(
        id: 2,
        name: 'محطة محفوظة',
        branchLlOrder: '00999',
        stationName: '',
        stationLlOrder: '',
      );
      LinkReportDecision? decision;
      await tester.pumpWidget(
        app(
          'ar',
          Builder(
            builder: (context) => TextButton(
              onPressed: () async {
                decision = await showDialog<LinkReportDecision>(
                  context: context,
                  builder: (_) => LinkReportPreviewDialog(
                    link: main,
                    relatedLinks: [main, related],
                  ),
                );
              },
              child: const Text('preview'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('preview'));
      await tester.pumpAndSettle();
      tester
          .widget<DropdownButtonFormField<int>>(
            find.byType(DropdownButtonFormField<int>),
          )
          .onChanged!(2);
      await tester.pumpAndSettle();
      final expected = main.copyWith(
        stationName: related.name,
        stationLlOrder: related.branchLlOrder,
      );
      expect(find.text(LinkReportTemplate.body(expected)), findsOneWidget);
      await tester.tap(find.byType(FilledButton));
      await tester.pumpAndSettle();
      expect(decision!.action, LinkReportAction.send);
      expect(
        EmailService.createLinkProblemMessage(decision!.link).text,
        LinkReportTemplate.body(expected),
      );
    },
  );
  test('Arabic letter uses the selected link and the approved contact', () {
    final message = EmailService.createLinkProblemMessage(example());
    expect(message.text, '''تحية طيبة وبعد،،،
نود إفادتكم بوجود عطل فني وانقطاع في الخدمة الخاصة بخط الربط المتعلق بفرع ملوي ومحطة معصرة ملوي

بيانات الخط والعطل:
رقم أمر الطلب بفرع ملوي (LL Order): 6203846
رقم أمر الطلب بمحطة معصرة ملوي (LL Order): 6203863
الموقع: فرع ملوي

بيانات التواصل والمتابعة:
المسؤول من المركز الرئيسي: م/ هشام — 01010394999
برجاء العمل على اتخاذ اللازم لإصلاح العطل وإعادة الخدمة للعمل في أقرب وقت ممكن، وإفادتنا بالمستجدات.

شاكرين لكم حسن تعاونكم

مع خالص التقدير''');
    expect(message.recipients, ['psupport@te.eg']);
    expect(EmailService.senderAddress, 'miniawater9@gmail.com');
    expect(message.ccRecipients, [
      'h.elgepaly@yahoo.com',
      'asmaariad883@gmail.com',
      'taha.ahmed@hcww.com.eg',
    ]);
    expect(message.ccRecipients.toSet().length, 3);
    expect(message.subject, 'بلاغ عطل بخط الربط — فرع ملوي');
    expect(message.text, isNot(contains('Machine:')));
  });
  test(
    'different links do not inherit the example orders and preserve leading zeroes',
    () {
      final body = LinkReportTemplate.body(
        example().copyWith(
          name: 'فرع آخر',
          branchName: 'old unused name',
          branchLlOrder: '001234',
          stationName: 'محطة أخرى',
          stationLlOrder: '009876',
          site: 'موقع آخر',
        ),
      );
      expect(body, contains('بفرع آخر (LL Order): 001234'));
      expect(body, contains('بمحطة أخرى (LL Order): 009876'));
      expect(body, isNot(contains('6203846')));
      expect(body, isNot(contains('فرع فرع')));
    },
  );
  test(
    'station is optional as a pair and missing identifiers block message creation',
    () {
      final branch = example().copyWith(stationName: '', stationLlOrder: '');
      expect(LinkReportTemplate.body(branch), isNot(contains('محطة')));
      expect(
        LinkReportTemplate.missingFields(
          example().copyWith(stationLlOrder: ''),
        ),
        ['stationLlOrder'],
      );
      expect(
        () => EmailService.createLinkProblemMessage(
          example().copyWith(branchLlOrder: ''),
        ),
        throwsArgumentError,
      );
    },
  );
  test(
    'email fields survive create, metadata edits, backup and restore',
    () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      final source = LinkLocalDataSource(db, () => 150);
      final repository = LinkRepositoryImpl(source);
      final monitor = PingMonitorService(
        database: db,
        pingService: FakePing(),
        notificationService: NotificationService(),
        settingsDataSource: FakeSettings(),
      );
      final directory = await Directory.systemTemp.createTemp('email-fields');
      try {
        final id = await AddLinkUseCase(repository)(
          name: 'ملوي',
          ipAddress: '127.0.0.1',
          site: 'فرع ملوي',
          type: 'fiber',
          interval: 30,
          branchName: ' ملوي ',
          branchLlOrder: '06203846',
          stationName: 'معصرة ملوي',
          stationLlOrder: '6203863',
        );
        await UpdateLinkUseCase(repository)(
          id: id,
          name: 'ملوي',
          ipAddress: '127.0.0.1',
          site: 'فرع ملوي',
          type: 'fiber',
          interval: 30,
          notificationsEnabled: false,
        );
        var saved = (await repository.getLinkById(id))!;
        expect(saved.branchName, 'ملوي');
        expect(saved.branchLlOrder, '06203846');
        expect(saved.stationLlOrder, '6203863');
        final backup = BackupService(
          db,
          monitor,
          databaseFile: () async => File('${directory.path}/live.db'),
        );
        await backup.backupTo('${directory.path}/snapshot.db');
        await source.updateLink(
          id: id,
          name: 'changed',
          ipAddress: '127.0.0.1',
          site: 'test',
          type: 'fiber',
          interval: 30,
          branchLlOrder: 'different',
        );
        await backup.restoreFrom(
          '${directory.path}/snapshot.db',
          recoveryPath: '${directory.path}/recovery.db',
        );
        saved = (await repository.getLinkById(id))!;
        expect(saved.branchLlOrder, '06203846');
        expect(saved.stationName, 'معصرة ملوي');
        expect(saved.notificationsEnabled, false);
      } finally {
        await monitor.stop();
        await db.close();
        await directory.delete(recursive: true);
      }
    },
  );
  test('restoring a version 4 backup leaves email fields empty', () async {
    final directory = await Directory.systemTemp.createTemp(
      'legacy-email-backup',
    );
    final file = File('${directory.path}/legacy.db');
    final legacy = AppDatabase.forTesting(NativeDatabase(file));
    await legacy.insertLink(
      LinkModel.toCompanion(
        name: 'Legacy',
        ipAddress: '127.0.0.1',
        site: 'Site',
        type: 'fiber',
        interval: 30,
      ),
    );
    for (final column in [
      'branch_name',
      'branch_ll_order',
      'station_name',
      'station_ll_order',
    ]) {
      await legacy.customStatement('ALTER TABLE links DROP COLUMN $column');
    }
    await legacy.customStatement('PRAGMA user_version=4');
    await legacy.close();
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    final monitor = PingMonitorService(
      database: db,
      pingService: FakePing(),
      notificationService: NotificationService(),
      settingsDataSource: FakeSettings(),
    );
    try {
      final backup = BackupService(
        db,
        monitor,
        databaseFile: () async => File('${directory.path}/live.db'),
      );
      await backup.restoreFrom(
        file.path,
        recoveryPath: '${directory.path}/recovery.db',
      );
      final link = (await LinkLocalDataSource(db, () => 150).getLinks()).single;
      expect(link.name, 'Legacy');
      expect(link.branchLlOrder, '');
      expect(link.stationLlOrder, '');
      expect(LinkReportTemplate.missingFields(link), contains('branchLlOrder'));
    } finally {
      await monitor.stop();
      await db.close();
      await directory.delete(recursive: true);
    }
  });
  for (final locale in ['ar', 'en']) {
    testWidgets(
      'email preview $locale shows recipient and exact body without sending',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(900, 1000));
        addTearDown(() => tester.binding.setSurfaceSize(null));
        await tester.pumpWidget(
          app(locale, LinkReportPreviewDialog(link: example())),
        );
        await tester.pumpAndSettle();
        expect(
          find.textContaining(EmailService.reportRecipient),
          findsOneWidget,
        );
        expect(find.text(LinkReportTemplate.body(example())), findsOneWidget);
        expect(
          tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
          isNotNull,
        );
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(
          app(
            locale,
            LinkReportPreviewDialog(
              link: example().copyWith(branchLlOrder: ''),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(
          tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
          isNull,
        );
        expect(
          find.text(
            LinkReportTemplate.body(
              example().copyWith(branchLlOrder: ''),
              preview: true,
            ),
          ),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox());
      },
    );
  }
}
