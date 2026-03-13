import 'package:flutter_test/flutter_test.dart';
import 'package:life_is_summer_vacation/features/timer/application/timer_notifier.dart';
import 'package:life_is_summer_vacation/features/timer/domain/timer_state.dart';

void main() {
  test('computeTimerSnapshot uses epoch difference', () {
    final DateTime startedAt = DateTime.utc(2026, 1, 1, 0, 0, 0);
    final TimerSnapshot snapshot = computeTimerSnapshot(
      startedAt: startedAt,
      now: startedAt.add(const Duration(minutes: 27, seconds: 30)),
      baseDuration: const Duration(minutes: 25),
    );

    expect(snapshot.elapsed, const Duration(minutes: 27, seconds: 30));
    expect(snapshot.remaining, Duration.zero);
    expect(snapshot.overtime, const Duration(minutes: 2, seconds: 30));
    expect(snapshot.phase, TimerPhase.overtime);
  });
}
