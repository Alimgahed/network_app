import 'package:drift/drift.dart';

/// Drift table definition for monitored network links.
class Links extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  TextColumn get ipAddress => text()();
  TextColumn get site => text()();
  TextColumn get type => text()();
  IntColumn get interval => integer()();
  TextColumn get notes => text().withDefault(const Constant(''))();
  TextColumn get branchName => text().withDefault(const Constant(''))();
  TextColumn get branchLlOrder => text().withDefault(const Constant(''))();
  TextColumn get stationName => text().withDefault(const Constant(''))();
  TextColumn get stationLlOrder => text().withDefault(const Constant(''))();
  DateTimeColumn get createdAt => dateTime()();
  BoolColumn get monitoringEnabled =>
      boolean().withDefault(const Constant(true))();
  BoolColumn get notificationsEnabled =>
      boolean().withDefault(const Constant(true))();
}
