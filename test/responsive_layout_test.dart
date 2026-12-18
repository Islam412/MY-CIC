import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:canadian_institute_app/core/appearance_controller.dart';
import 'package:canadian_institute_app/core/config.dart';
import 'package:canadian_institute_app/core/theme.dart';
import 'package:canadian_institute_app/core/translations.dart';
import 'package:canadian_institute_app/state/app_controller.dart';
import 'package:canadian_institute_app/ui/common/shell.dart';
import 'package:canadian_institute_app/ui/ai/ai_assistant_page.dart';
import 'package:canadian_institute_app/ui/auth/login_page.dart';
import 'package:canadian_institute_app/ui/features/academic_generator_page.dart';
import 'package:canadian_institute_app/ui/features/admin_pages.dart';
import 'package:canadian_institute_app/ui/features/attendance_page.dart';
import 'package:canadian_institute_app/ui/features/doctor_pages.dart';
import 'package:canadian_institute_app/ui/features/doctor_students_page.dart';
import 'package:canadian_institute_app/ui/features/groups_page.dart';
import 'package:canadian_institute_app/ui/features/import_page.dart';
import 'package:canadian_institute_app/ui/features/live_pages.dart';
import 'package:canadian_institute_app/ui/features/operations_page.dart';
import 'package:canadian_institute_app/ui/features/permissions_page.dart';
import 'package:canadian_institute_app/ui/features/progress_analytics_page.dart';
import 'package:canadian_institute_app/ui/features/progress_page.dart';
import 'package:canadian_institute_app/ui/features/student_pages.dart';
import 'package:canadian_institute_app/ui/features/technical_pages.dart';
import 'package:canadian_institute_app/ui/home/dashboard_page.dart';
import 'package:canadian_institute_app/ui/home/profile_page.dart';
import 'package:canadian_institute_app/ui/notifications/notifications_page.dart';
import 'package:canadian_institute_app/ui/settings/appearance_page.dart';
import 'package:canadian_institute_app/ui/settings/database_page.dart';
import 'package:canadian_institute_app/ui/settings/developer_page.dart';

class _Case {
  final String name;
  final String email;
  final Widget Function() page;
  const _Case(this.name, this.email, this.page);
}

