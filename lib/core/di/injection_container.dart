import 'package:get_it/get_it.dart';
import 'package:network_app/core/services/backup_service.dart';
import 'package:network_app/core/services/notification_service.dart';
import 'package:network_app/core/services/ping_monitor_service.dart';
import 'package:network_app/core/services/ping_service.dart';
import 'package:network_app/core/services/trace_service.dart';
import 'package:network_app/database/drift_database.dart';
import 'package:network_app/features/dashboard/data/repositories/dashboard_repository_impl.dart';
import 'package:network_app/features/dashboard/domain/repositories/dashboard_repository.dart';
import 'package:network_app/features/dashboard/domain/usecases/get_dashboard_stats_usecase.dart';
import 'package:network_app/features/events/data/datasources/event_local_datasource.dart';
import 'package:network_app/features/events/data/repositories/event_repository_impl.dart';
import 'package:network_app/features/events/domain/repositories/event_repository.dart';
import 'package:network_app/features/events/domain/usecases/get_events_usecase.dart';
import 'package:network_app/features/links/data/datasources/link_local_datasource.dart';
import 'package:network_app/features/links/data/repositories/link_repository_impl.dart';
import 'package:network_app/features/links/domain/repositories/link_repository.dart';
import 'package:network_app/features/links/domain/usecases/add_link_usecase.dart';
import 'package:network_app/features/links/domain/usecases/delete_link_usecase.dart';
import 'package:network_app/features/links/domain/usecases/get_link_details_usecase.dart';
import 'package:network_app/features/links/domain/usecases/get_links_usecase.dart';
import 'package:network_app/features/links/domain/usecases/update_link_usecase.dart';
import 'package:network_app/features/settings/data/datasources/settings_local_datasource.dart';
import 'package:network_app/features/settings/data/repositories/settings_repository_impl.dart'
    show SettingsRepositoryImpl;
import 'package:network_app/features/settings/domain/repositories/settings_repository.dart';

final sl = GetIt.instance;

void _registerIfAbsent<T extends Object>(T Function() factory) {
  if (!sl.isRegistered<T>()) {
    sl.registerLazySingleton<T>(factory);
  }
}

/// Registers all dependencies in the service locator.
Future<void> initDependencies() async {
  if (sl.isRegistered<AppDatabase>()) {
    _registerIfAbsent<TraceService>(TraceService.new);
    return;
  }

  // Database
  sl.registerLazySingleton<AppDatabase>(AppDatabase.new);

  // Core services
  sl.registerLazySingleton(PingService.new);
  sl.registerLazySingleton(TraceService.new);
  sl.registerLazySingleton(NotificationService.new);
  sl.registerLazySingleton(SettingsLocalDataSource.new);
  sl.registerLazySingleton(() => BackupService(sl(), sl()));

  // Data sources
  sl.registerLazySingleton<LinkLocalDataSource>(
    () => LinkLocalDataSource(
      sl(),
      () => sl<SettingsLocalDataSource>().cached.highLatencyThresholdMs,
    ),
  );
  sl.registerLazySingleton(() => EventLocalDataSource(sl()));

  // Repositories
  sl.registerLazySingleton<LinkRepository>(() => LinkRepositoryImpl(sl()));
  sl.registerLazySingleton<EventRepository>(() => EventRepositoryImpl(sl()));
  sl.registerLazySingleton<DashboardRepository>(
    () => DashboardRepositoryImpl(sl()),
  );
  sl.registerLazySingleton<SettingsRepositoryImpl>(
    () => SettingsRepositoryImpl(sl()),
  );
  sl.registerLazySingleton<SettingsRepository>(
    () => sl<SettingsRepositoryImpl>(),
  );

  // Use cases
  sl.registerLazySingleton(() => GetLinksUseCase(sl()));
  sl.registerLazySingleton(() => GetLinkDetailsUseCase(sl()));
  sl.registerLazySingleton(() => AddLinkUseCase(sl()));
  sl.registerLazySingleton(() => UpdateLinkUseCase(sl()));
  sl.registerLazySingleton(() => DeleteLinkUseCase(sl()));
  sl.registerLazySingleton(() => GetDashboardStatsUseCase(sl()));
  sl.registerLazySingleton(() => GetEventsUseCase(sl()));

  // Monitoring
  sl.registerLazySingleton(
    () => PingMonitorService(
      database: sl(),
      pingService: sl(),
      notificationService: sl(),
      settingsDataSource: sl(),
    ),
  );

  // Load settings and notifications
  await sl<SettingsRepositoryImpl>().initialize();
  try {
    await sl<NotificationService>().initialize();
  } catch (_) {
    // Monitoring remains available when OS notifications are unavailable.
  }
}
