import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/enums.dart';
import '../state/app_controller.dart';
import '../core/translations.dart';
import '../ui/ai/ai_assistant_page.dart';
import '../ui/auth/login_page.dart';
import '../ui/common/shell.dart';
import '../ui/features/admin_pages.dart';
import '../ui/features/doctor_pages.dart';
import '../ui/features/live_pages.dart';
import '../ui/features/import_page.dart';
import '../ui/features/groups_page.dart';
import '../ui/features/academic_generator_page.dart';
import '../ui/features/progress_page.dart';
import '../ui/features/progress_analytics_page.dart';
import '../ui/features/attendance_page.dart';
import '../ui/features/operations_page.dart';
import '../ui/settings/appearance_page.dart';
import '../ui/settings/database_page.dart';
import '../ui/features/student_pages.dart';
import '../ui/features/technical_pages.dart';
import '../ui/home/dashboard_page.dart';
import '../ui/splash/splash_page.dart';
import '../ui/home/profile_page.dart';
import '../ui/notifications/notifications_page.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final user = ref.watch(appProvider).currentUser;
  final isLoggedIn = user != null;

  return GoRouter(
    initialLocation: '/splash',
    debugLogDiagnostics: false,
    redirect: (context, state) {
      if (state.matchedLocation == '/splash') return null;
      final atLogin = state.matchedLocation == '/login';
      if (!isLoggedIn && !atLogin) return '/login';
      if (isLoggedIn && atLogin) return '/dashboard';
      if (isLoggedIn && !_allowed(user.role, state.matchedLocation)) return '/dashboard';
      return null;
    },
    routes: [
      GoRoute(path: '/splash', builder: (context, state) => const SplashPage()),
      GoRoute(path: '/login', builder: (context, state) => const LoginPage()),
      ShellRoute(
        builder: (context, state, child) => RoleShell(child: child),
        routes: [
          GoRoute(path: '/dashboard', builder: (context, state) => const DashboardPage()),
          GoRoute(path: '/schedule', builder: (context, state) => const SchedulePage()),
          GoRoute(path: '/grades', builder: (context, state) => const GradesPage()),
          GoRoute(path: '/materials', builder: (context, state) => const MaterialsPage()),
          GoRoute(path: '/meetings', builder: (context, state) => const MeetingsPage()),
          GoRoute(path: '/lectures', builder: (context, state) => const LecturesPage()),
          GoRoute(path: '/exams', builder: (context, state) => const ExamsPage()),
          GoRoute(path: '/submissions', builder: (context, state) => const SubmissionsPage()),
          GoRoute(path: '/payments', builder: (context, state) => const PaymentsPage()),
          GoRoute(path: '/news', builder: (context, state) => const NewsPage()),
          GoRoute(path: '/people', builder: (context, state) => const PeoplePage()),
          GoRoute(path: '/import', builder: (context, state) => const ImportPage()),
          GoRoute(path: '/groups', builder: (context, state) => const GroupsPage()),
          GoRoute(path: '/appearance', builder: (context, state) => const AppearancePage()),
          GoRoute(path: '/database', builder: (context, state) => const DatabasePage()),
          GoRoute(path: '/generator', builder: (context, state) => const AcademicGeneratorPage()),
          GoRoute(path: '/progress', builder: (context, state) => const StudentProgressOverviewPage()),
          GoRoute(path: '/progress-analytics', builder: (context, state) => const ProgressAnalyticsPage()),
          GoRoute(path: '/attendance', builder: (context, state) => const AttendancePage()),
          GoRoute(path: '/operations', builder: (context, state) => const OperationsPage()),
          GoRoute(path: '/tickets', builder: (context, state) => const TicketsPage()),
          GoRoute(path: '/emails', builder: (context, state) => const EmailsPage()),
          GoRoute(path: '/ai', builder: (context, state) => const AiAssistantPage()),
          GoRoute(path: '/profile', builder: (context, state) => const ProfilePage()),
          GoRoute(path: '/notifications', builder: (context, state) => const NotificationsPage()),
        ],
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(child: AppText('الصفحة غير موجودة: ${state.uri}')),
    ),
  );
});

bool _allowed(AppRole role, String path) {
  final studentPaths = {'/dashboard', '/notifications', '/schedule', '/grades', '/materials', '/exams', '/payments', '/news', '/meetings', '/lectures', '/groups', '/progress-analytics', '/ai', '/profile', '/appearance', '/database'};
  final doctorPaths = {'/dashboard', '/notifications', '/exams', '/submissions', '/materials', '/grades', '/news', '/meetings', '/lectures', '/groups', '/ai', '/profile', '/schedule', '/appearance', '/database', '/generator', '/progress', '/progress-analytics', '/attendance'};
  final adminPaths = {'/dashboard', '/notifications', '/people', '/news', '/payments', '/tickets', '/emails', '/meetings', '/lectures', '/groups', '/ai', '/profile', '/import', '/appearance', '/database', '/generator', '/operations', '/progress', '/progress-analytics', '/attendance'};
  final financePaths = {'/dashboard', '/notifications', '/payments', '/emails', '/news', '/meetings', '/ai', '/profile', '/import', '/appearance', '/database', '/operations', '/attendance'};
  final technicalPaths = {'/dashboard', '/notifications', '/tickets', '/emails', '/people', '/meetings', '/lectures', '/ai', '/profile', '/import', '/appearance', '/database', '/generator'};
  return switch (role) {
    AppRole.student => studentPaths.contains(path),
    AppRole.doctor => doctorPaths.contains(path),
    AppRole.admin => adminPaths.contains(path),
    AppRole.finance => financePaths.contains(path),
    AppRole.technical => technicalPaths.contains(path),
  };
}
