import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

/// Application settings stored in preferences.
class AppSettingsEntity extends Equatable {
  const AppSettingsEntity({
    required this.locale,
    required this.highLatencyThresholdMs,
    required this.notificationsEnabled,
    required this.monitoringEnabled,
  });

  final Locale locale;
  final int highLatencyThresholdMs;
  final bool notificationsEnabled;
  final bool monitoringEnabled;

  AppSettingsEntity copyWith({
    Locale? locale,
    int? highLatencyThresholdMs,
    bool? notificationsEnabled,
    bool? monitoringEnabled,
  }) {
    return AppSettingsEntity(
      locale: locale ?? this.locale,
      highLatencyThresholdMs: highLatencyThresholdMs ?? this.highLatencyThresholdMs,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      monitoringEnabled: monitoringEnabled ?? this.monitoringEnabled,
    );
  }

  @override
  List<Object?> get props => [
        locale,
        highLatencyThresholdMs,
        notificationsEnabled,
        monitoringEnabled,
      ];
}
