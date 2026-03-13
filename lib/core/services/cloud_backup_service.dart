import 'dart:io';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import '../database/app_database.dart';

final Provider<CloudBackupService> cloudBackupServiceProvider =
    Provider<CloudBackupService>(
  (ref) => CloudBackupService(ref.watch(appDatabaseProvider)),
);

class CloudBackupService {
  CloudBackupService(this._database);

  final AppDatabase _database;

  Future<File> backup() async {
    final Directory directory = await getApplicationDocumentsDirectory();
    final Directory backupDirectory = Directory(
      '${directory.path}${Platform.pathSeparator}lisv_backup',
    );
    if (!await backupDirectory.exists()) {
      await backupDirectory.create(recursive: true);
    }
    final File snapshotSource = File(_database.snapshotFilePath);
    final File databaseSource = File(_database.databaseFilePath);
    final File snapshotBackup = File(
      '${backupDirectory.path}${Platform.pathSeparator}snapshot.json',
    );
    final File databaseBackup = File(
      '${backupDirectory.path}${Platform.pathSeparator}lisv.isar',
    );
    final File manifest = File(
      '${backupDirectory.path}${Platform.pathSeparator}manifest.json',
    );

    if (await snapshotSource.exists()) {
      await snapshotSource.copy(snapshotBackup.path);
    } else {
      await snapshotBackup.writeAsString('{}');
    }
    if (await databaseSource.exists()) {
      await databaseSource.copy(databaseBackup.path);
    } else {
      await databaseBackup.writeAsString('');
    }
    await manifest.writeAsString(
      jsonEncode(<String, dynamic>{
        'backedUpAt': DateTime.now().toUtc().toIso8601String(),
        'schemaVersion': _database.schemaVersion,
        'files': <String>['snapshot.json', 'lisv.isar'],
      }),
    );

    return manifest;
  }

  Future<void> restore() async {
    final Directory directory = await getApplicationDocumentsDirectory();
    final Directory backupDirectory = Directory(
      '${directory.path}${Platform.pathSeparator}lisv_backup',
    );
    final File snapshotBackup = File(
      '${backupDirectory.path}${Platform.pathSeparator}snapshot.json',
    );
    final File databaseBackup = File(
      '${backupDirectory.path}${Platform.pathSeparator}lisv.isar',
    );
    final File snapshotTarget = File(_database.snapshotFilePath);
    final File databaseTarget = File(_database.databaseFilePath);

    if (await snapshotBackup.exists()) {
      await snapshotBackup.copy(snapshotTarget.path);
    }
    if (await databaseBackup.exists()) {
      await databaseBackup.copy(databaseTarget.path);
    }
  }

  Future<DateTime?> getLastBackupTime() async {
    final Directory directory = await getApplicationDocumentsDirectory();
    final File manifest = File(
      '${directory.path}${Platform.pathSeparator}lisv_backup'
      '${Platform.pathSeparator}manifest.json',
    );
    if (!await manifest.exists()) {
      return null;
    }
    final Map<String, dynamic> data =
        jsonDecode(await manifest.readAsString()) as Map<String, dynamic>;
    final String? backedUpAt = data['backedUpAt'] as String?;
    if (backedUpAt == null) {
      return manifest.lastModified();
    }
    return DateTime.parse(backedUpAt);
  }
}
