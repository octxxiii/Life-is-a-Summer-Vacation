import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/session_repository.dart';
import '../domain/session_entity.dart';

final StateNotifierProvider<SessionNotifier, AsyncValue<SessionEntity?>>
    sessionNotifierProvider =
    StateNotifierProvider<SessionNotifier, AsyncValue<SessionEntity?>>(
  (ref) => SessionNotifier(ref.watch(sessionRepositoryProvider)),
);

class SessionNotifier extends StateNotifier<AsyncValue<SessionEntity?>> {
  SessionNotifier(this._repository) : super(const AsyncValue.data(null));

  final SessionRepository _repository;

  Future<SessionEntity> startSession({
    required DateTime startedAt,
    required int baseDurationMin,
  }) async {
    state = const AsyncValue.loading();
    final SessionEntity session = await _repository.create(
      startedAt: startedAt,
      baseDurationMin: baseDurationMin,
    );
    state = AsyncValue.data(session);
    return session;
  }

  Future<SessionEntity?> completeSession({
    required int sessionId,
    required DateTime endedAt,
    required int actualDurationMin,
    required int overtimeMin,
    required int? capturedBugId,
  }) async {
    state = const AsyncValue.loading();
    final SessionEntity? session = await _repository.complete(
      sessionId: sessionId,
      endedAt: endedAt,
      actualDurationMin: actualDurationMin,
      overtimeMin: overtimeMin,
      capturedBugId: capturedBugId,
    );
    state = AsyncValue.data(session);
    return session;
  }

  Future<SessionEntity?> abandonSession({
    required int sessionId,
    required DateTime endedAt,
    required int actualDurationMin,
  }) async {
    state = const AsyncValue.loading();
    final SessionEntity? session = await _repository.abandon(
      sessionId: sessionId,
      endedAt: endedAt,
      actualDurationMin: actualDurationMin,
    );
    state = const AsyncValue.data(null);
    return session;
  }

  Future<SessionEntity?> restoreActiveSession() async {
    final SessionEntity? active = await _repository.getActiveSession();
    state = AsyncValue.data(active);
    return active;
  }
}
