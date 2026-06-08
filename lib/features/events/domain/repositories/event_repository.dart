import 'package:network_app/features/events/domain/entities/event_entity.dart';

/// Contract for event log operations.
abstract class EventRepository {
  Stream<List<EventEntity>> watchEvents({int? limit});

  Future<List<EventEntity>> getEvents({int? limit});

  Future<void> logEvent({
    required int linkId,
    required String eventType,
    required String message,
  });
}
