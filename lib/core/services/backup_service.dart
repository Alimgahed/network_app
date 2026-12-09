import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:network_app/core/utils/ip_validator.dart';
import 'package:network_app/core/services/ping_monitor_service.dart';
import 'package:network_app/database/drift_database.dart';

/// Snapshot backups and transactional restores keep the live connection valid.
class BackupService {
  BackupService(
    this._db,
    this._monitor, {
    Future<File> Function()? databaseFile,
  }) : _databaseFile = databaseFile ?? getDatabaseFile;
  final Future<File> Function() _databaseFile;
  final AppDatabase _db;
  final PingMonitorService _monitor;
  bool _busy = false;
  String? lastRecoveryPath;

  Future<bool> backupDatabase() async {
    if (_busy) throw StateError('A database operation is already running');
    _busy = true;
    try {
      final path = await FilePicker.saveFile(
        dialogTitle: 'Save database backup',
        fileName: 'network_monitor_${DateTime.now().millisecondsSinceEpoch}.db',
        type: FileType.any,
      );
      if (path == null) return false;
      await backupTo(path);
      return true;
    } finally {
      _busy = false;
    }
  }

  Future<String?> restoreDatabase() async {
    if (_busy) return 'A database operation is already running';
    _busy = true;
    try {
      final result = await FilePicker.pickFiles(
        dialogTitle: 'Select database backup',
        type: FileType.any,
      );
      final path = result?.files.single.path;
      if (path == null) return 'No file selected.';
      await restoreFrom(path);
      return null;
    } catch (e) {
      return e.toString();
    } finally {
      _busy = false;
    }
  }

  Future<void> _snapshot(String path) async {
    final liveFile = await _databaseFile();
    if (File(path).absolute.path == liveFile.absolute.path ||
        (await File(path).exists() &&
            await liveFile.exists() &&
            await FileSystemEntity.identical(path, liveFile.path))) {
      throw ArgumentError('Choose a separate backup file');
    }
    final temporary = File(
      '$path.tmp-${DateTime.now().microsecondsSinceEpoch}',
    );
    final destination = File(path);
    File? previous;
    try {
      await _db.customStatement('VACUUM INTO ?', [temporary.path]);
      if (await destination.exists()) {
        previous = await destination.rename(
          '$path.previous-${DateTime.now().microsecondsSinceEpoch}',
        );
      }
      try {
        await temporary.rename(path);
      } catch (_) {
        if (previous != null) await previous.rename(path);
        rethrow;
      }
      if (previous != null) await previous.delete();
    } finally {
      if (await temporary.exists()) await temporary.delete();
    }
  }

  Future<void> backupTo(String path) =>
      _monitor.maintenance(() => _snapshot(path));

