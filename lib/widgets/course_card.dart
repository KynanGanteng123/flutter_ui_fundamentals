import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/course.dart';
import '../providers/course_provider.dart';
import '../screens/course_detail_page.dart';

/// Widget kartu mata kuliah dengan local state (_isExpanded)
/// dan shared favorite state melalui CourseProvider.
class CourseCard extends StatefulWidget {
  final Course course;

  const CourseCard({super.key, required this.course});

  @override
  State<CourseCard> createState() => _CourseCardState();
}

class _CourseCardState extends State<CourseCard> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final course = widget.course;
    final isDone = course.status.toLowerCase() == 'done';

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.blue.shade100),
      ),
      child: Column(
        children: [
          ListTile(
            title: Text(
              course.title,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Color(0xFF0D3B66),
              ),
            ),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                course.status,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: isDone
                      ? const Color(0xFF00796B)
                      : const Color(0xFF0277BD),
                ),
              ),
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Consumer<CourseProvider>(
                  builder: (context, provider, _) {
                    final isFav = provider.isFavorite(course.code);
                    return IconButton(
                      tooltip: isFav ? 'Hapus dari favorit' : 'Tambah favorit',
                      icon: Icon(
                        isFav ? Icons.favorite : Icons.favorite_border,
                        color: isFav ? Colors.red : null,
                      ),
                      onPressed: () {
                        context.read<CourseProvider>().toggleFavorite(
                          course.code,
                        );
                      },
                    );
                  },
                ),
                IconButton(
                  tooltip: _isExpanded
                      ? 'Sembunyikan ringkasan'
                      : 'Lihat ringkasan',
                  icon: Icon(
                    _isExpanded ? Icons.expand_less : Icons.expand_more,
                  ),
                  onPressed: () {
                    setState(() => _isExpanded = !_isExpanded);
                  },
                ),
              ],
            ),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => CourseDetailPage(course: course),
                ),
              );
            },
          ),
          if (_isExpanded)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  '${course.code} (${course.credits} SKS) — ${course.description}',
                  style: TextStyle(color: Colors.grey.shade700),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
