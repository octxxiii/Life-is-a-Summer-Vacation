import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/constants/timer_config.dart';
import '../../../core/services/native_timer_bridge.dart';
import '../../evolution/application/evolution_notifier.dart';
import '../../evolution/domain/bug_entity.dart';
import '../../user/data/user_repository.dart';
import '../data/session_repository.dart';
import '../domain/timer_state.dart';
import 'session_notifier.dart';

final StateNotifierProvider<TimerNotifier, TimerState> timerProvider =
    StateNotifierProvider<TimerNotifier, TimerState>(
  (ref) => TimerNotifier(
    ref,
    ref.watch(nativeTimerBridgeProvider),
  ),
);

class TimerSnapshot {
  const TimerSnapshot({
    required this.elapsed,
    required this.remaining,
    required this.overtime,
    required this.phase,
  });

  final Duration elapsed;
  final Duration remaining;
  final Duration overtime;
  final TimerPhase phase;
}

TimerSnapshot computeTimerSnapshot({
  required DateTime startedAt,
  required DateTime now,
  required Duration baseDuration,
}) {
  final Duration elapsed = now.toUtc().difference(startedAt.toUtc());
  final Duration remaining = elapsed >= baseDuration
      ? Duration.zero
      : baseDuration - elapsed;
  final Duration overtime =
      elapsed > baseDuration ? elapsed - baseDuration : Duration.zero;
  final TimerPhase phase =
      elapsed >= baseDuration ? TimerPhase.overtime : TimerPhase.focus;

  return TimerSnapshot(
    elapsed: elapsed,
    remaining: remaining,
    overtime: overtime,
    phase: phase,
  );
}

class TimerNotifier extends StateNotifier<TimerState> {
  TimerNotifier(this._ref, this._nativeTimerBridge)
      : super(
          const TimerState.initial().copyWith(
            remaining: Duration(minutes: TimerConfig.focusDurationMinutes),
          ),
        );

  final Ref _ref;
  final NativeTimerBridge _nativeTimerBridge;
  StreamSubscription<int>? _ticker;
  DateTime? _startedAt;
  bool _hasEnteredOvertime = false;
  bool _isAutoCompleting = false;

  Duration get _baseDuration =>
      const Duration(minutes: TimerConfig.focusDurationMinutes);

  Future<void> startFocus() async {
    final DateTime startedAt = DateTime.now().toUtc();
    final session =
        await _ref.read(sessionNotifierProvider.notifier).startSession(
              startedAt: startedAt,
              baseDurationMin: TimerConfig.focusDurationMinutes,
            );
    _startedAt = startedAt;
    await _nativeTimerBridge.startTimer(
      startedAtEpochMs: startedAt.millisecondsSinceEpoch,
      baseDurationMin: TimerConfig.focusDurationMinutes,
    );
    _startTicker();
    _hasEnteredOvertime = false;
    state = state.copyWith(
      remaining: _baseDuration,
      elapsed: Duration.zero,
      overtime: Duration.zero,
      phase: TimerPhase.focus,
      isRunning: true,
      isPaused: false,
      activeSessionId: session.id,
    );
  }

  /// Pauses the timer; elapsed/remaining stay fixed until [resume] or [stopAndCatch].
  Future<void> pause() async {
    if (!state.isRunning || state.isPaused) return;
    _ticker?.cancel();
    _ticker = null;
    await _nativeTimerBridge.stopTimer();
    state = state.copyWith(isPaused: true);
  }

  /// Resumes from pause using current elapsed (virtual startedAt = now - elapsed).
  Future<void> resume() async {
    if (!state.isRunning || !state.isPaused) return;
    final DateTime virtualStart =
        DateTime.now().toUtc().subtract(state.elapsed);
    _startedAt = virtualStart;
    await _nativeTimerBridge.startTimer(
      startedAtEpochMs: virtualStart.millisecondsSinceEpoch,
      baseDurationMin: TimerConfig.focusDurationMinutes,
    );
    _startTicker();
    state = state.copyWith(isPaused: false);
  }

  void _startTicker() {
    _ticker?.cancel();
    _ticker = Stream<int>.periodic(const Duration(seconds: 1), (int i) => i)
        .listen((_) => _tick());
  }

