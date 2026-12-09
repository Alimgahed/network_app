import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:drift/native.dart';
import 'package:network_app/database/drift_database.dart';
import 'package:network_app/features/links/data/models/link_model.dart';

void main() {
  for (final version in [1, 2, 3, 4]) {
    test(
      'migrates version $version preserving links and repairing old outages',
      () async {
        final directory = await Directory.systemTemp.createTemp(
          'network-migration',
        );
        final file = File('${directory.path}/legacy.db');
        var db = AppDatabase.forTesting(NativeDatabase(file));
        try {
          await db.insertLink(
            LinkModel.toCompanion(
              name: 'legacy',
              ipAddress: '127.0.0.1',
              site: 'test',
              type: 'fiber',
              interval: 30,
            ),
          );
          await db.customStatement('PRAGMA foreign_keys=OFF');
          await db.customStatement('DROP INDEX one_open_outage');
          if (version < 4) {
            await db.customStatement(
              'ALTER TABLE links DROP COLUMN monitoring_enabled',
            );
          }
          await db.customStatement('ALTER TABLE links DROP COLUMN branch_name');
          await db.customStatement(
            'ALTER TABLE links DROP COLUMN branch_ll_order',
          );
          await db.customStatement(
            'ALTER TABLE links DROP COLUMN station_name',
          );
          await db.customStatement(
            'ALTER TABLE links DROP COLUMN station_ll_order',
          );

          if (version == 1) {
            await db.customStatement(
              'ALTER TABLE links DROP COLUMN notifications_enabled',
            );
          }
          if (version < 3) {
            await db.customStatement(
              "INSERT INTO ping_logs(link_id,status,timestamp) VALUES(999,'offline',1700000000)",
            );
            await db.customStatement(
              'INSERT INTO outages(link_id,down_time) VALUES(1,1700000000),(1,1700000001)',
            );
          } else {
            await db.customStatement(
              'CREATE UNIQUE INDEX one_open_outage ON outages(link_id) WHERE up_time IS NULL',
            );
          }
          await db.customStatement('PRAGMA user_version=$version');
          await db.close();
          db = AppDatabase.forTesting(NativeDatabase(file));
          final links = await db.getAllLinks();
          expect(links.single.name, 'legacy');
          expect(links.single.branchLlOrder, '');
          expect(links.single.stationLlOrder, '');
          expect(links.single.monitoringEnabled, true);
          expect(links.single.notificationsEnabled, true);
          expect(await db.select(db.pingLogs).get(), isEmpty);
          if (version < 3) expect(await db.countOutages(1), 1);
          expect(
            (await db.customSelect('PRAGMA foreign_keys').getSingle())
                .data
                .values
                .single,
            1,
          );
        } finally {
          await db.close();
          await directory.delete(recursive: true);
        }
      },
    );
  }
}
