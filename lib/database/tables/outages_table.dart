import 'package:drift/drift.dart';
import 'package:network_app/database/tables/links_table.dart';

/// Drift table definition for link outage records.
class Outages extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get linkId =>
      integer().references(Links, #id, onDelete: KeyAction.cascade)();
  DateTimeColumn get downTime => dateTime()();
  DateTimeColumn get upTime => dateTime().nullable()();
  IntColumn get duration => integer().nullable()();
}
