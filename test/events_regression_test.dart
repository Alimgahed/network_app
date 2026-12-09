import 'package:flutter_test/flutter_test.dart';
import 'package:drift/native.dart';
import 'package:network_app/database/drift_database.dart';
import 'package:network_app/features/links/data/models/link_model.dart';
import 'package:network_app/features/events/data/models/event_model.dart';
import 'package:network_app/features/events/data/datasources/event_local_datasource.dart';

void main() {
  test(
    'event search and pagination are filtered before the SQL limit',
    () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      try {
        final id = await db.insertLink(
          LinkModel.toCompanion(
            name: 'Branch A',
            ipAddress: '127.0.0.1',
            site: 'Cairo',
            type: 'fiber',
            interval: 30,
          ),
        );
        for (var i = 0; i < 125; i++) {
          await db.insertEvent(
            EventModel.toCompanion(
              linkId: id,
              eventType: i.isEven ? 'linkDown' : 'linkUp',
              message: 'event $i',
              timestamp: DateTime(2026).add(Duration(seconds: i)),
            ),
          );
        }
        final source = EventLocalDataSource(db);
        final first = await source.watchPage(const EventQuery()).first;
        final second = await source.watchPage(const EventQuery(page: 1)).first;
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
        final filtered = await source
            .watchPage(const EventQuery(search: 'event 12', type: 'linkDown'))
            .first;
        expect(filtered.map((e) => e.message).toList(), [
          'event 124',
          'event 122',
          'event 120',
          'event 12',
        ]);
        expect(
          await source.watchPage(const EventQuery(search: "' OR 1=1 --")).first,
          isEmpty,
        );
      } finally {
        await db.close();
      }
    },
  );
}
