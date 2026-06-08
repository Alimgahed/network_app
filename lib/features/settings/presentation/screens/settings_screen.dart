import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:network_app/core/constants/app_constants.dart';
import 'package:network_app/core/providers/app_providers.dart';
import 'package:network_app/core/theme/app_colors.dart';
import 'package:network_app/core/theme/app_spacing.dart';
import 'package:network_app/core/widgets/page_header.dart';
import 'package:network_app/features/settings/domain/entities/app_settings_entity.dart';
import 'package:network_app/l10n/app_localizations.dart';

/// Application settings screen.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final settingsAsync = ref.watch(settingsProvider);
    final monitor = ref.watch(pingMonitorProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PageHeader(title: l10n.settings),
        Expanded(
          child: settingsAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(child: Text(e.toString())),
            data: (settings) => ListView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              children: [
                _SettingsSection(
                  title: l10n.language,
                  child: SegmentedButton<Locale>(
                    segments: [
                      ButtonSegment(value: const Locale('en'), label: Text(l10n.english)),
                      ButtonSegment(value: const Locale('ar'), label: Text(l10n.arabic)),
                    ],
                    selected: {settings.locale},
                    onSelectionChanged: (selected) {
                      _saveSettings(
                        ref,
                        settings.copyWith(locale: selected.first),
                      );
                    },
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                _SettingsSection(
                  title: l10n.monitoringEngine,
                  child: SwitchListTile(
                    title: Text(l10n.monitoringStatus),
                    subtitle: Text(
                      settings.monitoringEnabled
                          ? l10n.monitoringActive
                          : l10n.monitoringInactive,
                    ),
                    value: settings.monitoringEnabled,
                    onChanged: (value) async {
                      await _saveSettings(
                        ref,
                        settings.copyWith(monitoringEnabled: value),
                      );
                      if (value) {
                        await monitor.start();
                      } else {
                        monitor.stop();
                      }
                    },
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                _SettingsSection(
                  title: l10n.notifications,
                  child: SwitchListTile(
                    title: Text(l10n.enableNotifications),
                    value: settings.notificationsEnabled,
                    onChanged: (value) => _saveSettings(
                      ref,
                      settings.copyWith(notificationsEnabled: value),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                _SettingsSection(
                  title: l10n.highLatencyThreshold,
                  child: Row(
                    children: [
                      Expanded(
                        child: Slider(
                          value: settings.highLatencyThresholdMs.toDouble(),
                          min: 50,
                          max: 500,
                          divisions: 18,
                          label: '${settings.highLatencyThresholdMs} ${l10n.ms}',
                          onChanged: (value) => _saveSettings(
                            ref,
                            settings.copyWith(
                              highLatencyThresholdMs: value.round(),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(
                        width: 80,
                        child: Text(
                          '${settings.highLatencyThresholdMs} ${l10n.ms}',
                          textAlign: TextAlign.end,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                _SettingsSection(
                  title: l10n.about,
                  child: ListTile(
                    leading: const Icon(Icons.info_outline),
                    title: Text(l10n.appTitle),
                    subtitle: Text('${l10n.version} ${AppConstants.appVersion}'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _saveSettings(WidgetRef ref, AppSettingsEntity settings) {
    return ref.read(settingsRepositoryProvider).saveSettings(settings);
  }
}

class _SettingsSection extends StatelessWidget {
  const _SettingsSection({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: AppColors.primary,
                  ),
            ),
            const SizedBox(height: AppSpacing.md),
            child,
          ],
        ),
      ),
    );
  }
}
