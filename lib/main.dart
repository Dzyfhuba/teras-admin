import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_web_plugins/url_strategy.dart';

void main() {
  usePathUrlStrategy();
  runApp(const MyApp());
}

final GoRouter _router = GoRouter(
  initialLocation: '/siswa/data-siswa',
  routes: [
    GoRoute(path: '/', redirect: (context, state) => '/siswa/data-siswa'),
    ShellRoute(
      builder: (context, state, child) => _AppShell(child: child),
      routes: [
        GoRoute(path: '/siswa/data-siswa', builder: (context, state) => const _PageTitle('Data Siswa')),
        GoRoute(path: '/siswa/rombel', builder: (context, state) => const _PageTitle('Rombel')),
        GoRoute(path: '/siswa/kenaikan-kelas', builder: (context, state) => const _PageTitle('Kenaikan Kelas')),
        GoRoute(path: '/rombel', builder: (context, state) => const _PageTitle('Rombel')),
        GoRoute(path: '/guru', builder: (context, state) => const _PageTitle('Data Guru')),
        GoRoute(path: '/bel-sekolah', builder: (context, state) => const _PageTitle('Bel Sekolah')),
        GoRoute(path: '/catatan-harian', builder: (context, state) => const _PageTitle('Catatan Harian')),
      ],
    ),
  ],
);

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Teras Admin',
      theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo), useMaterial3: true),
      routerConfig: _router,
    );
  }
}

class _AppShell extends StatefulWidget {
  const _AppShell({required this.child});

  final Widget child;

  @override
  State<_AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<_AppShell> {
  static const double _mobileBreakpoint = 800;
  bool _isSidebarVisible = true;

  @override
  Widget build(BuildContext context) {
    final location = GoRouter.of(context).routeInformationProvider.value.uri.path;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth <= _mobileBreakpoint;

        return Scaffold(
          appBar: AppBar(
            leading: Builder(
              builder: (context) => IconButton(
                tooltip: isMobile
                    ? 'Buka navigasi'
                    : _isSidebarVisible
                    ? 'Tutup sidebar'
                    : 'Buka sidebar',
                icon: Icon(
                  isMobile
                      ? Icons.menu
                      : _isSidebarVisible
                      ? Icons.menu_open
                      : Icons.menu,
                ),
                onPressed: () {
                  if (isMobile) {
                    Scaffold.of(context).openDrawer();
                  } else {
                    setState(() {
                      _isSidebarVisible = !_isSidebarVisible;
                    });
                  }
                },
              ),
            ),
            title: const Text('Teras Admin'),
          ),
          drawer: isMobile
              ? Drawer(
                  width: 288,
                  child: _Sidebar(
                    location: location,
                    onNavigate: (path) {
                      context.go(path);
                      Navigator.of(context).pop();
                    },
                  ),
                )
              : null,
          body: Row(
            children: [
              if (!isMobile && _isSidebarVisible) ...[
                SizedBox(
                  width: 288,
                  child: _Sidebar(location: location, onNavigate: context.go),
                ),
                const VerticalDivider(width: 1),
              ],
              Expanded(child: widget.child),
            ],
          ),
        );
      },
    );
  }
}

class _Sidebar extends StatefulWidget {
  const _Sidebar({required this.location, required this.onNavigate});

  final String location;
  final ValueChanged<String> onNavigate;

  @override
  State<_Sidebar> createState() => _SidebarState();
}

class _SidebarState extends State<_Sidebar> {
  bool _isStudentMenuExpanded = true;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Theme.of(context).colorScheme.surface,
      child: ListView(
        padding: const EdgeInsets.symmetric(vertical: 12),
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 8, 16, 20),
            child: Text('Teras Admin', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 16, 8),
            child: Text('Manajemen Siswa, Kelas dan Guru', style: Theme.of(context).textTheme.labelMedium),
          ),
          ExpansionTile(
            leading: const Icon(Icons.school_outlined),
            title: const Text('Siswa'),
            initiallyExpanded: _isStudentMenuExpanded,
            onExpansionChanged: (expanded) {
              _isStudentMenuExpanded = expanded;
            },
            childrenPadding: const EdgeInsets.only(left: 20),
            children: [
              _NavigationItem(
                icon: Icons.badge_outlined,
                label: 'Data Siswa',
                location: '/siswa/data-siswa',
                selectedLocation: widget.location,
                onTap: widget.onNavigate,
              ),
              _NavigationItem(
                icon: Icons.groups_outlined,
                label: 'Rombel',
                location: '/siswa/rombel',
                selectedLocation: widget.location,
                onTap: widget.onNavigate,
              ),
              _NavigationItem(
                icon: Icons.trending_up,
                label: 'Kenaikan Kelas',
                location: '/siswa/kenaikan-kelas',
                selectedLocation: widget.location,
                onTap: widget.onNavigate,
              ),
            ],
          ),
          _NavigationItem(
            icon: Icons.groups_outlined,
            label: 'Rombel',
            location: '/rombel',
            selectedLocation: widget.location,
            onTap: widget.onNavigate,
          ),
          _NavigationItem(
            icon: Icons.person_outline,
            label: 'Data Guru',
            location: '/guru',
            selectedLocation: widget.location,
            onTap: widget.onNavigate,
          ),
          const Padding(padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8), child: Divider()),
          _NavigationItem(
            icon: Icons.notifications_active_outlined,
            label: 'Bel Sekolah',
            location: '/bel-sekolah',
            selectedLocation: widget.location,
            onTap: widget.onNavigate,
          ),
          _NavigationItem(
            icon: Icons.note_alt_outlined,
            label: 'Catatan Harian',
            location: '/catatan-harian',
            selectedLocation: widget.location,
            onTap: widget.onNavigate,
          ),
        ],
      ),
    );
  }
}

class _NavigationItem extends StatelessWidget {
  const _NavigationItem({
    required this.icon,
    required this.label,
    required this.location,
    required this.selectedLocation,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String location;
  final String selectedLocation;
  final ValueChanged<String> onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon),
      title: Text(label),
      selected: location == selectedLocation,
      selectedTileColor: Theme.of(context).colorScheme.secondaryContainer,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      onTap: () => onTap(location),
    );
  }
}

class _PageTitle extends StatelessWidget {
  const _PageTitle(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Align(
        alignment: Alignment.topLeft,
        child: Text(title, style: Theme.of(context).textTheme.headlineMedium),
      ),
    );
  }
}
