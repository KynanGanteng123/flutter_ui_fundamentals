import 'package:flutter/foundation.dart';

import '../models/course.dart';
import '../repositories/course_repository.dart';

/// State holder menggunakan ChangeNotifier.
/// Tahap 10: Menggunakan CourseRepository sebagai dependency, bukan CourseService/rootBundle langsung.
class CourseProvider extends ChangeNotifier {
  final CourseRepository repository;

  CourseProvider(this.repository);

  List<Course> courses = [];
  final Set<String> favorites = {'IF101', 'IF102'};

  bool isFavorite(String code) => favorites.contains(code);

  int get favoriteCount => favorites.length;

  Future<void> loadCourses({bool simulateError = false}) async {
    courses = await repository.getCourses(simulateError: simulateError);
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
