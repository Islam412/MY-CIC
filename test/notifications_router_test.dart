import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:canadian_institute_app/app.dart';
import 'package:canadian_institute_app/core/config.dart';
import 'package:canadian_institute_app/core/enums.dart';
import 'package:canadian_institute_app/data/models.dart';
import 'package:canadian_institute_app/routing/router.dart';
import 'package:canadian_institute_app/state/app_controller.dart';
import 'package:canadian_institute_app/ui/ai/ai_assistant_page.dart';
import 'package:canadian_institute_app/ui/auth/login_page.dart';
import 'package:canadian_institute_app/ui/home/dashboard_page.dart';

void main() {
  test('router instance stays stable when app state updates', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final ctrl = container.read(appProvider.notifier);
    expect(ctrl.login('student@ci.edu.eg', AppConfig.demoPasswords[AppRole.student]!), isNull);
    final router1 = container.read(routerProvider);
    ctrl.addChatMessage(AiChatMessage(id: 'm1', text: 'hello', isUser: true, at: DateTime.now(), mode: AiMode.local));
    ctrl.notify('اختبار', 'رسالة تجريبية', AppNotificationType.system, route: '/notifications');
    final router2 = container.read(routerProvider);
    expect(identical(router1, router2), isTrue);
  });

  test('notifications persist route and per-user read state', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final ctrl = container.read(appProvider.notifier);
    expect(ctrl.login('admin@ci.edu.eg', AppConfig.demoPasswords[AppRole.admin]!), isNull);
    ctrl.notify('اختبار الطلاب', 'رسالة موجهة للطلاب', AppNotificationType.academic, targetRole: AppRole.student, route: '/exams');
    final created = container.read(appProvider).notifications.firstWhere((n) => n.title == 'اختبار الطلاب');
    expect(created.route, '/exams');
    expect(created.isReadBy('u_student_1'), isFalse);

    final roundTrip = AppNotification.fromJson(created.toJson());
    expect(roundTrip.route, '/exams');
    expect(roundTrip.readBy, isEmpty);

    ctrl.logout();
    expect(ctrl.login('student@ci.edu.eg', AppConfig.demoPasswords[AppRole.student]!), isNull);
    final student = container.read(appProvider).currentUser!;
    expect(ctrl.notificationsFor(student).any((n) => n.id == created.id), isTrue);
    final unreadBefore = ctrl.unreadCount(student);
    ctrl.markNotificationRead(created.id, userId: student.id);
    expect(ctrl.unreadCount(student), unreadBefore - 1);
    final stored = container.read(appProvider).notifications.firstWhere((n) => n.id == created.id);
    expect(stored.isReadBy(student.id), isTrue);
    expect(stored.readBy, contains(student.id));
    expect(AppNotification.fromJson(stored.toJson()).isReadBy(student.id), isTrue);

    final anotherStudent = container.read(appProvider).users.firstWhere((u) => u.role == AppRole.student && u.id != student.id);
    expect(stored.isReadBy(anotherStudent.id), isFalse);
    expect(ctrl.notificationsFor(anotherStudent).any((n) => n.id == created.id), isTrue);

    // Two new notifications: one for students and one for admins.
    ctrl.notify('للطلاب فقط', 'اختبار', AppNotificationType.system, targetRole: AppRole.student, route: '/schedule');
    ctrl.notify('للإدارة فقط', 'اختبار', AppNotificationType.user, targetRole: AppRole.admin, route: '/people');
    ctrl.markAllNotificationsRead(userId: student.id);
    expect(ctrl.unreadCount(student), 0);
    final adminNotice = container.read(appProvider).notifications.firstWhere((n) => n.title == 'للإدارة فقط');
    expect(adminNotice.isReadBy('u_admin_1'), isFalse);

    final admin = container.read(appProvider).users.firstWhere((u) => u.role == AppRole.admin);
    ctrl.clearNotifications(user: student);
    final remaining = container.read(appProvider).notifications;
    expect(remaining.any((n) => n.title == 'للطلاب فقط'), isFalse);
    expect(remaining.any((n) => n.title == 'للإدارة فقط'), isTrue);
    expect(remaining.any((n) => n.targetRole == AppRole.doctor && !n.isReadBy(admin.id)), isTrue);
  });

  test('seeded notifications target each role and include navigation routes', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final ctrl = container.read(appProvider.notifier);
    for (final email in ['student@ci.edu.eg', 'doctor@ci.edu.eg', 'admin@ci.edu.eg', 'finance@ci.edu.eg', 'technical@ci.edu.eg']) {
      final user = container.read(appProvider).users.firstWhere((u) => u.email == email);
      final visible = ctrl.notificationsFor(user);
      expect(visible, isNotEmpty, reason: '$email should have notifications');
      expect(visible.any((n) => (n.route ?? '').isNotEmpty), isTrue);
      expect(ctrl.unreadCount(user), greaterThan(0));
    }
  });

  testWidgets('assistant stays mounted when messages or notifications update', (tester) async {
    tester.view.physicalSize = const Size(1100, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final ctrl = container.read(appProvider.notifier);
    expect(ctrl.login('student@ci.edu.eg', AppConfig.demoPasswords[AppRole.student]!), isNull);

    await tester.pumpWidget(UncontrolledProviderScope(container: container, child: const CanadianInstituteApp()));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(seconds: 3));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(DashboardPage), findsOneWidget);

    final router = container.read(routerProvider);
    router.go('/ai');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(AiAssistantPage), findsOneWidget);
    final stateBefore = tester.state(find.byType(AiAssistantPage));

    ctrl.addChatMessage(AiChatMessage(id: 'live_1', text: 'مرحبا', isUser: true, at: DateTime.now(), mode: AiMode.local));
    ctrl.notify('إشعار جديد', 'اختبار الاستقرار', AppNotificationType.system, route: '/notifications');
    await tester.pump();
    expect(identical(router, container.read(routerProvider)), isTrue);
    expect(find.byType(AiAssistantPage), findsOneWidget);
    expect(identical(stateBefore, tester.state(find.byType(AiAssistantPage))), isTrue);

    ctrl.logout();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(LoginPage), findsOneWidget);
  });
}
