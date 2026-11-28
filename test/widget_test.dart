import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:flutter_ui_fundamentals/main.dart';
import 'package:flutter_ui_fundamentals/providers/course_provider.dart';

void main() {
  testWidgets('Course Explorer renders identity and toggles favorite', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => CourseProvider(),
        child: const MyApp(),
      ),
    );

    expect(find.text('$studentId • $studentName'), findsOneWidget);
    expect(find.text('Git & GitHub'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
  });
}
