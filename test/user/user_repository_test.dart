import 'package:flutter_test/flutter_test.dart';
import 'package:life_is_summer_vacation/core/database/app_database.dart';
import 'package:life_is_summer_vacation/features/user/data/user_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('records streak and totals across completed sessions', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final UserRepository repository = UserRepository(AppDatabase.test());

    final first = await repository.recordCompletedSession(
      sessionDate: '2026-03-09',
      focusMinutes: 25,
      caughtBug: true,
    );
    final second = await repository.recordCompletedSession(
      sessionDate: '2026-03-10',
      focusMinutes: 40,
      caughtBug: false,
    );

    expect(first.currentStreak, 1);
    expect(second.currentStreak, 2);
    expect(second.totalFocusMinutes, 65);
    expect(second.totalBugsCaught, 1);
    expect(second.longestStreak, 2);
  });
}
