import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/course.dart';
import '../providers/course_provider.dart';
import '../widgets/course_card.dart';
import '../widgets/identity_banner.dart';
import 'favorites_page.dart';

/// Halaman utama Course Explorer dengan responsive navigation (NavigationRail / NavigationBar)
/// serta penanganan async state (loading, error, success).
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;

  // Local observable state untuk target sesi belajar harian.
  final ValueNotifier<int> _studyTargetNotifier = ValueNotifier<int>(2);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final provider = context.read<CourseProvider>();
      if (provider.courses.isEmpty && !provider.isLoading) {
        provider.loadCourses();
      }
    });
  }

  @override
  void dispose() {
    _studyTargetNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width >= 600;
    final provider = context.watch<CourseProvider>();

    Widget content;
    if (provider.isLoading) {
      content = const Center(child: CircularProgressIndicator());
    } else if (provider.error != null) {
      content = Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 48, color: Colors.red),
              const SizedBox(height: 12),
              Text(
                'Gagal memuat data:\n${provider.error}',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: () => context.read<CourseProvider>().loadCourses(),
                icon: const Icon(Icons.refresh),
                label: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      );
    } else {
      content = switch (_selectedIndex) {
        0 => _HomeTab(
            courses: provider.courses,
            studyTargetNotifier: _studyTargetNotifier,
          ),
        1 => _CoursesTab(courses: provider.courses),
        _ => const FavoritesPage(),
      };
    }

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
        title: const Text('Course Explorer v2'),
        actions: [
          IconButton(
            tooltip: 'Muat Ulang Data',
            icon: const Icon(Icons.refresh),
            onPressed: () => context.read<CourseProvider>().loadCourses(),
          ),
          // Tahap 15 (Kasus C): Akses cepat untuk menguji error state dari CourseService.
          PopupMenuButton<String>(
            tooltip: 'Opsi Debug',
            onSelected: (value) {
              if (value == 'simulate_error') {
                context.read<CourseProvider>().loadCourses(simulateError: true);
              } else if (value == 'reload') {
                context.read<CourseProvider>().loadCourses();
              }
            },
            itemBuilder: (context) => const [
              PopupMenuItem(
                value: 'reload',
                child: Text('Muat Ulang Normal'),
              ),
              PopupMenuItem(
                value: 'simulate_error',
                child: Text('Simulasi Error Service'),
              ),
            ],
          ),
        ],
      ),
      body: isWide
          ? Row(
              children: [
                NavigationRail(
                  selectedIndex: _selectedIndex,
                  onDestinationSelected: (index) {
                    setState(() => _selectedIndex = index);
                  },
                  labelType: NavigationRailLabelType.all,
                  destinations: const [
                    NavigationRailDestination(
                      icon: Icon(Icons.home_outlined),
                      selectedIcon: Icon(Icons.home),
                      label: Text('Home'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.menu_book_outlined),
                      selectedIcon: Icon(Icons.menu_book),
                      label: Text('Courses'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.favorite_outline),
                      selectedIcon: Icon(Icons.favorite),
                      label: Text('Favorites'),
                    ),
                  ],
                ),
                const VerticalDivider(width: 1),
                Expanded(child: content),
              ],
            )
          : content,
      bottomNavigationBar: isWide
          ? null
          : NavigationBar(
              selectedIndex: _selectedIndex,
              onDestinationSelected: (index) {
                setState(() => _selectedIndex = index);
              },
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.home_outlined),
                  selectedIcon: Icon(Icons.home),
                  label: 'Home',
                ),
                NavigationDestination(
                  icon: Icon(Icons.menu_book_outlined),
                  selectedIcon: Icon(Icons.menu_book),
                  label: 'Courses',
                ),
                NavigationDestination(
                  icon: Icon(Icons.favorite_outline),
                  selectedIcon: Icon(Icons.favorite),
                  label: 'Favorites',
                ),
              ],
            ),
    );
  }
}

class _HomeTab extends StatelessWidget {
  final List<Course> courses;
  final ValueNotifier<int> studyTargetNotifier;

  const _HomeTab({
    required this.courses,
    required this.studyTargetNotifier,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const IdentityBanner(),
        const SizedBox(height: 16),
        _SummaryRow(courseCount: courses.length),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Expanded(
                  child: ValueListenableBuilder<int>(
                    valueListenable: studyTargetNotifier,
                    builder: (context, value, child) {
                      return Text(
                        'Target Sesi Belajar Hari Ini: $value sesi',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      );
                    },
                  ),
                ),
                FilledButton.tonalIcon(
                  onPressed: () {
                    studyTargetNotifier.value++;
                  },
                  icon: const Icon(Icons.add),
                  label: const Text('Tambah'),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        ...courses.take(3).map((course) => CourseCard(course: course)),
      ],
    );
  }
}

class _CoursesTab extends StatelessWidget {
  final List<Course> courses;

  const _CoursesTab({required this.courses});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const IdentityBanner(),
        const SizedBox(height: 12),
        _SummaryRow(courseCount: courses.length),
        const SizedBox(height: 12),
        ...courses.map((course) => CourseCard(course: course)),
      ],
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final int courseCount;

  const _SummaryRow({required this.courseCount});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CourseProvider>();

    return Row(
      children: [
        Expanded(
          child: _SummaryBox(label: 'Courses', value: '$courseCount'),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _SummaryBox(
            label: 'Favorites',
            value: '${provider.favoriteCount}',
          ),
        ),
      ],
    );
  }
}

class _SummaryBox extends StatelessWidget {
  final String label;
  final String value;

  const _SummaryBox({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F8FD),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.blue.shade100),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(color: Colors.grey.shade700)),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Color(0xFF0D3B66),
            ),
          ),
        ],
      ),
    );
  }
}
