import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'models/course.dart';
import 'providers/course_provider.dart';
import 'repositories/course_repository.dart';
import 'services/course_service.dart';

// Identitas Wajib
const String studentName = 'Komang Kynan';
const String studentId = '2415051040';

void main() {
  final courseService = CourseService();
  final courseRepository = CourseRepository(courseService);

  runApp(
    ChangeNotifierProvider(
      create: (_) => CourseProvider(courseRepository),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Course Explorer - $studentId',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1565C0)),
        useMaterial3: true,
      ),
      home: const CourseExplorerBaselinePage(),
    );
  }
}

class CourseExplorerBaselinePage extends StatefulWidget {
  const CourseExplorerBaselinePage({super.key});

  @override
  State<CourseExplorerBaselinePage> createState() =>
      _CourseExplorerBaselinePageState();
}

class _CourseExplorerBaselinePageState
    extends State<CourseExplorerBaselinePage> {
  int _selectedIndex = 0;

  // Tahap 4: ValueNotifier untuk satu nilai sederhana tanpa setState parent.
  final ValueNotifier<int> _studyTargetNotifier = ValueNotifier<int>(2);

  @override
  void initState() {
    super.initState();
    // Tahap 11: Panggil loadCourses sekali saat inisialisasi, bukan di build().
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
      content = _selectedIndex == 0
          ? _HomeSection(
              courses: provider.courses,
              studyTargetNotifier: _studyTargetNotifier,
            )
          : _CoursesSection(courses: provider.courses);
    }

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
        title: const Text('Course Explorer'),
        actions: [
          IconButton(
            tooltip: 'Muat Ulang Data',
            icon: const Icon(Icons.refresh),
            onPressed: () => context.read<CourseProvider>().loadCourses(),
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
              ],
            ),
    );
  }
}

class _HomeSection extends StatelessWidget {
  final List<Course> courses;
  final ValueNotifier<int> studyTargetNotifier;

  const _HomeSection({
    required this.courses,
    required this.studyTargetNotifier,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const _IdentityBanner(),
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
        ...courses.take(3).map((course) => _CourseCardProvider(course: course)),
      ],
    );
  }
}

class _CoursesSection extends StatelessWidget {
  final List<Course> courses;

  const _CoursesSection({required this.courses});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const _IdentityBanner(),
        const SizedBox(height: 12),
        _SummaryRow(courseCount: courses.length),
        const SizedBox(height: 12),
        ...courses.map((course) => _CourseCardProvider(course: course)),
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
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Courses'),
                  Text(
                    '$courseCount',
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Favorites'),
                  Text(
                    '${provider.favoriteCount}',
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _IdentityBanner extends StatelessWidget {
  const _IdentityBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF2FC),
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Text(
        '$studentId • $studentName',
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: Color(0xFF0D3B66),
        ),
      ),
    );
  }
}

class _CourseCardProvider extends StatefulWidget {
  final Course course;

  const _CourseCardProvider({required this.course});

  @override
  State<_CourseCardProvider> createState() => _CourseCardProviderState();
}

class _CourseCardProviderState extends State<_CourseCardProvider> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final course = widget.course;

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Column(
        children: [
          ListTile(
            title: Text(
              course.title,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            subtitle: Text('${course.code} • ${course.status}'),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Consumer<CourseProvider>(
                  builder: (context, provider, _) {
                    final isFav = provider.isFavorite(course.code);
                    return IconButton(
                      icon: Icon(
                        isFav ? Icons.favorite : Icons.favorite_border,
                        color: isFav ? Colors.red : null,
                      ),
                      onPressed: () {
                        context.read<CourseProvider>().toggleFavorite(course.code);
                      },
                    );
                  },
                ),
                IconButton(
                  icon: Icon(
                    _isExpanded ? Icons.expand_less : Icons.expand_more,
                  ),
                  onPressed: () => setState(() => _isExpanded = !_isExpanded),
                ),
              ],
            ),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => CourseDetailBaselinePage(course: course),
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
                  course.description,
                  style: TextStyle(color: Colors.grey.shade700),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class CourseDetailBaselinePage extends StatelessWidget {
  final Course course;

  const CourseDetailBaselinePage({super.key, required this.course});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(course.title)),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '$studentId • $studentName',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Text(
              '${course.code} - ${course.title}',
              style: Theme.of(context).textTheme.headlineSmall,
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
