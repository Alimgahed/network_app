import 'package:network_app/features/settings/domain/entities/app_settings_entity.dart';

/// Contract for application settings persistence.
abstract class SettingsRepository {
  Stream<AppSettingsEntity> watchSettings();

  Future<AppSettingsEntity> getSettings();

  Future<void> saveSettings(AppSettingsEntity settings);
}
