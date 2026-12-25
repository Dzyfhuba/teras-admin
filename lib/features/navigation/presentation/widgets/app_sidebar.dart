import 'package:material_ui/material_ui.dart';
import 'package:teras_admin/features/navigation/presentation/widgets/navigation_item.dart';

import 'package:teras_admin/features/auth/presentation/controllers/auth_controller.dart';

class AppSidebar extends StatefulWidget {
  const AppSidebar({
    required this.location,
    required this.onNavigate,
    super.key,
  });

  final String location;
  final ValueChanged<String> onNavigate;

  @override
  State<AppSidebar> createState() => _AppSidebarState();
}

class _AppSidebarState extends State<AppSidebar> {
  bool _isStudentMenuExpanded = true;
  final double _paddingVertical = 8;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Theme.of(context).colorScheme.surface,
      child: ListView(
        padding: EdgeInsets.symmetric(vertical: _paddingVertical),
        children: [
          ListTile(
            title: Text(session.user?.name ?? ''),
            subtitle: Text(session.user?.role ?? ''),
            trailing: IconButton(
              tooltip: 'Keluar',
              icon: const Icon(Icons.logout),
              onPressed: session.logout,
            ),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 8, 16, 20),
            child: Text(
              'Teras Admin',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 16, 8),
            child: Text(
              'Manajemen Siswa, Kelas dan Guru',
              style: Theme.of(context).textTheme.labelMedium,
            ),
          ),
          ExpansionTile(
            dense: true,
            visualDensity: const VisualDensity(vertical: -1),
            leading: const Icon(Icons.school_outlined, size: 20),
            title: const Text('Siswa'),
            initiallyExpanded: _isStudentMenuExpanded,
            onExpansionChanged: (expanded) {
              _isStudentMenuExpanded = expanded;
            },
            childrenPadding: const EdgeInsets.only(left: 20),
            children: [
              NavigationItem(
                icon: Icons.badge_outlined,
                label: 'Data Siswa',
                location: '/siswa/data-siswa',
                selectedLocation: widget.location,
                onTap: widget.onNavigate,
              ),
              NavigationItem(
                icon: Icons.groups_outlined,
                label: 'Rombel',
                location: '/siswa/rombel',
                selectedLocation: widget.location,
                onTap: widget.onNavigate,
              ),
              NavigationItem(
                icon: Icons.trending_up,
                label: 'Kenaikan Kelas',
                location: '/siswa/kenaikan-kelas',
                selectedLocation: widget.location,
                onTap: widget.onNavigate,
              ),
            ],
          ),
          NavigationItem(
            icon: Icons.groups_outlined,
            label: 'Rombel',
            location: '/rombel',
            selectedLocation: widget.location,
            onTap: widget.onNavigate,
          ),
          NavigationItem(
            icon: Icons.person_outline,
            label: 'Data Guru',
            location: '/guru',
            selectedLocation: widget.location,
            onTap: widget.onNavigate,
          ),
          NavigationItem(
            icon: Icons.calendar_today_outlined,
            label: 'Tahun Ajaran',
            location: '/tahun-ajaran',
            selectedLocation: widget.location,
            onTap: widget.onNavigate,
          ),
          Divider(thickness: 2),
          NavigationItem(
            icon: Icons.history,
            label: 'Riwayat Kenaikan',
            location: '/siswa/riwayat-kenaikan',
            selectedLocation: widget.location,
            onTap: widget.onNavigate,
          ),
          NavigationItem(
            icon: Icons.notifications_active_outlined,
            label: 'Bel Sekolah',
            location: '/bel-sekolah',
            selectedLocation: widget.location,
            onTap: widget.onNavigate,
          ),
          NavigationItem(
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