  Future<void> restoreFrom(
    String path, {
    String? recoveryPath,
  }) => _monitor.maintenance(() async {
    if (!await File(path).exists()) {
      throw ArgumentError('Backup file does not exist');
    }
    final liveFile = await _databaseFile();
    if (File(path).absolute.path == liveFile.absolute.path ||
        (await File(path).exists() &&
            await liveFile.exists() &&
            await FileSystemEntity.identical(path, liveFile.path))) {
      throw ArgumentError('Select a backup, not the live database');
    }
    await _db.customStatement('ATTACH DATABASE ? AS restore_source', [path]);
    try {
      final check = await _db
          .customSelect('PRAGMA restore_source.quick_check')
          .get();
      if (check.length != 1 || check.single.data.values.single != 'ok') {
        throw const FormatException('Invalid SQLite backup');
      }
      final version =
          (await _db
                      .customSelect('PRAGMA restore_source.user_version')
                      .getSingle())
                  .data
                  .values
                  .single
              as int;
      if (version < 1 || version > _db.schemaVersion) {
        throw const FormatException('Unsupported backup version');
      }
      final columns = <String, List<String>>{
        'links': [
          'id',
          'name',
          'ip_address',
          'site',
          'type',
          'interval',
          'notes',
          'created_at',
        ],
        'ping_logs': ['id', 'link_id', 'latency', 'status', 'timestamp'],
        'events': ['id', 'link_id', 'event_type', 'message', 'timestamp'],
        'outages': ['id', 'link_id', 'down_time', 'up_time', 'duration'],
      };
      var hasNotifications = false;
      var hasMonitoring = false;
      final reportColumns = <String>{};
      for (final entry in columns.entries) {
        final info = await _db
            .customSelect('PRAGMA restore_source.table_info(${entry.key})')
            .get();
        final names = info.map((r) => r.read<String>('name')).toSet();
        if (!names.containsAll(entry.value)) {
          throw FormatException('Missing ${entry.key} columns');
        }
        if (entry.key == 'links') {
          hasNotifications = names.contains('notifications_enabled');
          hasMonitoring = names.contains('monitoring_enabled');
          reportColumns.addAll(names);
        }
      }
      final invalid = await _db
          .customSelect(
            "SELECT id FROM restore_source.links WHERE interval < 5 OR interval > 86400 OR trim(name) = '' OR trim(ip_address) = '' LIMIT 1",
          )
          .get();
      if (invalid.isNotEmpty) {
        throw const FormatException('Backup contains invalid link settings');
      }
      final addresses = await _db
          .customSelect('SELECT ip_address FROM restore_source.links')
          .get();
      if (addresses.any(
        (r) => !IpValidator.isValid(r.read<String>('ip_address')),
      )) {
        throw const FormatException('Backup contains invalid IP addresses');
      }
      // Keep a validated snapshot of the current data before changing anything.
      lastRecoveryPath =
          recoveryPath ??
          '${liveFile.parent.path}/recovery-${DateTime.now().microsecondsSinceEpoch}.db';
      await _snapshot(lastRecoveryPath!);
      await _db.transaction(() async {
        await _db.clearAllData();
        await _db.customStatement(
          "INSERT INTO links (id,name,ip_address,site,type,interval,notes,created_at,notifications_enabled,monitoring_enabled,branch_name,branch_ll_order,station_name,station_ll_order) SELECT id,name,ip_address,site,type,interval,notes,created_at,${hasNotifications ? 'notifications_enabled' : '1'},${hasMonitoring ? 'monitoring_enabled' : '1'},${['branch_name', 'branch_ll_order', 'station_name', 'station_ll_order'].map((c) => reportColumns.contains(c) ? c : "''").join(',')} FROM restore_source.links",
        );
        for (final table in ['ping_logs', 'events', 'outages']) {
          final fields = columns[table]!.join(',');
          // Versions before 3 did not enforce foreign keys. Match the v3
          // migration: retain history for existing links, skip orphan rows.
          final conditions = <String>[
            if (version < 3) 'link_id IN (SELECT id FROM restore_source.links)',
            if (table == 'outages')
              '(up_time IS NOT NULL OR id IN (SELECT MIN(id) FROM restore_source.outages WHERE up_time IS NULL GROUP BY link_id))',
          ];
          final filter = conditions.isEmpty
              ? ''
              : ' WHERE ${conditions.join(' AND ')}';
          await _db.customStatement(
            'INSERT INTO $table ($fields) SELECT $fields FROM restore_source.$table$filter',
          );
        }
        final foreignKeys = await _db
            .customSelect('PRAGMA main.foreign_key_check')
            .get();
        if (foreignKeys.isNotEmpty) {
          throw const FormatException('Backup contains orphan records');
        }
        await _db.populateMissingLlOrders();
        _db.markTablesUpdated({
          _db.links,
          _db.pingLogs,
          _db.events,
          _db.outages,
        });
      });
    } finally {
      await _db.customStatement('DETACH DATABASE restore_source');
    }
  });

  Future<void> clearDatabase() => _monitor.maintenance(_db.clearAllData);
}
