import 'package:flutter/foundation.dart';

import '../models/course.dart';
import '../services/course_service.dart';

/// State holder menggunakan ChangeNotifier.
/// Tahap 9: Menguji CourseService sementara sebelum dipisah lewat Repository.
class CourseProvider extends ChangeNotifier {
  final CourseService _service = CourseService();

  List<Course> courses = [];
  final Set<String> favorites = {'IF101', 'IF102'};

  bool isFavorite(String code) => favorites.contains(code);

  int get favoriteCount => favorites.length;

  Future<void> fetchCoursesFromService() async {
    courses = await _service.loadCourses();
    debugPrint('CourseService loaded ${courses.length} courses');
    notifyListeners();
  }

  void toggleFavorite(String code) {
    if (favorites.contains(code)) {
      favorites.remove(code);
    } else {
      favorites.add(code);
    }
    notifyListeners();
  }
}
