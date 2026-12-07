import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:network_app/core/di/injection_container.dart';
import 'package:network_app/core/services/backup_service.dart';
import 'package:network_app/core/services/ping_monitor_service.dart';
import 'package:network_app/features/dashboard/domain/entities/dashboard_stats_entity.dart';
import 'package:network_app/features/dashboard/domain/repositories/dashboard_repository.dart';
import 'package:network_app/features/events/domain/entities/event_entity.dart';
import 'package:network_app/features/events/domain/repositories/event_repository.dart';
import 'package:network_app/features/links/domain/entities/link_details_entity.dart';
import 'package:network_app/features/links/domain/entities/link_entity.dart';
import 'package:network_app/features/links/domain/repositories/link_repository.dart';
import 'package:network_app/features/links/domain/usecases/add_link_usecase.dart';
import 'package:network_app/features/links/domain/usecases/delete_link_usecase.dart';
import 'package:network_app/features/links/domain/usecases/update_link_usecase.dart';
import 'package:network_app/features/settings/domain/entities/app_settings_entity.dart';
import 'package:network_app/features/settings/domain/repositories/settings_repository.dart';

// Repositories
final linkRepositoryProvider = Provider<LinkRepository>((ref) => sl());
final eventRepositoryProvider = Provider<EventRepository>((ref) => sl());
final dashboardRepositoryProvider = Provider<DashboardRepository>((ref) => sl());
final settingsRepositoryProvider = Provider<SettingsRepository>((ref) => sl());

// Use cases
final addLinkUseCaseProvider = Provider<AddLinkUseCase>((ref) => sl());
final updateLinkUseCaseProvider = Provider<UpdateLinkUseCase>((ref) => sl());
final deleteLinkUseCaseProvider = Provider<DeleteLinkUseCase>((ref) => sl());

// Monitoring
final pingMonitorProvider = Provider<PingMonitorService>((ref) => sl());
final backupServiceProvider = Provider<BackupService>((ref) => sl());

// Streams
final linksStreamProvider = StreamProvider<List<LinkEntity>>((ref) {
  return ref.watch(linkRepositoryProvider).watchLinks();
});

final dashboardStatsProvider = StreamProvider<DashboardStatsEntity>((ref) {
  return ref.watch(dashboardRepositoryProvider).watchStats();
});

final eventsStreamProvider = StreamProvider<List<EventEntity>>((ref) {
  return ref.watch(eventRepositoryProvider).watchEvents();
});

final recentEventsProvider = StreamProvider<List<EventEntity>>((ref) {
  return ref.watch(eventRepositoryProvider).watchEvents(limit: 10);
});

final linkDetailsProvider =
    StreamProvider.family<LinkDetailsEntity?, int>((ref, id) {
  return ref.watch(linkRepositoryProvider).watchLinkDetails(id);
});

final settingsProvider = StreamProvider<AppSettingsEntity>((ref) {
  return ref.watch(settingsRepositoryProvider).watchSettings();
});