  void _tick() {
    final DateTime? startedAt = _startedAt;
    final int? sessionId = state.activeSessionId;
    if (startedAt == null || sessionId == null) {
      return;
    }

    final TimerSnapshot snapshot = computeTimerSnapshot(
      startedAt: startedAt,
      now: DateTime.now().toUtc(),
      baseDuration: _baseDuration,
    );
    state = state.copyWith(
      elapsed: snapshot.elapsed,
      remaining: snapshot.remaining,
      overtime: snapshot.overtime,
      phase: snapshot.phase,
      isRunning: true,
    );
    if (!_isAutoCompleting &&
        snapshot.overtime.inMinutes >= TimerConfig.maxOvertimeMinutes) {
      _isAutoCompleting = true;
      unawaited(stopAndCatch());
      return;
    }
    if (!_hasEnteredOvertime && snapshot.phase == TimerPhase.overtime) {
      _hasEnteredOvertime = true;
      _ref.read(sessionRepositoryProvider).markOvertime(
            sessionId: sessionId,
            overtimeMin: snapshot.overtime.inMinutes,
          );
    }
    _ref.read(evolutionProvider.notifier).updateOvertime(snapshot.overtime);
  }

  Future<void> stopAndCatch() async {
    final int? sessionId = state.activeSessionId;
    final DateTime? startedAt = _startedAt;
    if (sessionId == null || startedAt == null) {
      return;
    }

    _tick();
    await _ticker?.cancel();
    _ticker = null;
    final DateTime endedAt = DateTime.now().toUtc();
    final int actualMinutes = state.elapsed.inMinutes;
    final int overtimeMinutes = state.overtime.inMinutes;
    CapturedBugEntity? bug;
    if (actualMinutes >= TimerConfig.focusDurationMinutes) {
      bug = await _ref.read(evolutionProvider.notifier).finalizeCatch(sessionId);
      await _ref.read(sessionNotifierProvider.notifier).completeSession(
            sessionId: sessionId,
            endedAt: endedAt,
            actualDurationMin: actualMinutes,
            overtimeMin: overtimeMinutes,
            capturedBugId: bug.id,
          );
      await _ref.read(userRepositoryProvider).recordCompletedSession(
            sessionDate: _dateKey(endedAt),
            focusMinutes: actualMinutes,
            caughtBug: true,
          );
    } else {
      await _ref.read(sessionNotifierProvider.notifier).abandonSession(
            sessionId: sessionId,
            endedAt: endedAt,
            actualDurationMin: actualMinutes,
          );
      await _ref.read(userRepositoryProvider).recordCompletedSession(
            sessionDate: _dateKey(endedAt),
            focusMinutes: actualMinutes,
            caughtBug: false,
          );
    }

    await _nativeTimerBridge.stopTimer();
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.remove('active_session_epoch');
    _ref.read(evolutionProvider.notifier).reset();
    _startedAt = null;
    _hasEnteredOvertime = false;
    _isAutoCompleting = false;
    state = const TimerState.initial().copyWith(
      remaining: Duration(minutes: TimerConfig.focusDurationMinutes),
    );
  }

  Future<void> abandon() async {
    final int? sessionId = state.activeSessionId;
    if (sessionId == null) {
      return;
    }
    await _ticker?.cancel();
    _ticker = null;
    await _ref.read(sessionNotifierProvider.notifier).abandonSession(
          sessionId: sessionId,
          endedAt: DateTime.now().toUtc(),
          actualDurationMin: state.elapsed.inMinutes,
        );
    await _nativeTimerBridge.stopTimer();
    _ref.read(evolutionProvider.notifier).reset();
    _startedAt = null;
    _hasEnteredOvertime = false;
    _isAutoCompleting = false;
    state = const TimerState.initial().copyWith(
      remaining: Duration(minutes: TimerConfig.focusDurationMinutes),
    );
  }

  Future<void> recoverFromBackground() async {
    final session =
        await _ref.read(sessionNotifierProvider.notifier).restoreActiveSession();
    if (session == null) {
      return;
    }
    _startedAt = session.startedAt;
    final TimerSnapshot snapshot = computeTimerSnapshot(
      startedAt: session.startedAt,
      now: DateTime.now().toUtc(),
      baseDuration: _baseDuration,
    );
    state = state.copyWith(
      remaining: snapshot.remaining,
      elapsed: snapshot.elapsed,
      overtime: snapshot.overtime,
      phase: snapshot.phase,
      isRunning: true,
      isPaused: false,
      activeSessionId: session.id,
    );
    _hasEnteredOvertime = snapshot.phase == TimerPhase.overtime;
    _isAutoCompleting = false;
    _startTicker();
    _ref.read(evolutionProvider.notifier).updateOvertime(snapshot.overtime);
  }

  String _dateKey(DateTime value) {
    final DateTime local = value.toLocal();
    final String month = local.month.toString().padLeft(2, '0');
    final String day = local.day.toString().padLeft(2, '0');
    return '${local.year}-$month-$day';
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }
}
