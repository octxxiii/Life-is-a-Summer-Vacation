enum TimerPhase { idle, focus, overtime, completed }

class TimerState {
  const TimerState({
    required this.remaining,
    required this.elapsed,
    required this.overtime,
    required this.phase,
    required this.isRunning,
    required this.isPaused,
    this.activeSessionId,
  });

  const TimerState.initial()
      : remaining = const Duration(minutes: 25),
        elapsed = Duration.zero,
        overtime = Duration.zero,
        phase = TimerPhase.idle,
        isRunning = false,
        isPaused = false,
        activeSessionId = null;

  final Duration remaining;
  final Duration elapsed;
  final Duration overtime;
  final TimerPhase phase;
  final bool isRunning;
  final bool isPaused;
  final int? activeSessionId;

  TimerState copyWith({
    Duration? remaining,
    Duration? elapsed,
    Duration? overtime,
    TimerPhase? phase,
    bool? isRunning,
    bool? isPaused,
    int? activeSessionId,
    bool clearActiveSessionId = false,
  }) {
    return TimerState(
      remaining: remaining ?? this.remaining,
      elapsed: elapsed ?? this.elapsed,
      overtime: overtime ?? this.overtime,
      phase: phase ?? this.phase,
      isRunning: isRunning ?? this.isRunning,
      isPaused: isPaused ?? this.isPaused,
      activeSessionId: clearActiveSessionId
          ? null
          : activeSessionId ?? this.activeSessionId,
    );
  }
}
