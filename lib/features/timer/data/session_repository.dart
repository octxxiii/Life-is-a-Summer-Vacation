import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/database/app_database.dart';
import '../domain/session_entity.dart';

final Provider<SessionRepository> sessionRepositoryProvider =
    Provider<SessionRepository>(
  (ref) => SessionRepository(ref.watch(appDatabaseProvider)),
);

class SessionRepository {
  SessionRepository(this._database);

  static const String sessionsKey = 'lisv_sessions';
  static const String activeEpochKey = 'active_session_epoch';

  final AppDatabase _database;

  Future<List<SessionEntity>> getAllSessions() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return _readSessions(prefs);
  }

  Future<SessionEntity> create({
    required DateTime startedAt,
    required int baseDurationMin,
  }) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final List<SessionEntity> sessions = _readSessions(prefs);
    final SessionEntity session = SessionEntity(
      id: startedAt.millisecondsSinceEpoch,
      startedAt: startedAt,
      endedAt: null,
      baseDurationMin: baseDurationMin,
      actualDurationMin: 0,
      overtimeMin: 0,
      status: SessionStatus.active,
      capturedBugId: null,
      date: _dateKey(startedAt),
    );
    sessions.add(session);
    await _saveSessions(prefs, sessions);
    await prefs.setInt(activeEpochKey, startedAt.millisecondsSinceEpoch);
    return session;
  }

  Future<SessionEntity?> complete({
    required int sessionId,
    required DateTime endedAt,
    required int actualDurationMin,
    required int overtimeMin,
    required int? capturedBugId,
  }) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final List<SessionEntity> sessions = _readSessions(prefs);
    final int index = sessions.indexWhere(
      (SessionEntity item) => item.id == sessionId,
    );
    if (index < 0) {
      return null;
    }
    final SessionEntity updated = sessions[index].copyWith(
      endedAt: endedAt,
      actualDurationMin: actualDurationMin,
      overtimeMin: overtimeMin,
      status: SessionStatus.completed,
      capturedBugId: capturedBugId,
    );
    sessions[index] = updated;
    await _saveSessions(prefs, sessions);
    await prefs.remove(activeEpochKey);
    return updated;
  }

  Future<SessionEntity?> abandon({
    required int sessionId,
    required DateTime endedAt,
    required int actualDurationMin,
  }) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final List<SessionEntity> sessions = _readSessions(prefs);
    final int index = sessions.indexWhere(
      (SessionEntity item) => item.id == sessionId,
    );
    if (index < 0) {
      return null;
    }
    final SessionEntity updated = sessions[index].copyWith(
      endedAt: endedAt,
      actualDurationMin: actualDurationMin,
      overtimeMin: 0,
      status: SessionStatus.abandoned,
    );
    sessions[index] = updated;
    await _saveSessions(prefs, sessions);
    await prefs.remove(activeEpochKey);
    return updated;
  }

  Future<List<SessionEntity>> getByDate(String date) async {
    final List<SessionEntity> sessions = await getAllSessions();
    return sessions.where((SessionEntity item) => item.date == date).toList();
  }

  Future<void> clearAll() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await _saveSessions(prefs, <SessionEntity>[]);
    await prefs.remove(activeEpochKey);
  }

  Future<SessionEntity?> markOvertime({
    required int sessionId,
    required int overtimeMin,
  }) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final List<SessionEntity> sessions = _readSessions(prefs);
    final int index = sessions.indexWhere(
      (SessionEntity item) => item.id == sessionId,
    );
    if (index < 0) {
      return null;
    }
    final SessionEntity updated = sessions[index].copyWith(
      overtimeMin: overtimeMin,
      status: SessionStatus.overtime,
    );
    sessions[index] = updated;
    await _saveSessions(prefs, sessions);
    return updated;
  }

  Future<SessionEntity?> getActiveSession() async {
    final List<SessionEntity> sessions = await getAllSessions();
    for (final SessionEntity item in sessions.reversed) {
      if (
          (item.status == SessionStatus.active ||
              item.status == SessionStatus.overtime) &&
          item.endedAt == null) {
        return item;
      }
    }
    return null;
  }

  List<SessionEntity> _readSessions(SharedPreferences prefs) {
    final List<String> raw = prefs.getStringList(sessionsKey) ?? <String>[];
    return raw
        .map((String item) => SessionEntity.fromJson(
              jsonDecode(item) as Map<String, dynamic>,
            ))
        .toList();
  }

  Future<void> _saveSessions(
    SharedPreferences prefs,
    List<SessionEntity> sessions,
  ) async {
    await prefs.setStringList(
      sessionsKey,
      sessions
          .map((SessionEntity item) => jsonEncode(item.toJson()))
          .toList(),
    );
    await _syncSnapshotSection(
      'sessions',
      sessions.map((SessionEntity item) => item.toJson()).toList(),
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

  String _dateKey(DateTime value) {
    final DateTime local = value.toLocal();
    final String month = local.month.toString().padLeft(2, '0');
    final String day = local.day.toString().padLeft(2, '0');
    return '${local.year}-$month-$day';
  }
}
