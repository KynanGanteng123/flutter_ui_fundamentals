import 'package:flutter/material.dart';

// Identitas Wajib
const String studentName = 'Komang Kynan';
const String studentId = '2415051040';

void main() {
  runApp(const MyApp());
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

  final List<Map<String, dynamic>> _courses = [
    {
      'code': 'IF101',
      'title': 'Git & GitHub',
      'credits': 2,
      'status': 'done',
      'description': 'Version control, branching, commit history, dan pull request.',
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

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width >= 600;

    final body = _selectedIndex == 0 ? _buildHomeView() : _buildCoursesView();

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

  Widget _buildHomeView() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildIdentityBanner(),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              'Total Courses: ${_courses.length}',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
          ),
        ),
        const SizedBox(height: 12),
        ..._courses.take(3).map(_buildCourseTile),
      ],
    );
  }

  Widget _buildCoursesView() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildIdentityBanner(),
        const SizedBox(height: 12),
        ..._courses.map(_buildCourseTile),
      ],
    );
  }

  Widget _buildIdentityBanner() {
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

  Widget _buildCourseTile(Map<String, dynamic> course) {
    return _LocalExpandableCourseTile(
      course: course,
      onOpenDetail: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => CourseDetailBaselinePage(course: course),
          ),
        );
      },
    );
  }
}

/// Tahap 1: Contoh Local State menggunakan setState().
/// State `_isExpanded` hanya dibutuhkan oleh satu kartu course ini saja,
/// sehingga tidak perlu dimasukkan ke Provider (shared state).
class _LocalExpandableCourseTile extends StatefulWidget {
  final Map<String, dynamic> course;
  final VoidCallback onOpenDetail;

  const _LocalExpandableCourseTile({
    required this.course,
    required this.onOpenDetail,
  });

  @override
  State<_LocalExpandableCourseTile> createState() =>
      _LocalExpandableCourseTileState();
}

class _LocalExpandableCourseTileState
    extends State<_LocalExpandableCourseTile> {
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
                  tooltip: _isExpanded ? 'Sembunyikan ringkasan' : 'Lihat ringkasan',
                  icon: Icon(
                    _isExpanded ? Icons.expand_less : Icons.expand_more,
                  ),
                  onPressed: () {
                    setState(() {
                      _isExpanded = !_isExpanded;
                    });
                  },
                ),
                const Icon(Icons.chevron_right),
              ],
            ),
            onTap: widget.onOpenDetail,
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
