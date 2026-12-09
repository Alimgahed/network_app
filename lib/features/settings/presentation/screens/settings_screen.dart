import 'package:flutter/material.dart';
import 'package:network_app/core/services/email_service.dart';
import 'package:network_app/core/theme/app_colors.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:network_app/core/constants/app_constants.dart';
import 'package:network_app/core/providers/app_providers.dart';
import 'package:network_app/core/services/export_service.dart';
import 'package:network_app/core/widgets/monitor_health_card.dart';
import 'package:network_app/core/widgets/page_header.dart';
import 'package:network_app/features/settings/domain/entities/app_settings_entity.dart';
import 'package:network_app/l10n/app_localizations.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});
  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _busy = false;
  void _message(String message) {
    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    }
  }

  Future<void> _run(Future<void> Function() action) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await action();
    } catch (e) {
      _message(e.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _save(AppSettingsEntity settings) =>
      ref.read(settingsRepositoryProvider).saveSettings(settings);
  Future<bool> _confirm(String title, String message) async =>
      await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(title),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(AppLocalizations.of(context)!.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(title),
            ),
          ],
        ),
      ) ??
      false;
  Widget _settingsBanner(AppLocalizations l) => Container(
    padding: const EdgeInsets.all(28),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(20),
      gradient: const LinearGradient(
        begin: AlignmentDirectional.centerStart,
        end: AlignmentDirectional.centerEnd,
        colors: [Color(0xFF123D82), Color(0xFF338AE2)],
      ),
    ),
    child: Row(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: .12),
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Icon(
            Icons.settings_rounded,
            size: 48,
            color: Color(0xFFB2E8FF),
          ),
        ),
        const SizedBox(width: 24),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l.settings,
                style: const TextStyle(
                  fontFamily: 'Tahoma',
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                l.settingsSubtitle,
                style: const TextStyle(
                  fontFamily: 'Tahoma',
                  fontSize: 15,
                  height: 1.5,
                  color: Color(0xFFE1EEFF),
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
  Widget _section(IconData icon, String title, Widget child) => Padding(
    padding: const EdgeInsets.only(bottom: 20),
    child: Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Icon(icon, color: AppColors.primary, size: 24),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
              ],
            ),
          ),
          Padding(padding: const EdgeInsets.all(20), child: child),
        ],
      ),
    ),
  );
  Widget _number(
    String title,
    int value,
    List<int> options,
    void Function(int) changed,
  ) => ListTile(
    contentPadding: EdgeInsets.zero,
    title: Text(title),
    trailing: Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(10),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<int>(
          value: value,
          items: ({...options, value}.toList()..sort())
              .map((v) => DropdownMenuItem(value: v, child: Text('$v')))
              .toList(),
          onChanged: _busy
              ? null
              : (v) {
                  if (v != null) changed(v);
                },
        ),
      ),
    ),
  );
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final settingsAsync = ref.watch(settingsProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PageHeader(title: l10n.settings, subtitle: l10n.settingsSubtitle),
        if (_busy) const LinearProgressIndicator(),
        Expanded(
          child: settingsAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(child: Text(e.toString())),
            data: (settings) => LayoutBuilder(
              builder: (context, constraints) {
                final language = _section(
                  Icons.language,
                  l10n.language,
                  SegmentedButton<Locale>(
                    segments: [
                      ButtonSegment(
                        value: const Locale('en'),
                        label: Text(l10n.english),
                      ),
                      ButtonSegment(
                        value: const Locale('ar'),
                        label: Text(l10n.arabic),
                      ),
                    ],
                    selected: {settings.locale},
                    onSelectionChanged: _busy
                        ? null
                        : (selected) => _run(
                            () => _save(
                              settings.copyWith(locale: selected.first),
                            ),
                          ),
                  ),
                );
                final monitoring = _section(
                  Icons.tune_rounded,
                  l10n.monitoringEngine,
                  Column(
                    children: [
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(l10n.monitoringStatus),
                        subtitle: Text(
                          settings.monitoringEnabled
                              ? l10n.monitoringActive
                              : l10n.monitoringInactive,
                        ),
                        value: settings.monitoringEnabled,
                        onChanged: _busy
                            ? null
                            : (value) => _run(() async {
                                await _save(
                                  settings.copyWith(monitoringEnabled: value),
                                );
                                final monitor = ref.read(pingMonitorProvider);
                                if (value) {
                                  await monitor.start();
                                } else {
                                  await monitor.stop();
                                }
                              }),
                      ),
                      Text(l10n.alertConfirmationHelp),
                      _number(
                        l10n.failureThreshold,
                        settings.failureThreshold,
                        [1, 2, 3, 4, 5, 10],
                        (v) => _run(
                          () => _save(settings.copyWith(failureThreshold: v)),
                        ),
                      ),
                      _number(
                        l10n.recoveryThreshold,
                        settings.recoveryThreshold,
                        [1, 2, 3, 4, 5, 10],
                        (v) => _run(
                          () => _save(settings.copyWith(recoveryThreshold: v)),
                        ),
                      ),
                      _number(
                        l10n.maxConcurrentPings,
                        settings.maxConcurrentPings,
                        [1, 2, 4, 8, 16, 32],
                        (v) => _run(
                          () => _save(settings.copyWith(maxConcurrentPings: v)),
                        ),
                      ),
                      _number(
                        l10n.highLatencyThreshold,
                        settings.highLatencyThresholdMs,
                        [for (var i = 50; i <= 500; i += 25) i],
                        (v) => _run(
                          () => _save(
                            settings.copyWith(highLatencyThresholdMs: v),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
                final notifications = _section(
                  Icons.notifications_none_rounded,
                  l10n.notifications,
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(l10n.enableNotifications),
                    value: settings.notificationsEnabled,
                    onChanged: _busy
                        ? null
                        : (v) => _run(
                            () => _save(
                              settings.copyWith(notificationsEnabled: v),
                            ),
                          ),
                  ),
                );
                final database = _section(
                  Icons.storage_rounded,
                  l10n.database,
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _number(
                        l10n.keepPingSamples,
                        settings.keepPingSamples,
                        [500, 1000, 10000, 50000, 100000],
                        (v) => _run(
                          () => _save(settings.copyWith(keepPingSamples: v)),
                        ),
                      ),
                      Text(l10n.retentionHelp),
                      const SizedBox(height: 16),
                      Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: [
                          OutlinedButton.icon(
                            icon: const Icon(Icons.download),
                            label: Text(l10n.backupDatabase),
                            onPressed: _busy
                                ? null
                                : () => _run(() async {
                                    if (await ref
                                        .read(backupServiceProvider)
                                        .backupDatabase()) {
                                      _message(l10n.backupSuccess);
                                    }
                                  }),
                          ),
                          OutlinedButton.icon(
                            icon: const Icon(Icons.upload),
                            label: Text(l10n.restoreDatabase),
                            onPressed: _busy
                                ? null
                                : () => _run(() async {
                                    if (!await _confirm(
                                      l10n.restoreDatabase,
                                      l10n.confirmRestore,
                                    )) {
                                      return;
                                    }
                                    final error = await ref
                                        .read(backupServiceProvider)
                                        .restoreDatabase();
                                    if (error == null) {
                                      _message(l10n.restoreSuccess);
                                    } else if (error != 'No file selected.') {
                                      _message('${l10n.restoreFailed}: $error');
                                    }
                                  }),
                          ),
                          TextButton.icon(
                            style: TextButton.styleFrom(
                              foregroundColor: AppColors.error,
                            ),
                            icon: const Icon(Icons.delete_forever),
                            label: Text(l10n.clearDatabase),
                            onPressed: _busy
                                ? null
                                : () => _run(() async {
                                    if (!await _confirm(
                                      l10n.clearDatabase,
                                      l10n.confirmClearDatabase,
                                    )) {
                                      return;
                                    }
                                    await ref
                                        .read(backupServiceProvider)
                                        .clearDatabase();
                                    _message(l10n.clearSuccess);
                                  }),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
                final diagnostics = _section(
                  Icons.health_and_safety_outlined,
                  l10n.exportDiagnostics,
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l10n.diagnosticsHelp),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        icon: const Icon(Icons.health_and_safety_outlined),
                        label: Text(l10n.exportDiagnostics),
                        onPressed: _busy
                            ? null
                            : () => _run(() async {
                                if (await ExportService.exportDiagnostics(
                                  ref.read(pingMonitorProvider).health,
                                )) {
                                  _message(l10n.exportSuccess);
                                }
                              }),
                      ),
                    ],
                  ),
                );
                final email = _section(
                  Icons.alternate_email,
                  l10n.emailDelivery,
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l10n.emailDeliveryHelp),
                      const SizedBox(height: 16),
                      SelectableText(
                        '${l10n.emailFrom}: ${EmailService.senderAddress}',
                      ),
                      const SizedBox(height: 8),
                      SelectableText(
                        '${l10n.emailTo}: ${EmailService.reportRecipient}',
                      ),
                      const SizedBox(height: 8),
                      Text(
                        l10n.emailCc,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      ...EmailService.reportCc.map(
                        (email) => Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: SelectableText(
                            email,
                            textDirection: TextDirection.ltr,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
                final about = _section(
                  Icons.info_outline,
                  l10n.about,
                  ListTile(
                    title: Text(l10n.appTitle),
                    subtitle: Text(
                      '${l10n.version} ${AppConstants.appVersion}',
                    ),
                  ),
                );
                final primary = Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const MonitorHealthCard(),
                    const SizedBox(height: 20),
                    monitoring,
                    diagnostics,
                  ],
                );
                final secondary = Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [language, notifications, database, about],
                );
                return ListView(
                  padding: const EdgeInsets.all(24),
                  children: [
                    _settingsBanner(l10n),
                    const SizedBox(height: 20),
                    if (constraints.maxWidth >= 1000)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(flex: 6, child: primary),
                          const SizedBox(width: 20),
                          Expanded(flex: 5, child: secondary),
                        ],
                      )
                    else ...[
                      const MonitorHealthCard(),
                      const SizedBox(height: 20),
                      language,
                      monitoring,
                      notifications,
                      database,
                      diagnostics,
                      about,
                    ],
                    email,
                  ],
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}
