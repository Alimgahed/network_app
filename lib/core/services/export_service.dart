import 'dart:convert';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:network_app/core/constants/app_constants.dart';
import 'package:network_app/core/services/ping_monitor_service.dart';
import 'package:network_app/features/links/domain/entities/link_entity.dart';

class ExportService {
  // Quote CSV cells and neutralize spreadsheet formula prefixes in user data.
  static String cell(Object? value) {
    var text = value?.toString() ?? '';
    if (RegExp(r'^\s*[=+@\-\t\r]').hasMatch(text)) text = "'$text";
    return '"${text.replaceAll('"', '""')}"';
  }

  static String linksCsv(List<LinkEntity> links) => [
    [
      'Name',
      'IP',
      'Site',
      'Type',
      'Interval seconds',
      'Status',
      'Latency ms',
      'Last check',
      'Probe success last 500 (%)',
      'Notes',
    ].map(cell).join(','),
    ...links.map(
      (l) => [
        l.name,
        l.ipAddress,
        l.site,
        l.type.name,
        l.interval,
        l.currentStatus.name,
        l.lastLatency,
        l.lastCheck?.toIso8601String(),
        l.uptimePercentage.isNaN ? null : l.uptimePercentage,
        l.notes,
      ].map(cell).join(','),
    ),
  ].join('\r\n');

  static Future<bool> exportLinks(List<LinkEntity> links) async {
    final path = await FilePicker.saveFile(
      dialogTitle: 'Export links CSV',
      fileName: 'network_links.csv',
      type: FileType.any,
    );
    if (path == null) return false;
    await File(path).writeAsString('\uFEFF${linksCsv(links)}', flush: true);
    return true;
  }

  static Map<String, Object?> diagnostics(MonitorHealth health) => {
    'appVersion': AppConstants.appVersion,
    'generatedAt': DateTime.now().toUtc().toIso8601String(),
    'os': Platform.operatingSystem,
    'running': health.running,
    'links': health.total,
    'active': health.active,
    'queued': health.queued,
    'completed': health.completed,
    'errors': health.errors,
    'lastCheck': health.lastCheck?.toUtc().toIso8601String(),
  };
  static Future<bool> exportDiagnostics(MonitorHealth health) async {
    final path = await FilePicker.saveFile(
      dialogTitle: 'Export diagnostics',
      fileName: 'network_diagnostics.json',
      type: FileType.any,
    );
    if (path == null) return false;
    await File(path).writeAsString(
      const JsonEncoder.withIndent('  ').convert(diagnostics(health)),
      flush: true,
    );
    return true;
  }
}
