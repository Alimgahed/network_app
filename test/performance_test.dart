import 'package:flutter_test/flutter_test.dart';
import 'package:drift/native.dart';
import 'package:network_app/database/drift_database.dart';
import 'package:network_app/features/links/data/models/link_model.dart';
import 'package:network_app/features/links/data/datasources/link_local_datasource.dart';

void main() {
  test(
    'bounded aggregate query benchmark with 100 links and 100000 samples',
    () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      try {
        await db.batch((b) {
          for (var i = 1; i <= 100; i++) {
            b.insert(
              db.links,
              LinkModel.toCompanion(
                id: i,
                name: 'link$i',
                ipAddress: '127.0.0.1',
                site: 'test',
                type: 'fiber',
                interval: 30,
              ),
            );
          }
        });
        await db.customStatement(
          "WITH RECURSIVE seq(n) AS (SELECT 1 UNION ALL SELECT n+1 FROM seq WHERE n<100000) INSERT INTO ping_logs(link_id,latency,status,timestamp) SELECT ((n-1)%100)+1,10.0,'online',1700000000+n FROM seq",
        );
        final source = LinkLocalDataSource(db, () => 150);
        final times = <int>[];
        for (var i = 0; i < 3; i++) {
          final watch = Stopwatch()..start();
          final rows = await source.getLinks();
          times.add(watch.elapsedMilliseconds);
          expect(rows.length, 100);
          expect(rows.every((r) => r.uptimePercentage == 100), true);
        }
        // Diagnostic, not a flaky timing assertion.
        // ignore: avoid_print
        print('100 links / 100000 samples, aggregate query ms: $times');
      } finally {
        await db.close();
      }
    },
  );
}
