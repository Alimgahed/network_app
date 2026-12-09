import 'package:drift/drift.dart';
import 'package:network_app/database/tables/links_table.dart';

/// Drift table definition for ping check results.
class PingLogs extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get linkId =>
      integer().references(Links, #id, onDelete: KeyAction.cascade)();
  RealColumn get latency => real().nullable()();
  TextColumn get status => text()();
  DateTimeColumn get timestamp => dateTime()();
}
