import 'package:drift/drift.dart' as drift;
import 'package:network_app/core/utils/enum_extensions.dart';
import 'package:network_app/database/drift_database.dart';
import 'package:network_app/features/events/domain/entities/event_entity.dart';

/// Data model for event log entries.
class EventModel {
  EventModel._();

  static EventEntity toEntity(Event event, {String linkName = ''}) {
    return EventEntity(
      id: event.id,
      linkId: event.linkId,
      linkName: linkName,
      eventType: EventTypeX.fromString(event.eventType),
      message: event.message,
      timestamp: event.timestamp,
    );
  }

  static EventsCompanion toCompanion({
    required int linkId,
    required String eventType,
    required String message,
    DateTime? timestamp,
  }) {
    return EventsCompanion(
      linkId: drift.Value(linkId),
      eventType: drift.Value(eventType),
      message: drift.Value(message),
      timestamp: drift.Value(timestamp ?? DateTime.now()),
    );
  }
}
