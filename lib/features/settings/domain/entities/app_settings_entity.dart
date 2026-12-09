import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

/// Application settings stored in preferences.
class AppSettingsEntity extends Equatable {
  const AppSettingsEntity({
    required this.locale,
    required this.highLatencyThresholdMs,
    required this.notificationsEnabled,
    required this.monitoringEnabled,
    this.failureThreshold = 3,
    this.recoveryThreshold = 2,
    this.maxConcurrentPings = 8,
    this.keepPingSamples = 10000,
  });

  final Locale locale;
  final int highLatencyThresholdMs;
  final bool notificationsEnabled;
  final bool monitoringEnabled;
  final int failureThreshold;
  final int recoveryThreshold;
  final int maxConcurrentPings;
  final int keepPingSamples;

  AppSettingsEntity copyWith({
    Locale? locale,
    int? highLatencyThresholdMs,
    bool? notificationsEnabled,
    bool? monitoringEnabled,
    int? failureThreshold,
    int? recoveryThreshold,
    int? maxConcurrentPings,
    int? keepPingSamples,
  }) {
    return AppSettingsEntity(
      locale: locale ?? this.locale,
      highLatencyThresholdMs:
          highLatencyThresholdMs ?? this.highLatencyThresholdMs,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      monitoringEnabled: monitoringEnabled ?? this.monitoringEnabled,
      failureThreshold: failureThreshold ?? this.failureThreshold,
      recoveryThreshold: recoveryThreshold ?? this.recoveryThreshold,
      maxConcurrentPings: maxConcurrentPings ?? this.maxConcurrentPings,
      keepPingSamples: keepPingSamples ?? this.keepPingSamples,
    );
  }

  @override
  List<Object?> get props => [
    locale,
    highLatencyThresholdMs,
    notificationsEnabled,
    monitoringEnabled,
    failureThreshold,
    recoveryThreshold,
    maxConcurrentPings,
    keepPingSamples,
  ];
}
