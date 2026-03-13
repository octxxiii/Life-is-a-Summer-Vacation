import 'package:flutter_test/flutter_test.dart';

import 'package:life_is_summer_vacation/main.dart';

void main() {
  testWidgets('summer vacation app renders title', (WidgetTester tester) async {
    await tester.pumpWidget(const LisvApp());
    await tester.pump();

    expect(find.text('인생은 여름방학'), findsWidgets);
  });
}
