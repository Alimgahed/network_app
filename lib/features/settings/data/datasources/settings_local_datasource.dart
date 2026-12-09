import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'dart:io';

import 'package:network_app/core/constants/app_constants.dart';
import 'package:network_app/features/settings/domain/entities/app_settings_entity.dart';

/// Persists application settings to a JSON file.
class SettingsLocalDataSource {
  static const _fileName = 'app_settings.json';

  Future<void> _writes = Future.value();
  bool _loaded = false;

  AppSettingsEntity _cached = const AppSettingsEntity(
    locale: Locale('en'),
    highLatencyThresholdMs: AppConstants.defaultHighLatencyThresholdMs,
    notificationsEnabled: true,
    monitoringEnabled: true,
  );

  Future<File> _getFile() async {
    final dir = await getApplicationSupportDirectory();
    return File(p.join(dir.path, _fileName));
  }

  Future<AppSettingsEntity> load() async {
    if (_loaded) return _cached;
    _loaded = true;
    try {
      final file = await _getFile();
      if (!await file.exists()) return _cached;
      final content = await file.readAsString();
      final json = jsonDecode(content) as Map<String, dynamic>;
      _cached = AppSettingsEntity(
        locale: Locale(json['languageCode'] as String? ?? 'en'),
        highLatencyThresholdMs:
            (json['highLatencyThresholdMs'] as int? ??
                    AppConstants.defaultHighLatencyThresholdMs)
                .clamp(50, 500),
        notificationsEnabled: json['notificationsEnabled'] as bool? ?? true,
        monitoringEnabled: json['monitoringEnabled'] as bool? ?? true,
        failureThreshold: (json['failureThreshold'] as int? ?? 3).clamp(1, 10),
        recoveryThreshold: (json['recoveryThreshold'] as int? ?? 2).clamp(
          1,
          10,
        ),
        maxConcurrentPings: (json['maxConcurrentPings'] as int? ?? 8).clamp(
          1,
          32,
        ),
        keepPingSamples: (json['keepPingSamples'] as int? ?? 10000).clamp(
          500,
          100000,
        ),
      );
      return _cached;
    } catch (_) {
      return _cached;
    }
  }

  AppSettingsEntity get cached => _cached;

  Future<void> save(AppSettingsEntity settings) {
    final operation = _writes.then((_) async {
      final file = await _getFile();
      final temporary = File('${file.path}.tmp');
      await temporary.writeAsString(
        jsonEncode({
          'languageCode': settings.locale.languageCode,
          'highLatencyThresholdMs': settings.highLatencyThresholdMs,
          'notificationsEnabled': settings.notificationsEnabled,
          'monitoringEnabled': settings.monitoringEnabled,
          'failureThreshold': settings.failureThreshold,
          'recoveryThreshold': settings.recoveryThreshold,
          'maxConcurrentPings': settings.maxConcurrentPings,
          'keepPingSamples': settings.keepPingSamples,
        }),
        flush: true,
      );
      await temporary.rename(file.path);
      _cached = settings;
    });
    _writes = operation.catchError((Object _) {});
    return operation;
  }
}
