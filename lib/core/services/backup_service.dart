import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:get_it/get_it.dart';
import 'package:network_app/core/services/ping_monitor_service.dart';
import 'package:network_app/database/drift_database.dart';

class BackupService {
  BackupService(this._db);

  final AppDatabase _db;

  Future<bool> backupDatabase() async {
    try {
      final dbFile = await getDatabaseFile();
      if (!await dbFile.exists()) return false;

      final outputFile = await FilePicker.saveFile(
        dialogTitle: 'Save Database Backup',
        fileName: 'network_monitor_backup.db',
        type: FileType.any,
      );

      if (outputFile != null) {
        // Ensure all WAL data is written to the main DB file before copying
        await _db.customStatement('PRAGMA wal_checkpoint(FULL);');
        await dbFile.copy(outputFile);
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  Future<String?> restoreDatabase() async {
    try {
      final result = await FilePicker.pickFiles(
        dialogTitle: 'Select Database Backup',
        type: FileType.any,
      );

      if (result != null && result.files.single.path != null) {
        final backupFile = File(result.files.single.path!);
        if (!await backupFile.exists()) return 'Backup file does not exist.';

        final dbFile = await getDatabaseFile();

        // Stop the monitor service to prevent new queries
        try {
          final sl = GetIt.instance;
          sl<PingMonitorService>().stop();
        } catch (_) {}

        // We must close the database before overwriting it
        await _db.close();

        // Helper function to retry deleting a file
        Future<void> tryDelete(File file) async {
          int retries = 0;
          while (retries < 10) {
            try {
              if (await file.exists()) {
                await file.delete();
              }
              return;
            } catch (_) {
              retries++;
              await Future.delayed(const Duration(milliseconds: 500));
            }
          }
          throw Exception(
            'Could not delete ${file.path} because it is locked by another process.',
          );
        }

        // Delete WAL and SHM files to prevent corruption with the new database
        final walFile = File('${dbFile.path}-wal');
        final shmFile = File('${dbFile.path}-shm');
        await tryDelete(walFile);
        await tryDelete(shmFile);

        // Delete the existing database file before copying to prevent PathExistsException
        await tryDelete(dbFile);

        await backupFile.copy(dbFile.path);

        return null; // Success
      }
      return 'No file selected.';
    } catch (e) {
      return e.toString();
    }
  }
}
