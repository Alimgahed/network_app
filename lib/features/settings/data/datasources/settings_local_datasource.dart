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
    try {
      final file = await _getFile();
      if (!await file.exists()) return _cached;
      final content = await file.readAsString();
      final json = jsonDecode(content) as Map<String, dynamic>;
      _cached = AppSettingsEntity(
        locale: Locale(json['languageCode'] as String? ?? 'en'),
        highLatencyThresholdMs:
            json['highLatencyThresholdMs'] as int? ?? AppConstants.defaultHighLatencyThresholdMs,
        notificationsEnabled: json['notificationsEnabled'] as bool? ?? true,
        monitoringEnabled: json['monitoringEnabled'] as bool? ?? true,
      );
      return _cached;
    } catch (_) {
      return _cached;
    }
  }

  AppSettingsEntity get cached => _cached;

  Future<void> save(AppSettingsEntity settings) async {
    _cached = settings;
    final file = await _getFile();
    await file.writeAsString(
      jsonEncode({
        'languageCode': settings.locale.languageCode,
        'highLatencyThresholdMs': settings.highLatencyThresholdMs,
        'notificationsEnabled': settings.notificationsEnabled,
        'monitoringEnabled': settings.monitoringEnabled,
      }),
    );
  }
}
