import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/database/app_database.dart';
import '../domain/user_entity.dart';

final Provider<UserRepository> userRepositoryProvider = Provider<UserRepository>(
  (ref) => UserRepository(ref.watch(appDatabaseProvider)),
);

class UserRepository {
  UserRepository(this._database);

  static const String userKey = 'lisv_user';

  final AppDatabase _database;

  Future<UserEntity> getUser() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? raw = prefs.getString(userKey);
    if (raw == null) {
      final UserEntity user = UserEntity.initial();
      await saveUser(user);
      return user;
    }
    return UserEntity.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  Future<UserEntity> saveUser(UserEntity user) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(userKey, jsonEncode(user.toJson()));
    await _syncSnapshot(user.toJson());
    return user;
  }

  Future<UserEntity> updateSettings(UserSettingsEntity settings) async {
    final UserEntity user = await getUser();
    return saveUser(user.copyWith(settings: settings));
  }

  Future<UserEntity> recordCompletedSession({
    required String sessionDate,
    required int focusMinutes,
    required bool caughtBug,
  }) async {
    final UserEntity user = await getUser();
    final int streak = _calculateStreak(
      previousDate: user.lastActiveDate,
      nextDate: sessionDate,
      currentStreak: user.currentStreak,
    );

    return saveUser(
      user.copyWith(
        totalFocusMinutes: user.totalFocusMinutes + focusMinutes,
        totalBugsCaught: user.totalBugsCaught + (caughtBug ? 1 : 0),
        currentStreak: streak,
        longestStreak: streak > user.longestStreak
            ? streak
            : user.longestStreak,
        lastActiveDate: sessionDate,
      ),
    );
  }

  Future<void> clearProgress() async {
    final UserEntity user = await getUser();
    await saveUser(
      user.copyWith(
        totalFocusMinutes: 0,
        totalBugsCaught: 0,
        currentStreak: 0,
        longestStreak: 0,
        clearLastActiveDate: true,
      ),
    );
  }

  int _calculateStreak({
    required String? previousDate,
    required String nextDate,
    required int currentStreak,
  }) {
    if (previousDate == null) {
      return 1;
    }
    final DateTime previous = DateTime.parse(previousDate);
    final DateTime next = DateTime.parse(nextDate);
    final int difference = next.difference(previous).inDays;
    if (difference <= 0) {
      return currentStreak == 0 ? 1 : currentStreak;
    }
    if (difference == 1) {
      return currentStreak + 1;
    }
    return 1;
  }

  Future<void> _syncSnapshot(Map<String, dynamic> value) async {
    final File file = File(_database.snapshotFilePath);
    Map<String, dynamic> snapshot = <String, dynamic>{};
    if (await file.exists()) {
      final String raw = await file.readAsString();
      if (raw.trim().isNotEmpty) {
        snapshot = jsonDecode(raw) as Map<String, dynamic>;
      }
    }
    snapshot['user'] = value;
    await file.writeAsString(jsonEncode(snapshot));
  }
}
