import 'package:flutter/material.dart';

import '../models/course.dart';
import '../widgets/identity_banner.dart';

/// Halaman detail mata kuliah.
class CourseDetailPage extends StatelessWidget {
  final Course course;

  const CourseDetailPage({super.key, required this.course});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
        title: Text(course.title),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const IdentityBanner(),
            const SizedBox(height: 16),
            Text(
              '${course.code} - ${course.title}',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text('SKS: ${course.credits} | Status: ${course.status}'),
            const SizedBox(height: 12),
            Text(course.description),
          ],
        ),
      ),
    );
  }
}
