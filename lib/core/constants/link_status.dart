/// Represents the operational status of a monitored link.
enum LinkStatus {
  online,
  offline,
  highLatency,
  paused,
  stale,
  unknown;

  bool get isReachable => this == online || this == highLatency;
}

/// Types of network links supported by the system.
enum LinkType { fiber, wireless, microwave, satellite, other }

/// Event types recorded in the event log.
enum EventType { linkDown, linkUp }
