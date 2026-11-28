import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/course_provider.dart';

// Identitas Wajib
const String studentName = 'Komang Kynan';
const String studentId = '2415051040';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => CourseProvider(),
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

  // Tahap 3: State favorites dimiliki parent (single source of truth).
  final Set<String> _favorites = {'IF101', 'IF102'};

  // Tahap 4: ValueNotifier untuk satu nilai sederhana tanpa setState parent.
  final ValueNotifier<int> _studyTargetNotifier = ValueNotifier<int>(2);

  @override
  void dispose() {
    _studyTargetNotifier.dispose();
    super.dispose();
  }

  final List<Map<String, dynamic>> _courses = [
    {
      'code': 'IF101',
      'title': 'Git & GitHub',
      'credits': 2,
      'status': 'done',
      'description':
          'Version control, branching, commit history, dan pull request.',
    },
    {
      'code': 'IF102',
      'title': 'Dart Fundamentals',
      'credits': 3,
      'status': 'done',
      'description': 'Tipe data, null safety, OOP, async/await, dan collection.',
    },
    {
      'code': 'IF103',
      'title': 'State Management',
      'credits': 3,
      'status': 'active',
      'description': 'Local state, shared state, ChangeNotifier, dan Provider.',
    },
    {
      'code': 'IF104',
      'title': 'Flutter Responsive UI',
      'credits': 3,
      'status': 'done',
      'description': 'LayoutBuilder, MediaQuery, NavigationRail, dan adaptive UI.',
    },
    {
      'code': 'IF105',
      'title': 'Mobile App Architecture',
      'credits': 3,
      'status': 'active',
      'description': 'Pemisahan model, service, repository, provider, dan screen.',
    },
  ];

  void _toggleFavorite(String code) {
    setState(() {
      if (_favorites.contains(code)) {
        _favorites.remove(code);
      } else {
        _favorites.add(code);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width >= 600;

    // Tahap 3: Lifting state up & Single Source of Truth.
    // Semua widget membaca data yang sama dari _favorites milik parent
    // dan mengubahnya lewat callback _toggleFavorite tanpa salinan lokal.
    final body = _selectedIndex == 0
        ? _HomeSection(
            courses: _courses,
            favorites: _favorites,
            studyTargetNotifier: _studyTargetNotifier,
            onFavoriteChanged: _toggleFavorite,
          )
        : _CoursesSection(
            courses: _courses,
            favorites: _favorites,
            onFavoriteChanged: _toggleFavorite,
          );

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
        title: const Text('Course Explorer'),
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
                Expanded(child: body),
              ],
            )
          : body,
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
  final List<Map<String, dynamic>> courses;
  final Set<String> favorites;
  final ValueNotifier<int> studyTargetNotifier;
  final ValueChanged<String> onFavoriteChanged;

  const _HomeSection({
    required this.courses,
    required this.favorites,
    required this.studyTargetNotifier,
    required this.onFavoriteChanged,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const _IdentityBanner(),
        const SizedBox(height: 16),
        // Widget 1: menampilkan jumlah favorites dari single source of truth
        _SummaryRow(
          courseCount: courses.length,
          favoriteCount: favorites.length,
        ),
        const SizedBox(height: 12),
        // Tahap 4: ValueListenableBuilder hanya me-rebuild bagian kecil ini
        // tanpa memanggil setState() pada seluruh halaman parent.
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
        // Widget 2: daftar course card yang konsisten dengan summary
        ...courses.take(3).map(
              (course) => _CourseCardLifted(
                course: course,
                isFavorite: favorites.contains(course['code']),
                onFavoriteChanged: () =>
                    onFavoriteChanged(course['code'] as String),
              ),
            ),
      ],
    );
  }
}

class _CoursesSection extends StatelessWidget {
  final List<Map<String, dynamic>> courses;
  final Set<String> favorites;
  final ValueChanged<String> onFavoriteChanged;

  const _CoursesSection({
    required this.courses,
    required this.favorites,
    required this.onFavoriteChanged,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const _IdentityBanner(),
        const SizedBox(height: 12),
        _SummaryRow(
          courseCount: courses.length,
          favoriteCount: favorites.length,
        ),
        const SizedBox(height: 12),
        ...courses.map(
          (course) => _CourseCardLifted(
            course: course,
            isFavorite: favorites.contains(course['code']),
            onFavoriteChanged: () =>
                onFavoriteChanged(course['code'] as String),
          ),
        ),
      ],
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final int courseCount;
  final int favoriteCount;

  const _SummaryRow({
    required this.courseCount,
    required this.favoriteCount,
  });

  @override
  Widget build(BuildContext context) {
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
                    '$favoriteCount',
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

class _CourseCardLifted extends StatefulWidget {
  final Map<String, dynamic> course;
  final bool isFavorite;
  final VoidCallback onFavoriteChanged;

  const _CourseCardLifted({
    required this.course,
    required this.isFavorite,
    required this.onFavoriteChanged,
  });

  @override
  State<_CourseCardLifted> createState() => _CourseCardLiftedState();
}

class _CourseCardLiftedState extends State<_CourseCardLifted> {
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
              course['title'] as String,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            subtitle: Text('${course['code']} • ${course['status']}'),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: Icon(
                    widget.isFavorite ? Icons.favorite : Icons.favorite_border,
                    color: widget.isFavorite ? Colors.red : null,
                  ),
                  onPressed: widget.onFavoriteChanged,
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
                  course['description'] as String,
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
  final Map<String, dynamic> course;

  const CourseDetailBaselinePage({super.key, required this.course});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(course['title'] as String)),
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
              '${course['code']} - ${course['title']}',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text('SKS: ${course['credits']} | Status: ${course['status']}'),
            const SizedBox(height: 12),
            Text(course['description'] as String),
          ],
        ),
      ),
    );
  }
}
