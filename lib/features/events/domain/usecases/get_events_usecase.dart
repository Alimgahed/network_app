import 'package:network_app/features/events/domain/entities/event_entity.dart';
import 'package:network_app/features/events/domain/repositories/event_repository.dart';

/// Retrieves event log entries.
class GetEventsUseCase {
  GetEventsUseCase(this._repository);

  final EventRepository _repository;

  Future<List<EventEntity>> call({int? limit}) =>
      _repository.getEvents(limit: limit);
}