void main() {
  final cases = <_Case>[
    const _Case('login', '', LoginPage.new),
    _Case('dashboard-student', 'student@ci.edu.eg', () => const DashboardPage()),
    _Case('dashboard-doctor', 'doctor@ci.edu.eg', () => const DashboardPage()),
    _Case('dashboard-admin', 'admin@ci.edu.eg', () => const DashboardPage()),
    _Case('dashboard-finance', 'finance@ci.edu.eg', () => const DashboardPage()),
    _Case('dashboard-technical', 'technical@ci.edu.eg', () => const DashboardPage()),
    _Case('schedule', 'student@ci.edu.eg', () => const SchedulePage()),
    _Case('grades-student', 'student@ci.edu.eg', () => const GradesPage()),
    _Case('grades-doctor', 'doctor@ci.edu.eg', () => const GradesPage()),
    _Case('materials', 'student@ci.edu.eg', () => const MaterialsPage()),
    _Case('meetings', 'doctor@ci.edu.eg', () => const MeetingsPage()),
    _Case('lectures', 'doctor@ci.edu.eg', () => const LecturesPage()),
    _Case('exams-doctor', 'doctor@ci.edu.eg', () => const ExamsPage()),
    _Case('exams-student', 'student@ci.edu.eg', () => const ExamsPage()),
    _Case('submissions', 'doctor@ci.edu.eg', () => const SubmissionsPage()),
    _Case('payments-student', 'student@ci.edu.eg', () => const PaymentsPage()),
    _Case('payments-finance', 'finance@ci.edu.eg', () => const PaymentsPage()),
    _Case('news', 'admin@ci.edu.eg', () => const NewsPage()),
    _Case('people', 'admin@ci.edu.eg', () => const PeoplePage()),
    _Case('permissions', 'admin@ci.edu.eg', () => const PermissionsPage()),
    _Case('doctor-students', 'doctor@ci.edu.eg', () => const DoctorStudentsPage()),
    _Case('import', 'admin@ci.edu.eg', () => const ImportPage()),
    _Case('groups', 'student@ci.edu.eg', () => const GroupsPage()),
    _Case('groups-doctor', 'doctor@ci.edu.eg', () => const GroupsPage()),
    _Case('appearance', 'student@ci.edu.eg', () => const AppearancePage()),
    _Case('database', 'student@ci.edu.eg', () => const DatabasePage()),
    _Case('generator', 'doctor@ci.edu.eg', () => const AcademicGeneratorPage()),
    _Case('progress', 'doctor@ci.edu.eg', () => const StudentProgressOverviewPage()),
    _Case('progress-analytics-student', 'student@ci.edu.eg', () => const ProgressAnalyticsPage()),
    _Case('progress-analytics-doctor', 'doctor@ci.edu.eg', () => const ProgressAnalyticsPage()),
    _Case('attendance', 'doctor@ci.edu.eg', () => const AttendancePage()),
    _Case('operations', 'finance@ci.edu.eg', () => const OperationsPage()),
    _Case('tickets', 'technical@ci.edu.eg', () => const TicketsPage()),
    _Case('emails', 'finance@ci.edu.eg', () => const EmailsPage()),
    _Case('ai', 'student@ci.edu.eg', () => const AiAssistantPage()),
    _Case('profile', 'student@ci.edu.eg', () => const ProfilePage()),
    _Case('developer', 'student@ci.edu.eg', () => const DeveloperPage()),
    _Case('notifications', 'student@ci.edu.eg', () => const NotificationsPage()),
  ];

  final sizes = <String, Size>{
    'phone': const Size(360, 800),
    'small': const Size(320, 640),
    'tablet': const Size(768, 1024),
    'desktop': const Size(1440, 900),
  };

  for (final entry in sizes.entries) {
    testWidgets('responsive audit ${entry.key}', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = entry.value;
      addTearDown(tester.view.reset);
      final failures = <String>[];
      for (final c in cases) {
        final container = ProviderContainer();
        if (c.email.isNotEmpty) {
          final user = container.read(appProvider).users.firstWhere((u) => u.email == c.email);
          final err = container.read(appProvider.notifier).login(c.email, AppConfig.demoPasswords[user.role]!);
          if (err != null) {
            failures.add('${c.name}: login failed $err');
            container.dispose();
            continue;
          }
        }
        try {
          final prev = FlutterError.onError;
          final captured = <String>[];
          FlutterError.onError = (details) {
            final text = details.toString();
            final files = RegExp(r'lib/ui/[^\s:]+?\.dart:\d+:\d+').allMatches(text).map((m) => m.group(0)).toSet().take(2).join(', ');
            final message = details.exceptionAsString().split('\n').first;
            captured.add('$message @ $files');
          };
          await tester.pumpWidget(
            UncontrolledProviderScope(
              container: container,
              child: MaterialApp(
                theme: AppTheme.themed(background: AppBackground.light, dark: false, scale: 1.0),
                home: Scaffold(body: c.page()),
              ),
            ),
          );
          await tester.pump(const Duration(milliseconds: 350));
          FlutterError.onError = prev;
          tester.takeException();
          if (captured.isNotEmpty) {
            final unique = captured.toSet().take(6).join(' ; ');
            failures.add('${c.name}: $unique');
          }
        } catch (e) {
          failures.add('${c.name}: $e');
        }
        await tester.pumpWidget(const SizedBox.shrink());
        container.dispose();
      }
      // ignore: avoid_print
      print('=== ${entry.key} (${entry.value.width.toInt()}x${entry.value.height.toInt()}) failures: ${failures.length}');
      for (final f in failures) {
        // ignore: avoid_print
        print('  - $f');
      }
      expect(failures, isEmpty);
    });
  }

  testWidgets('responsive audit small screen with largest app font', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 640);
    tester.platformDispatcher.textScaleFactorTestValue = 1.15;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    addTearDown(tester.view.reset);
    final failures = <String>[];
    for (final c in cases) {
      final container = ProviderContainer();
      if (c.email.isNotEmpty) {
        final user = container.read(appProvider).users.firstWhere((u) => u.email == c.email);
        final err = container.read(appProvider.notifier).login(c.email, AppConfig.demoPasswords[user.role]!);
        if (err != null) {
          failures.add('${c.name}: login failed $err');
          container.dispose();
          continue;
        }
      }
      try {
        final prev = FlutterError.onError;
        final captured = <String>[];
        FlutterError.onError = (details) {
          final text = details.toString();
          final files = RegExp(r'lib/ui/[^\s:]+?\.dart:\d+:\d+').allMatches(text).map((m) => m.group(0)).toSet().take(2).join(', ');
          final message = details.exceptionAsString().split('\n').first;
          captured.add('$message @ $files');
        };
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp(
              theme: AppTheme.themed(background: AppBackground.light, dark: false, scale: 1.25),
              home: Scaffold(body: c.page()),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 350));
        FlutterError.onError = prev;
        tester.takeException();
        if (captured.isNotEmpty) {
          failures.add('${c.name}: ${captured.toSet().take(6).join(' ; ')}');
        }
      } catch (e) {
        failures.add('${c.name}: $e');
      }
      await tester.pumpWidget(const SizedBox.shrink());
      container.dispose();
    }
    expect(failures, isEmpty, reason: failures.join('\n'));
  });

  final roleEmails = <String, String>{
    'student': 'student@ci.edu.eg',
    'doctor': 'doctor@ci.edu.eg',
    'admin': 'admin@ci.edu.eg',
    'finance': 'finance@ci.edu.eg',
    'technical': 'technical@ci.edu.eg',
  };

  for (final entry in sizes.entries) {
    testWidgets('role shell responsive ${entry.key}', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = entry.value;
      addTearDown(tester.view.reset);
      final failures = <String>[];
      for (final role in roleEmails.entries) {
        final container = ProviderContainer();
        final user = container.read(appProvider).users.firstWhere((u) => u.email == role.value);
        final err = container.read(appProvider.notifier).login(role.value, AppConfig.demoPasswords[user.role]!);
        if (err != null) failures.add('${role.key}: $err');
        final router = GoRouter(
          initialLocation: '/dashboard',
          routes: [
            ShellRoute(
              builder: (context, state, child) => RoleShell(child: child),
              routes: [
                GoRoute(path: '/dashboard', builder: (_, _) => const DashboardPage()),
                GoRoute(path: '/notifications', builder: (_, _) => const Scaffold(body: Center(child: AppText('notifications')))),
              ],
            ),
          ],
        );
        addTearDown(router.dispose);
        final prev = FlutterError.onError;
        final captured = <String>[];
        FlutterError.onError = (details) {
          captured.add(details.exceptionAsString().split('\n').first);
        };
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp.router(
              theme: AppTheme.themed(background: AppBackground.light, dark: false, scale: 1.0),
              routerConfig: router,
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 400));
        if (entry.key == 'small' && role.key == 'admin') {
          await tester.tap(find.text('المزيد'));
          await tester.pump(const Duration(milliseconds: 400));
          await tester.pump(const Duration(milliseconds: 400));
        }
        FlutterError.onError = prev;
        tester.takeException();
        if (captured.isNotEmpty) {
          failures.add('${role.key}: ${captured.toSet().take(4).join(' ; ')}');
        }
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(const Duration(milliseconds: 100));
        container.dispose();
      }
      expect(failures, isEmpty, reason: failures.join('\n'));
    });
  }
}
