import 'package:equatable/equatable.dart';
import 'package:network_app/core/constants/link_status.dart';

/// Domain entity representing a link status change event.
class EventEntity extends Equatable {
  const EventEntity({
    required this.id,
    required this.linkId,
    required this.linkName,
    required this.eventType,
    required this.message,
    required this.timestamp,
  });

  final int id;
  final int linkId;
  final String linkName;
  final EventType eventType;
  final String message;
  final DateTime timestamp;

  @override
  List<Object?> get props => [
    id,
    linkId,
    linkName,
    eventType,
    message,
    timestamp,
  ];
}
