import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/database/app_database.dart';
import '../domain/bug_entity.dart';
import '../domain/evolution_rules.dart';

final Provider<BugRepository> bugRepositoryProvider = Provider<BugRepository>(
  (ref) => BugRepository(ref.watch(appDatabaseProvider)),
);

class BugRepository {
  BugRepository(this._database);

  static const String bugsKey = 'lisv_bugs';

  final AppDatabase _database;

  Future<CapturedBugEntity> save(CapturedBugEntity bug) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final List<CapturedBugEntity> bugs = _readBugs(prefs)..add(bug);
    await _saveBugs(prefs, bugs);
    return bug;
  }

  Future<List<CapturedBugEntity>> getAll() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return _readBugs(prefs);
  }

  Future<List<CapturedBugEntity>> getByRarity(Rarity rarity) async {
    final List<CapturedBugEntity> bugs = await getAll();
    return bugs.where((CapturedBugEntity item) => item.rarity == rarity).toList();
  }

  Future<Set<String>> getDiscoveredSpecies() async {
    final List<CapturedBugEntity> bugs = await getAll();
    return bugs.map((CapturedBugEntity item) => item.speciesId).toSet();
  }

  Future<List<BugSpecies>> getUndiscoveredSpecies(Rarity rarity) async {
    final Set<String> discovered = await getDiscoveredSpecies();
    return EvolutionRules.speciesMaster.where((BugSpecies species) {
      return species.rarity == rarity && !discovered.contains(species.id);
    }).toList();
  }

  Future<int> countByDate(String date) async {
    final List<CapturedBugEntity> bugs = await getAll();
    return bugs.where((CapturedBugEntity item) {
      final DateTime local = item.caughtAt.toLocal();
      final String month = local.month.toString().padLeft(2, '0');
      final String day = local.day.toString().padLeft(2, '0');
      return '${local.year}-$month-$day' == date;
    }).length;
  }

  Future<void> clearAll() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await _saveBugs(prefs, <CapturedBugEntity>[]);
  }

  List<CapturedBugEntity> _readBugs(SharedPreferences prefs) {
    final List<String> raw = prefs.getStringList(bugsKey) ?? <String>[];
    return raw
        .map((String item) => CapturedBugEntity.fromJson(
              jsonDecode(item) as Map<String, dynamic>,
            ))
        .toList();
  }

  Future<void> _saveBugs(
    SharedPreferences prefs,
    List<CapturedBugEntity> bugs,
  ) async {
    await prefs.setStringList(
      bugsKey,
      bugs
          .map((CapturedBugEntity item) => jsonEncode(item.toJson()))
          .toList(),
    );
    await _syncSnapshotSection(
      'bugs',
      bugs.map((CapturedBugEntity item) => item.toJson()).toList(),
    );
  }

  Future<void> _syncSnapshotSection(
    String key,
    List<Map<String, dynamic>> value,
  ) async {
    final File file = File(_database.snapshotFilePath);
    Map<String, dynamic> snapshot = <String, dynamic>{};
    if (await file.exists()) {
      final String raw = await file.readAsString();
      if (raw.trim().isNotEmpty) {
        snapshot = jsonDecode(raw) as Map<String, dynamic>;
      }
    }
    snapshot[key] = value;
    await file.writeAsString(jsonEncode(snapshot));
  }
}
