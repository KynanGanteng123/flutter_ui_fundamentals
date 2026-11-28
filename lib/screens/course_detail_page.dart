import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/course.dart';
import '../providers/course_provider.dart';
import '../widgets/identity_banner.dart';

/// Halaman detail mata kuliah yang terhubung ke shared favorite state.
class CourseDetailPage extends StatelessWidget {
  final Course course;

  const CourseDetailPage({super.key, required this.course});

  @override
  Widget build(BuildContext context) {
    final isFavorite = context.watch<CourseProvider>().isFavorite(course.code);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
        title: Text(course.title),
        actions: [
          IconButton(
            tooltip: isFavorite ? 'Hapus dari favorit' : 'Tambah ke favorit',
            icon: Icon(
              isFavorite ? Icons.favorite : Icons.favorite_border,
              color: isFavorite ? Colors.red.shade200 : Colors.white,
            ),
            onPressed: () {
              context.read<CourseProvider>().toggleFavorite(course.code);
            },
          ),
        ],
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
            const SizedBox(height: 8),
            Chip(
              avatar: Icon(
                isFavorite ? Icons.favorite : Icons.favorite_border,
                color: isFavorite ? Colors.red : Colors.grey,
                size: 18,
              ),
              label: Text(
                isFavorite ? 'Status: Favorit' : 'Status: Bukan Favorit',
              ),
            ),
            const SizedBox(height: 12),
            Text(course.description),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: () {
                context.read<CourseProvider>().toggleFavorite(course.code);
              },
              icon: Icon(isFavorite ? Icons.favorite_border : Icons.favorite),
              label: Text(
                isFavorite ? 'Hapus dari Favorit' : 'Tambahkan ke Favorit',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
