import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:flutter_ui_fundamentals/main.dart';
import 'package:flutter_ui_fundamentals/models/course.dart';
import 'package:flutter_ui_fundamentals/providers/course_provider.dart';
import 'package:flutter_ui_fundamentals/repositories/course_repository.dart';
import 'package:flutter_ui_fundamentals/services/course_service.dart';
import 'package:flutter_ui_fundamentals/widgets/course_card.dart';

class _FailingCourseService extends CourseService {
  @override
  Future<List<Course>> loadCourses({bool simulateError = false}) async {
    throw Exception('Koneksi gagal');
  }
}

void main() {
  testWidgets('Course Explorer v2 loads courses and keeps favorites consistent',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => CourseProvider(CourseRepository(CourseService())),
        child: const MyApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Course Explorer v2'), findsOneWidget);
    expect(find.text('$studentId • $studentName'), findsOneWidget);
    expect(find.text('Git & GitHub'), findsOneWidget);
    expect(find.text('5'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);

    // Toggle favorite pada State Management (belum favorit -> favorit)
    final favButtons = find.descendant(
      of: find.byType(CourseCard),
      matching: find.byIcon(Icons.favorite_border),
    );
    await tester.ensureVisible(favButtons.first);
    await tester.tap(favButtons.first);
    await tester.pumpAndSettle();

    expect(find.text('3'), findsOneWidget);

    // Pindah ke tab Favorites dan pastikan muncul 3 favorit
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationRail),
        matching: find.text('Favorites'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Daftar Course Favorit (3)'), findsOneWidget);
  });

  testWidgets('Course Explorer v2 displays error state when loading fails',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => CourseProvider(CourseRepository(_FailingCourseService())),
        child: const MyApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('Gagal memuat data:'), findsOneWidget);
    expect(find.text('Coba Lagi'), findsOneWidget);
  });
}
