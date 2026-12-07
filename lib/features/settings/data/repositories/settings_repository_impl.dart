import 'dart:async';

import 'package:network_app/features/settings/data/datasources/settings_local_datasource.dart';
import 'package:network_app/features/settings/domain/entities/app_settings_entity.dart';
import 'package:network_app/features/settings/domain/repositories/settings_repository.dart';

/// Implementation of [SettingsRepository] using local JSON file storage.
class SettingsRepositoryImpl implements SettingsRepository {
  SettingsRepositoryImpl(this._dataSource);

  final SettingsLocalDataSource _dataSource;
  final _controller = StreamController<AppSettingsEntity>.broadcast();

  /// Loads persisted settings and emits the initial value to listeners.
  Future<void> initialize() async {
    final settings = await _dataSource.load();
    _controller.add(settings);
  }

  @override
  Stream<AppSettingsEntity> watchSettings() async* {
    yield await _dataSource.load();
    yield* _controller.stream;
  }

  @override
  Future<AppSettingsEntity> getSettings() => _dataSource.load();

  @override
  Future<void> saveSettings(AppSettingsEntity settings) async {
    await _dataSource.save(settings);
    _controller.add(settings);
  }
}
