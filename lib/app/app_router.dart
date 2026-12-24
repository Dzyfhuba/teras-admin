import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teras_admin/features/navigation/presentation/app_shell.dart';
import 'package:teras_admin/features/students/presentation/pages/student_data_page.dart';
import 'package:teras_admin/features/shared/presentation/pages/page_title_page.dart';
import 'package:teras_admin/features/school_bells/presentation/pages/school_bells_page.dart';

import 'package:teras_admin/features/auth/presentation/controllers/auth_controller.dart';

import '../features/auth/presentation/pages/login_page.dart';
import '../features/auth/presentation/pages/session_loading_page.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: '/siswa/data-siswa',
  refreshListenable: session,
  redirect: (context, state) {
    final path = state.uri.path;
    return switch (session.state) {
      SessionState.checking ||
      SessionState.retry => path == '/session' ? null : '/session',
      SessionState.signedOut => path == '/login' ? null : '/login',
      SessionState.signedIn =>
        path == '/login' || path == '/session' ? '/siswa/data-siswa' : null,
    };
  },
  routes: [
    GoRoute(path: '/login', builder: (_, state) => const LoginPage()),
    GoRoute(
      path: '/session',
      builder: (_, state) => const SessionLoadingPage(),
    ),
    GoRoute(path: '/', redirect: (context, state) => '/siswa/data-siswa'),
    ShellRoute(
      builder: (context, state, child) => AppShell(child: child),
      routes: [
        GoRoute(
          path: '/siswa/data-siswa',
          pageBuilder: (context, state) => CustomTransitionPage(
            child: const StudentDataPage(),
            transitionsBuilder:
                (context, animation, secondaryAnimation, child) {
                  return FadeTransition(opacity: animation, child: child);
                },
          ),
        ),
        GoRoute(
          path: '/siswa/rombel',
          pageBuilder: (context, state) => CustomTransitionPage(
            child: const PageTitlePage('Rombel'),
            transitionsBuilder:
                (context, animation, secondaryAnimation, child) {
                  return FadeTransition(opacity: animation, child: child);
                },
          ),
        ),
        GoRoute(
          path: '/siswa/kenaikan-kelas',
          pageBuilder: (context, state) => CustomTransitionPage(
            child: const PageTitlePage('Kenaikan Kelas'),
            transitionsBuilder:
                (context, animation, secondaryAnimation, child) {
                  return FadeTransition(opacity: animation, child: child);
                },
          ),
        ),
        GoRoute(
          path: '/rombel',
          pageBuilder: (context, state) => CustomTransitionPage(
            child: const PageTitlePage('Rombel'),
            transitionsBuilder:
                (context, animation, secondaryAnimation, child) {
                  return FadeTransition(opacity: animation, child: child);
                },
          ),
        ),
        GoRoute(
          path: '/guru',
          pageBuilder: (context, state) => CustomTransitionPage(
            child: const PageTitlePage('Data Guru'),
            transitionsBuilder:
                (context, animation, secondaryAnimation, child) {
                  return FadeTransition(opacity: animation, child: child);
                },
          ),
        ),
        GoRoute(
          path: '/bel-sekolah',
          pageBuilder: (context, state) => CustomTransitionPage(
            child: const SchoolBellsPage(),
            transitionsBuilder:
                (context, animation, secondaryAnimation, child) {
                  return FadeTransition(opacity: animation, child: child);
                },
          ),
        ),
        GoRoute(
          path: '/catatan-harian',
          pageBuilder: (context, state) => CustomTransitionPage(
            child: const PageTitlePage('Catatan Harian'),
            transitionsBuilder:
                (context, animation, secondaryAnimation, child) {
                  return FadeTransition(opacity: animation, child: child);
                },
          ),
        ),
      ],
    ),
  ],
);
