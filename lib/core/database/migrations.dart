import 'dart:convert';
import 'dart:io';

class AppDatabaseMigrations {
  const AppDatabaseMigrations._();

  static const int latestSchemaVersion = 1;

  static Future<int> ensureLatest({
    required String snapshotFilePath,
  }) async {
    final File snapshotFile = File(snapshotFilePath);
    Map<String, dynamic> snapshot = <String, dynamic>{};
    if (await snapshotFile.exists()) {
      final String raw = await snapshotFile.readAsString();
      if (raw.trim().isNotEmpty) {
        snapshot = jsonDecode(raw) as Map<String, dynamic>;
      }
    }

    final int currentVersion =
        (snapshot['schemaVersion'] as int?) ?? 0;
    if (currentVersion >= latestSchemaVersion) {
      return currentVersion;
    }

    snapshot['schemaVersion'] = latestSchemaVersion;
    snapshot['migrations'] = <String>[
      'v1:create_snapshot_metadata',
    ];
    await snapshotFile.writeAsString(jsonEncode(snapshot));
    return latestSchemaVersion;
  }
}
