import 'package:drift/drift.dart';
import 'package:network_app/database/tables/links_table.dart';

/// Drift table definition for link status change events.
class Events extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get linkId =>
      integer().references(Links, #id, onDelete: KeyAction.cascade)();
  TextColumn get eventType => text()();
  TextColumn get message => text()();
  DateTimeColumn get timestamp => dateTime()();
}
