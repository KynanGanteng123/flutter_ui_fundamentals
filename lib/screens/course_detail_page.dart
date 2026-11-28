import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/course.dart';
import '../providers/course_provider.dart';
import '../widgets/identity_banner.dart';

/// Halaman detail mata kuliah yang terhubung ke shared favorite state
/// serta mencontohkan pengecekan `mounted` sebelum `setState()` setelah async (Tahap 15 Kasus D).
class CourseDetailPage extends StatefulWidget {
  final Course course;

  const CourseDetailPage({super.key, required this.course});

  @override
  State<CourseDetailPage> createState() => _CourseDetailPageState();
}

class _CourseDetailPageState extends State<CourseDetailPage> {
  bool _isMarkingProgress = false;
  String? _localStatusMessage;

  Future<void> _verifyCompletionAsync() async {
    setState(() {
      _isMarkingProgress = true;
      _localStatusMessage = null;
    });

    await Future<void>.delayed(const Duration(milliseconds: 400));

    // Tahap 15 (Kasus D): Pastikan widget masih mounted sebelum memanggil setState().
    if (!mounted) return;

    setState(() {
      _isMarkingProgress = false;
      _localStatusMessage =
          'Progres ${widget.course.code} terverifikasi (${widget.course.status}).';
    });
  }

  @override
  Widget build(BuildContext context) {
    final course = widget.course;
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
            Wrap(
              spacing: 12,
              runSpacing: 8,
              children: [
                FilledButton.icon(
                  onPressed: () {
                    context.read<CourseProvider>().toggleFavorite(course.code);
                  },
                  icon: Icon(isFavorite ? Icons.favorite_border : Icons.favorite),
                  label: Text(
                    isFavorite ? 'Hapus dari Favorit' : 'Tambahkan ke Favorit',
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: _isMarkingProgress ? null : _verifyCompletionAsync,
                  icon: const Icon(Icons.verified_outlined),
                  label: Text(
                    _isMarkingProgress ? 'Memeriksa...' : 'Cek Progres Lokal',
                  ),
                ),
              ],
            ),
            if (_localStatusMessage != null) ...[
              const SizedBox(height: 12),
              Text(
                _localStatusMessage!,
                style: TextStyle(
                  color: Colors.green.shade700,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
