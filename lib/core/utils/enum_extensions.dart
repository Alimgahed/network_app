import 'package:network_app/core/constants/link_status.dart';

/// Serialization helpers for domain enums.
extension LinkStatusX on LinkStatus {
  String get name => switch (this) {
    LinkStatus.online => 'online',
    LinkStatus.offline => 'offline',
    LinkStatus.highLatency => 'highLatency',
    LinkStatus.unknown => 'unknown',
    LinkStatus.stale => 'stale',
    LinkStatus.paused => 'paused',
  };

  static LinkStatus fromString(String value) => switch (value) {
    'stale' => LinkStatus.stale,
    'paused' => LinkStatus.paused,
    'online' => LinkStatus.online,
    'offline' => LinkStatus.offline,
    'highLatency' => LinkStatus.highLatency,
    _ => LinkStatus.unknown,
  };
}

extension LinkTypeX on LinkType {
  String get name => switch (this) {
    LinkType.fiber => 'fiber',
    LinkType.wireless => 'wireless',
    LinkType.microwave => 'microwave',
    LinkType.satellite => 'satellite',
    LinkType.other => 'other',
  };

  static LinkType fromString(String value) => switch (value) {
    'fiber' => LinkType.fiber,
    'wireless' => LinkType.wireless,
    'microwave' => LinkType.microwave,
    'satellite' => LinkType.satellite,
    _ => LinkType.other,
  };
}

extension EventTypeX on EventType {
  String get name => switch (this) {
    EventType.linkDown => 'linkDown',
    EventType.linkUp => 'linkUp',
  };

  static EventType fromString(String value) => switch (value) {
    'linkDown' => EventType.linkDown,
    'linkUp' => EventType.linkUp,
    _ => EventType.linkUp,
  };
}
