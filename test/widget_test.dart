import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_ui_fundamentals/main.dart';

void main() {
  testWidgets('Course Explorer baseline renders identity and courses', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('$studentId • $studentName'), findsOneWidget);
    expect(find.text('Git & GitHub'), findsOneWidget);
  });
}
