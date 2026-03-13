import 'package:flutter_test/flutter_test.dart';
import 'package:life_is_summer_vacation/core/database/app_database.dart';
import 'package:life_is_summer_vacation/features/timer/data/session_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('creates and completes a session', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final SessionRepository repository = SessionRepository(AppDatabase.test());
    final startedAt = DateTime.utc(2026, 1, 1, 0, 0, 0);

    final session = await repository.create(
      startedAt: startedAt,
      baseDurationMin: 25,
    );
    final completed = await repository.complete(
      sessionId: session.id,
      endedAt: startedAt.add(const Duration(minutes: 30)),
      actualDurationMin: 30,
      overtimeMin: 5,
      capturedBugId: 99,
    );

    expect(completed, isNotNull);
    expect(completed!.actualDurationMin, 30);
    expect(completed.overtimeMin, 5);
  });
}
