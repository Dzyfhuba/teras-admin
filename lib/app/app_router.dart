import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teras_admin/features/academic_years/presentation/pages/academic_years_page.dart';
import 'package:teras_admin/features/navigation/presentation/app_shell.dart';
import 'package:teras_admin/features/students/presentation/pages/student_data_page.dart';
import 'package:teras_admin/features/sections/presentation/pages/section_data_page.dart';
import 'package:teras_admin/features/shared/presentation/pages/page_title_page.dart';
import 'package:teras_admin/features/school_bells/presentation/pages/school_bells_page.dart';
import 'package:teras_admin/features/promotions/presentation/pages/promotion_status_page.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: '/siswa/data-siswa',
  routes: [
    GoRoute(path: '/', redirect: (context, state) => '/siswa/data-siswa'),
    ShellRoute(
      builder: (context, state, child) => AppShell(child: child),
      routes: [
        GoRoute(
          path: '/siswa/data-siswa',
          pageBuilder: (context, state) => CustomTransitionPage(
            child: const StudentDataPage(),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              return FadeTransition(opacity: animation, child: child);
            },
          ),
        ),
        GoRoute(
          path: '/siswa/rombel',
          pageBuilder: (context, state) => CustomTransitionPage(
            child: const SectionDataPage(),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              return FadeTransition(opacity: animation, child: child);
            },
          ),
        ),
        GoRoute(
          path: '/siswa/kenaikan-kelas',
          pageBuilder: (context, state) => CustomTransitionPage(
            child: const PromotionStatusPage(),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              return FadeTransition(opacity: animation, child: child);
            },
          ),
        ),
        GoRoute(
          path: '/rombel',
          pageBuilder: (context, state) => CustomTransitionPage(
            child: const SectionDataPage(),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              return FadeTransition(opacity: animation, child: child);
            },
          ),
        ),
        GoRoute(
          path: '/guru',
          pageBuilder: (context, state) => CustomTransitionPage(
            child: const PageTitlePage('Data Guru'),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              return FadeTransition(opacity: animation, child: child);
            },
          ),
        ),
        GoRoute(
          path: '/tahun-ajaran',
          pageBuilder: (context, state) => CustomTransitionPage(
            child: const AcademicYearsPage(),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              return FadeTransition(opacity: animation, child: child);
            },
          ),
        ),
        GoRoute(
          path: '/bel-sekolah',
          pageBuilder: (context, state) => CustomTransitionPage(
            child: const SchoolBellsPage(),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              return FadeTransition(opacity: animation, child: child);
            },
          ),
        ),
        GoRoute(
          path: '/catatan-harian',
          pageBuilder: (context, state) => CustomTransitionPage(
            child: const PageTitlePage('Catatan Harian'),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              return FadeTransition(opacity: animation, child: child);
            },
          ),
        ),
      ],
    ),
  ],
);