import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/course_provider.dart';
import '../widgets/course_card.dart';
import '../widgets/identity_banner.dart';

/// Tahap 13: FavoritesPage membaca daftar course favorit dari CourseProvider
/// sebagai single source of truth lintas screen.
class FavoritesPage extends StatelessWidget {
  const FavoritesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final favoriteCourses = context.watch<CourseProvider>().favoriteCourses;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const IdentityBanner(),
        const SizedBox(height: 16),
        Text(
          'Daftar Course Favorit (${favoriteCourses.length})',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 12),
        if (favoriteCourses.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Icon(
                    Icons.favorite_border,
                    size: 48,
                    color: Colors.grey.shade500,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Belum ada course favorit. Tekan ikon hati pada daftar atau halaman detail untuk menambahkan.',
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          )
        else
          ...favoriteCourses.map((course) => CourseCard(course: course)),
      ],
    );
  }
}
