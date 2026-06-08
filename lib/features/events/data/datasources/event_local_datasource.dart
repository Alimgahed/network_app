import 'package:network_app/database/drift_database.dart';
import 'package:network_app/features/events/data/models/event_model.dart';
import 'package:network_app/features/events/domain/entities/event_entity.dart';

/// Local data source for event log operations via Drift.
class EventLocalDataSource {
  EventLocalDataSource(this._db);

  final AppDatabase _db;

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
