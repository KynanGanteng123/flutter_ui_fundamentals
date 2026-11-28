import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/course.dart';

/// Tahap 9: Service / Data Source bertanggung jawab membaca data JSON asset
/// dan mengonversinya menjadi `List<Course>`.
class CourseService {
  final AssetBundle bundle;

  CourseService({AssetBundle? bundle}) : bundle = bundle ?? rootBundle;

  Future<List<Course>> loadCourses({bool simulateError = false}) async {
    if (simulateError) {
      throw Exception('Simulasi error memuat data course dari JSON.');
    }
    final jsonString = await bundle.loadString('assets/data/student_data.json');
    final data = jsonDecode(jsonString) as Map<String, dynamic>;
    final list = data['courses'] as List<dynamic>;
    return list
        .map((e) => Course.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
