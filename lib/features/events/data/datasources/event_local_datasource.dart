import 'package:drift/drift.dart';
import 'package:equatable/equatable.dart';
import 'package:network_app/core/utils/enum_extensions.dart';
import 'package:network_app/database/drift_database.dart';
import 'package:network_app/features/events/data/models/event_model.dart';
import 'package:network_app/features/events/domain/entities/event_entity.dart';

/// Local data source for event log operations via Drift.
class EventLocalDataSource {
  EventLocalDataSource(this._db);

  final AppDatabase _db;

  Stream<List<EventEntity>> watchPage(EventQuery query) {
    return _db
        .customSelect(
          """SELECT e.*, l.name AS link_name FROM events e JOIN links l ON l.id=e.link_id
      WHERE (? = '' OR instr(lower(e.message), lower(?)) > 0 OR instr(lower(l.name), lower(?)) > 0)
        AND (? = '' OR e.event_type = ?)
      ORDER BY e.timestamp DESC, e.id DESC LIMIT ? OFFSET ?""",
          variables: [
            Variable.withString(query.search),
            Variable.withString(query.search),
            Variable.withString(query.search),
            Variable.withString(query.type),
            Variable.withString(query.type),
            Variable.withInt(query.size + 1),
            Variable.withInt(query.page * query.size),
          ],
          readsFrom: {_db.events, _db.links},
        )
        .watch()
        .map(
          (rows) => rows
              .map(
                (row) => EventEntity(
                  id: row.read<int>('id'),
                  linkId: row.read<int>('link_id'),
                  linkName: row.read<String>('link_name'),
                  eventType: EventTypeX.fromString(
                    row.read<String>('event_type'),
                  ),
                  message: row.read<String>('message'),
                  timestamp: row.read<DateTime>('timestamp'),
                ),
              )
              .toList(),
        );
  }

  Stream<List<EventEntity>> watchEvents({int? limit}) {
    return _db.watchAllEvents(limit: limit).asyncMap(_mapEvents);
  }

  Future<List<EventEntity>> getEvents({int? limit}) async {
    return _mapEvents(await _db.getAllEvents(limit: limit));
  }

  Future<void> insertEvent({
    required int linkId,
    required String eventType,
    required String message,
  }) {
    return _db.insertEvent(
      EventModel.toCompanion(
        linkId: linkId,
        eventType: eventType,
        message: message,
      ),
    );
  }

  Future<List<EventEntity>> _mapEvents(List<Event> events) async {
    final links = await _db.getAllLinks();
    final linkMap = {for (final l in links) l.id: l.name};
    return events
        .map((e) => EventModel.toEntity(e, linkName: linkMap[e.linkId] ?? ''))
        .toList();
  }
}

class EventQuery extends Equatable {
  const EventQuery({
    this.search = '',
    this.type = '',
    this.page = 0,
    this.size = 50,
  });
  final String search, type;
  final int page, size;
  @override
  List<Object?> get props => [search, type, page, size];
}
