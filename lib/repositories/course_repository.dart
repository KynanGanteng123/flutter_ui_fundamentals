import '../models/course.dart';
import '../services/course_service.dart';

/// Tahap 10: Repository pattern sebagai abstraksi sumber data.
/// Provider hanya berkomunikasi dengan CourseRepository tanpa tahu apakah data
/// berasal dari asset JSON, REST API, atau database lokal.
class CourseRepository {
  final CourseService service;

  CourseRepository(this.service);

  Future<List<Course>> getCourses({bool simulateError = false}) {
    return service.loadCourses(simulateError: simulateError);
  }
}
