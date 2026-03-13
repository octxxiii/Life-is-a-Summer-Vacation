import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import 'migrations.dart';

final Provider<AppDatabase> appDatabaseProvider = Provider<AppDatabase>(
  (ref) => throw UnimplementedError('AppDatabase override missing.'),
);

class AppDatabase {
  const AppDatabase({
    required this.storageDirectory,
    required this.snapshotFilePath,
    required this.databaseFilePath,
    required this.schemaVersion,
  });

  final String storageDirectory;
  final String snapshotFilePath;
  final String databaseFilePath;
  final int schemaVersion;

  static Future<AppDatabase> init() async {
    final Directory directory = await getApplicationDocumentsDirectory();
    final String snapshot =
        '${directory.path}${Platform.pathSeparator}lisv_snapshot.json';
    final String databaseFile =
        '${directory.path}${Platform.pathSeparator}lisv.isar';

    final File file = File(snapshot);
    if (!await file.exists()) {
      await file.writeAsString('{}');
    }

    final File dbFile = File(databaseFile);
    if (!await dbFile.exists()) {
      await dbFile.writeAsString('');
    }

    final int schemaVersion = await AppDatabaseMigrations.ensureLatest(
      snapshotFilePath: snapshot,
    );

    return AppDatabase(
      storageDirectory: directory.path,
      snapshotFilePath: snapshot,
      databaseFilePath: databaseFile,
      schemaVersion: schemaVersion,
    );
  }

  factory AppDatabase.test() {
    return const AppDatabase(
      storageDirectory: 'test',
      snapshotFilePath: 'test_snapshot.json',
      databaseFilePath: 'test.isar',
      schemaVersion: AppDatabaseMigrations.latestSchemaVersion,
    );
  }
}
