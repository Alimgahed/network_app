import 'package:network_app/features/events/data/datasources/event_local_datasource.dart';
import 'package:network_app/features/events/domain/entities/event_entity.dart';
import 'package:network_app/features/events/domain/repositories/event_repository.dart';

/// Implementation of [EventRepository] using local Drift storage.
class EventRepositoryImpl implements EventRepository {
  EventRepositoryImpl(this._dataSource);

  final EventLocalDataSource _dataSource;

  @override
  Stream<List<EventEntity>> watchEvents({int? limit}) =>
      _dataSource.watchEvents(limit: limit);

  @override
  Future<List<EventEntity>> getEvents({int? limit}) =>
      _dataSource.getEvents(limit: limit);

  @override
  Future<void> logEvent({
    required int linkId,
    required String eventType,
    required String message,
  }) =>
      _dataSource.insertEvent(
        linkId: linkId,
        eventType: eventType,
        message: message,
      );
}
