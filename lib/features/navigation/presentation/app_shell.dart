import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teras_admin/features/navigation/presentation/widgets/app_sidebar.dart';

class AppShell extends StatefulWidget {
  const AppShell({required this.child, super.key});

  final Widget child;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  static const double _mobileBreakpoint = 800;
  bool _isSidebarVisible = true;

  @override
  Widget build(BuildContext context) {
    final location = GoRouter.of(context)
        .routeInformationProvider
        .value
        .uri
        .path;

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
                  child: AppSidebar(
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
                  child: AppSidebar(location: location, onNavigate: context.go),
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
