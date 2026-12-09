import 'dart:io';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:network_app/database/drift_database.dart';
import 'package:network_app/features/links/data/datasources/link_local_datasource.dart';
import 'package:network_app/features/events/data/datasources/event_local_datasource.dart';

// Optional audit of a SQLite snapshot. Never opens the live database.
void main() {
  final path = Platform.environment['NETWORK_APP_AUDIT_SNAPSHOT'];
  test(
    'restored snapshot lists, details and event pagination',
    () async {
      final db = AppDatabase.forTesting(
        NativeDatabase.createInBackground(File(path!)),
      );
      try {
        final source = LinkLocalDataSource(db, () => 150);
        final times = <int>[];
        for (var i = 0; i < 6; i++) {
          final timer = Stopwatch()..start();
          final links = await source.getLinks();
          times.add(timer.elapsedMilliseconds);
          expect(links.length, 21);
          expect(links.map((l) => l.id).toSet().length, 21);
        }
        final detailsTimer = Stopwatch()..start();
        for (final link in await source.getLinks()) {
          final details = await source.getLinkDetails(link.id);
          expect(details, isNotNull);
          expect(details!.name, link.name);
          expect(details.lastPing, isNotNull);
        }
        final events = EventLocalDataSource(db);
        final eventTimer = Stopwatch()..start();
        final first = await events.watchPage(const EventQuery()).first;
        final second = await events.watchPage(const EventQuery(page: 1)).first;
        expect(first.length, 51);
        expect(second.length, 51);
        expect(
          first
              .take(50)
              .map((e) => e.id)
              .toSet()
              .intersection(second.take(50).map((e) => e.id).toSet()),
          isEmpty,
        );
        final eventMs = eventTimer.elapsedMilliseconds;
        final search = await events
            .watchPage(EventQuery(search: first.first.linkName))
            .first;
        expect(search, isNotEmpty);
        expect(
          await db.customSelect('PRAGMA foreign_key_check').get(),
          isEmpty,
        );
        // ignore: avoid_print
        print(
          'Actual snapshot list ms: $times; 21 details + event pages ms: ${detailsTimer.elapsedMilliseconds}; event pages ms: $eventMs',
        );
      } finally {
        await db.close();
      }
    },
    skip: path == null
        ? 'Set NETWORK_APP_AUDIT_SNAPSHOT to an isolated restored database copy'
        : false,
  );
}
