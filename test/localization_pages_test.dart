import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:canadian_institute_app/services/local_store.dart';

import 'package:canadian_institute_app/core/appearance_controller.dart';
import 'package:canadian_institute_app/core/config.dart';
import 'package:canadian_institute_app/core/locale_controller.dart';
import 'package:canadian_institute_app/core/theme.dart';
import 'package:canadian_institute_app/state/app_controller.dart';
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
  final String name, email;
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
    _Case('notifications', 'student@ci.edu.eg', () => const NotificationsPage()),
    _Case('developer', 'student@ci.edu.eg', () => const DeveloperPage()),
  ];

  testWidgets('all pages render in English with no untranslated UI labels', (tester) async {
    SharedPreferences.setMockInitialValues({'ci_locale': 'en'});
    await LocalStore.init();
    appLocale.value = const Locale('en');
    tester.view.physicalSize = const Size(1200, 6000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    appLocale.value = const Locale('en');
    addTearDown(() => appLocale.value = const Locale('ar'));
    final found = <String, Set<String>>{};
    for (final c in cases) {
      final container = ProviderContainer();
      if (c.email.isNotEmpty) {
        final user = container.read(appProvider).users.firstWhere((u) => u.email == c.email);
        container.read(appProvider.notifier).login(c.email, AppConfig.demoPasswords[user.role]!);
      }
      await tester.pumpWidget(UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          locale: const Locale('en'),
          theme: AppTheme.themed(background: AppBackground.light, dark: false, scale: 1.0),
          home: Scaffold(body: c.page()),
        ),
      ));
      await tester.pump(const Duration(milliseconds: 300));
      final arabic = <String>{};
      for (final e in find.byType(Text).evaluate()) {
        final w = e.widget as Text;
        final data = w.data ?? '';
        if (RegExp(r'[\u0600-\u06FF]').hasMatch(data)) arabic.add(data.replaceAll('\n', ' '));
      }
      if (arabic.isNotEmpty) found[c.name] = arabic;
      await tester.pumpWidget(const SizedBox.shrink());
      container.dispose();
    }
    final leftovers = <String>[];
    for (final entry in found.entries) {
      final unexpected = entry.value.where((text) => text.trim() != 'العربية').toList();
      if (unexpected.isNotEmpty) leftovers.add('${entry.key}: ${unexpected.take(6).join(' | ')}');
    }
    expect(leftovers, isEmpty, reason: leftovers.join('\n'));
  });
}
