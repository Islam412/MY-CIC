import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:canadian_institute_app/core/appearance_controller.dart';
import 'package:canadian_institute_app/core/config.dart';
import 'package:canadian_institute_app/core/enums.dart';
import 'package:canadian_institute_app/core/permissions.dart';
import 'package:canadian_institute_app/core/theme.dart';
import 'package:canadian_institute_app/core/translations.dart';
import 'package:canadian_institute_app/data/mock_data.dart';
import 'package:canadian_institute_app/data/models.dart';
import 'package:canadian_institute_app/services/academic_number_service.dart';
import 'package:canadian_institute_app/services/ai_service.dart';
import 'package:canadian_institute_app/services/auth_service.dart';
import 'package:canadian_institute_app/services/progress_analytics_service.dart';
import 'package:canadian_institute_app/services/student_attendance_service.dart';
import 'package:canadian_institute_app/state/app_controller.dart';
import 'package:canadian_institute_app/ui/ai/ai_assistant_page.dart';
import 'package:canadian_institute_app/ui/common/qr_code_widget.dart';
import 'package:canadian_institute_app/ui/features/attendance_page.dart';
import 'package:canadian_institute_app/ui/features/doctor_students_page.dart';
import 'package:canadian_institute_app/ui/features/permissions_page.dart';
import 'package:canadian_institute_app/ui/features/progress_analytics_page.dart';
import 'package:canadian_institute_app/ui/features/student_pages.dart';
import 'package:canadian_institute_app/ui/settings/appearance_page.dart';

void main() {
  test('core configuration exposes all institute roles', () {
    expect(AppRole.values.length, 5);
    expect(AppConfig.appName, 'My CIC');
    expect(AppConfig.demoPasswords.length, AppRole.values.length);
  });

  test('Gemini models include the current model and fallbacks', () {
    expect(AppConfig.geminiModel, 'gemini-3.5-flash-lite');
    expect(AppConfig.geminiModels, contains('gemini-3.5-flash-lite'));
    expect(AppConfig.geminiModels, contains('gemini-3.8-flash'));
  });

  test('AI settings support multiple free providers and custom endpoints', () {
    expect(AiMode.values, contains(AiMode.online));
    expect(AppConfig.aiProviders.keys, containsAll(['gemini', 'groq', 'openrouter', 'huggingface', 'custom']));
    expect(AppConfig.aiProviders['openrouter']!['baseUrl'], 'https://openrouter.ai/api/v1');
    expect(AppConfig.aiProviders['custom']!['baseUrl'], isEmpty);
  });

  test('local AI explains concepts without a network key', () async {
    final reply = await AiService.instance.ask('اشرح التطبيع في قاعدة البيانات', AppRole.student);
    expect(reply.mode, AiMode.local);
    expect(reply.text, contains('التطبيع'));
    expect(reply.text, contains('BCNF'));
  });

  test('Ki uses the academic number from live context', () async {
    final reply = await AiService.instance.ask(
      'ما هو رقمي الأكاديمي؟',
      AppRole.student,
      context: const {'الرقم الأكاديمي': 'CI-TEST-001'},
    );
    expect(reply.text, contains('CI-TEST-001'));
  });

  test('local AI acknowledges chat attachments', () async {
    final reply = await AiService.instance.ask(
      'حلل المرفق',
      AppRole.student,
      attachments: const [
        AiAttachment(id: 'at1', name: 'notes.pdf', path: 'file:notes', mimeType: 'application/pdf', kind: AiAttachmentKind.file),
      ],
    );
    expect(reply.text, contains('notes.pdf'));
    expect(reply.mode, AiMode.local);
  });

  test('chat attachment serializes and restores', () {
    final message = AiChatMessage(
      id: 'msg1',
      text: 'حلل المرفق',
      isUser: true,
      at: DateTime(2026),
      mode: AiMode.local,
      attachments: const [
        AiAttachment(id: 'at1', name: 'photo.png', path: 'file:photo', mimeType: 'image/png', kind: AiAttachmentKind.image),
      ],
    );
    final restored = AiChatMessage.fromJson(message.toJson());
    expect(restored.attachments.single.name, 'photo.png');
    expect(restored.attachments.single.kind, AiAttachmentKind.image);
  });

  test('account name follows the selected language', () {
    final user = AppUser(
      id: 'u_test',
      name: 'محمد أحمد',
      nameEn: 'Mohamed Ahmed',
      email: 'test@ci.edu.eg',
      phone: '',
      role: AppRole.student,
      branch: Branch.zayed,
      department: '',
      joinedAt: DateTime(2024),
    );
    expect(user.localizedName('ar'), 'محمد أحمد');
    expect(user.localizedName('en'), 'Mohamed Ahmed');
  });

  test('legacy stored users gain an academic number', () {
    final user = AppUser.fromJson({
      'id': 'u_doctor_1',
      'role': 'DR',
      'name': 'د. أحمد الشريف',
      'email': 'doctor@ci.edu.eg',
      'phone': '0105 555 0101',
      'branch': 'zayed',
      'department': 'هندسة الحاسبات',
    });
    expect(user.academicNumber, 'CI-DR-u_doctor_1');
  });

  test('academic number is restored when stored value is tampered', () {
    final joinedAt = DateTime(2026, 1, 1);
    final original = AppUser(
      id: 'u_student_1',
      role: AppRole.student,
      name: 'Student',
      email: 'student@ci.edu.eg',
      phone: '',
      branch: Branch.zayed,
      department: 'CS',
      studentCode: 'CI-2024-0142',
      academicNumber: 'CI-2024-0142',
      joinedAt: joinedAt,
    );
    final locked = AcademicNumberService.lock(original, const {});
    final json = locked.toJson();
    json['academicNumber'] = 'TAMPERED-999';
    final restored = AppUser.fromJson(json);
    expect(restored.academicNumber, 'CI-2024-0142');
    expect(restored.academicNumberSeal, AppUser.academicSeal(restored.id, 'CI-2024-0142'));
  });

  test('academic numbers remain unique for every student', () {
    final joinedAt = DateTime(2026, 1, 1);
    final first = AcademicNumberService.lock(
      AppUser(id: 'u1', role: AppRole.student, name: 'A', email: 'a@ci.edu.eg', phone: '', branch: Branch.zayed, department: 'CS', studentCode: 'CI-2024-0142', joinedAt: joinedAt),
      const {},
    );
    final second = AcademicNumberService.lock(
      AppUser(id: 'u2', role: AppRole.student, name: 'B', email: 'b@ci.edu.eg', phone: '', branch: Branch.zayed, department: 'CS', studentCode: 'CI-2024-0142', joinedAt: joinedAt),
      {first.academicNumber!},
    );
    expect(second.academicNumber, isNot(first.academicNumber));
    expect(second.studentCode, second.academicNumber);
    expect(second.academicNumberSeal, AppUser.academicSeal(second.id, second.academicNumber!));
  });

  test('schedule item stores location time and lecture type', () {
    final item = ScheduleItem(
      id: 'sc_test',
      courseId: 'c1',
      weekday: 0,
      start: const TimeOfDay(hour: 9, minute: 30),
      end: const TimeOfDay(hour: 11, minute: 30),
      room: 'Lab-2',
      branch: Branch.zayed,
      type: LectureType.lab,
    );
    final restored = ScheduleItem.fromJson(item.toJson());
    expect(restored.room, 'Lab-2');
    expect(restored.start.minute, 30);
    expect(restored.end.hour, 11);
    expect(restored.type, LectureType.lab);
    expect(restored.type.label, 'لاب');
  });

  test('students cannot edit the weekly schedule', () {
    final joinedAt = DateTime(2026, 1, 1);
    final student = AppUser(id: 'u1', role: AppRole.student, name: 'Student', email: 's@ci.edu.eg', phone: '', branch: Branch.zayed, department: 'CS', joinedAt: joinedAt);
    final doctor = AppUser(id: 'u2', role: AppRole.doctor, name: 'Doctor', email: 'd@ci.edu.eg', phone: '', branch: Branch.zayed, department: 'CS', joinedAt: joinedAt);
    expect(Permissions.can(student, Permission.manageSchedule), isFalse);
    expect(Permissions.can(doctor, Permission.manageSchedule), isTrue);
  });

  test('schedule exposes all lecture types and multiple items per day', () {
    final saturday = MockData.schedule.where((item) => item.weekday == 0).toList();
    expect(saturday.length, greaterThan(1));
    expect(MockData.schedule.map((item) => item.type).toSet(), LectureType.values.toSet());
    expect(MockData.schedule.every((item) => item.room.trim().isNotEmpty), isTrue);
  });

  testWidgets('AppText adapts muted color for dark mode', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.themed(background: AppBackground.dark, dark: true, scale: 1.0),
        home: const Scaffold(body: AppText('sample', style: TextStyle(color: AppColors.muted))),
      ),
    );
    final text = tester.widget<Text>(find.text('sample'));
    expect(text.style?.color, Colors.white70);
  });

  testWidgets('appearance page renders all background and accent options', (tester) async {
    tester.view.physicalSize = const Size(1200, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: AppTheme.themed(background: AppBackground.aurora, dark: false, scale: 1.0),
          home: const Scaffold(body: AppearancePage()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    for (final background in AppBackground.values) {
      expect(find.text(background.label), findsOneWidget);
    }
    for (final accent in accentOptions) {
      expect(find.text(accent.label), findsOneWidget);
    }
  });

  test('progress analytics combines exams quizzes and lectures', () {
    final date = DateTime(2026, 1, 10);
    final course = Course(
      id: 'c1',
      code: 'CS301',
      name: 'Database',
      doctorId: 'd1',
      branch: Branch.zayed,
      term: 'T2',
      credits: 3,
      color: ColorSeed.blue,
    );
    final progress = ProgressAnalytics.build(
      studentId: 's1',
      course: course,
      grades: [
        Grade(id: 'g1', studentId: 's1', courseId: 'c1', examId: 'e1', value: 8, max: 10, term: 'T2'),
      ],
      exams: [
        Exam(id: 'e1', courseId: 'c1', title: 'Exam', date: date, durationMinutes: 60, totalMarks: 10, status: ExamStatus.closed, questions: const [], createdBy: 'd1'),
      ],
      submissions: const [],
      quizResults: [
        QuizResult(id: 'q1', studentId: 's1', courseId: 'c1', title: 'Quiz', score: 9, max: 10, date: date),
      ],
      videos: [
        LectureVideo(id: 'v1', courseId: 'c1', title: 'Lecture', description: '', videoUrl: '', uploadedBy: 'd1', uploadedAt: date, durationSeconds: 100),
      ],
      videoProgress: [
        VideoProgress(id: 'vp1', videoId: 'v1', studentId: 's1', watchedSeconds: 100, lastPositionSeconds: 100, completed: true, updatedAt: date, ranges: const [[0, 100]], actualSeconds: 100),
      ],
    );

    expect(progress.examScore, closeTo(80, 0.01));
    expect(progress.quizScore, closeTo(90, 0.01));
    expect(progress.lectureScore, closeTo(100, 0.01));
    expect(progress.overall, greaterThan(85));
    expect(progress.achievement, 'متميز');
    expect(progress.points, isNotEmpty);
    final payload = jsonDecode(ProgressAnalytics.qrPayload(progress: progress, studentName: 'Test', academicNumber: 'CI-1')) as Map<String, dynamic>;
    expect(payload['overall'], progress.overall.round());
  });

  test('doctor attendance serializes and computes hours', () {
    final record = DoctorAttendance(
      id: 'a1',
      doctorId: 'd1',
      courseId: 'c1',
      date: DateTime(2026, 1, 10),
      checkIn: DateTime(2026, 1, 10, 9),
      checkOut: DateTime(2026, 1, 10, 11),
      status: AttendanceStatus.present,
    );
    expect(record.hours, 2.0);
    final restored = DoctorAttendance.fromJson(record.toJson());
    expect(restored.status, AttendanceStatus.present);
    expect(restored.hours, 2.0);
  });

  testWidgets('QR code widget renders a painter', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: QrCodeWidget(data: 'CI-TEST-001', size: 120)),
      ),
    );
    expect(find.byType(CustomPaint), findsWidgets);
  });

  testWidgets('AI chat adds the user message and a local reply', (tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    expect(container.read(appProvider.notifier).login('student@ci.edu.eg', AppConfig.demoPasswords[AppRole.student]!), isNull);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: Scaffold(body: AiAssistantPage())),
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));
    await tester.enterText(find.byType(TextField), 'اشرح التطبيع');
    await tester.pump();
    expect(find.textContaining('إرسال'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.send_rounded));
    await tester.pump(const Duration(milliseconds: 700));
    final chat = container.read(appProvider).chat;
    expect(chat.length, 2);
    expect(chat.first.isUser, isTrue);
    expect(chat.last.isUser, isFalse);
  });

  testWidgets('analytics page renders stats without layout errors', (tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    expect(container.read(appProvider.notifier).login('doctor@ci.edu.eg', AppConfig.demoPasswords[AppRole.doctor]!), isNull);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: Scaffold(body: ProgressAnalyticsPage())),
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.textContaining('التحليلات والتطور'), findsOneWidget);
    expect(find.textContaining('التقييم الكلي'), findsOneWidget);
    expect(find.textContaining('إجمالي الكويزات'), findsOneWidget);
  });

  testWidgets('attendance page renders charts without layout errors', (tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    expect(container.read(appProvider.notifier).login('doctor@ci.edu.eg', AppConfig.demoPasswords[AppRole.doctor]!), isNull);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: Scaffold(body: AttendancePage())),
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.textContaining('سجل حضوري'), findsOneWidget);
    expect(find.textContaining('توزيع حالات الحضور'), findsOneWidget);
  });

  testWidgets('adding a material keeps the page stable', (tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    expect(container.read(appProvider.notifier).login('student@ci.edu.eg', AppConfig.demoPasswords[AppRole.student]!), isNull);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: Scaffold(body: MaterialsPage())),
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));
    container.read(appProvider.notifier).addMaterial(StudyMaterial(
      id: 'm_test',
      courseId: 'c1',
      title: 'ملزمة اختبار',
      description: 'وصف',
      type: StudyMaterialType.handout,
      uploadedBy: 'u_test',
      uploadedAt: DateTime.now(),
      size: '1 KB',
    ));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.textContaining('ملزمة اختبار'), findsOneWidget);
  });

  test('passwords are salted, hashed and verified', () {
    final user = AuthService.withPassword(MockData.users.first, 'secret123');
    expect(user.passwordSalt, isNotNull);
    expect(user.passwordHash, isNotNull);
    expect(user.passwordHash, isNot(contains('secret123')));
    expect(AuthService.verify(user, 'secret123'), isTrue);
    expect(AuthService.verify(user, 'wrong'), isFalse);
    expect(AuthService.verify(user, 'Secret123'), isFalse);
  });

  test('legacy accounts migrate to hashed demo credentials', () {
    final legacy = AppUser(
      id: 'u_legacy',
      name: 'Legacy Student',
      email: 'legacy@ci.edu.eg',
      phone: '',
      role: AppRole.student,
      branch: Branch.zayed,
      department: 'CS',
      joinedAt: DateTime(2026),
    );
    expect(legacy.passwordHash, isNull);
    expect(AuthService.verify(legacy, AppConfig.demoPasswords[AppRole.student]!), isTrue);
    final migrated = AuthService.ensureCredentials(legacy);
    expect(migrated.passwordHash, isNotEmpty);
    expect(migrated.passwordSalt, isNotEmpty);
    expect(AuthService.verify(migrated, AppConfig.demoPasswords[AppRole.student]!), isTrue);
    expect(AuthService.verify(migrated, '000000'), isFalse);
  });

  test('admin-created accounts get hashed default passwords and can log in', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final ctrl = container.read(appProvider.notifier);
    expect(ctrl.login('admin@ci.edu.eg', AppConfig.demoPasswords[AppRole.admin]!), isNull);
    ctrl.addUser(AppUser(
      id: 'u_new',
      name: 'طالب جديد',
      email: 'new@ci.edu.eg',
      phone: '',
      role: AppRole.student,
      branch: Branch.zayed,
      department: 'CS',
      joinedAt: DateTime.now(),
    ));
    final added = container.read(appProvider).users.firstWhere((u) => u.id == 'u_new');
    expect(added.passwordHash, isNotEmpty);
    expect(added.academicNumber, isNotEmpty);
    expect(added.mustChangePassword, isTrue);
    ctrl.logout();
    expect(ctrl.login('new@ci.edu.eg', 'wrong-pass'), isNotNull);
    expect(ctrl.login('new@ci.edu.eg', AppConfig.demoPasswords[AppRole.student]!), isNull);
  });

  test('password change verifies the current password and updates login', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final ctrl = container.read(appProvider.notifier);
    expect(ctrl.login('student@ci.edu.eg', AppConfig.demoPasswords[AppRole.student]!), isNull);
    final student = container.read(appProvider).currentUser!;
    expect(ctrl.changePassword(student.id, 'wrong', 'newpass123'), isNotNull);
    expect(ctrl.changePassword(student.id, AppConfig.demoPasswords[AppRole.student]!, '123'), isNotNull);
    expect(ctrl.changePassword(student.id, AppConfig.demoPasswords[AppRole.student]!, 'newpass123'), isNull);
    expect(container.read(appProvider).currentUser!.mustChangePassword, isFalse);
    ctrl.logout();
    expect(ctrl.login('student@ci.edu.eg', AppConfig.demoPasswords[AppRole.student]!), isNotNull);
    expect(ctrl.login('student@ci.edu.eg', 'newpass123'), isNull);
  });

  test('permission groups grant and explicit denies revoke permissions', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final ctrl = container.read(appProvider.notifier);
    expect(ctrl.login('admin@ci.edu.eg', AppConfig.demoPasswords[AppRole.admin]!), isNull);
    final group = PermissionGroup(
      id: 'pg_test',
      name: 'مجموعة اختبار',
      description: 'اختبار',
      permissions: const ['managePayments', 'publishNews'],
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    expect(ctrl.savePermissionGroup(group), isTrue);
    expect(container.read(appProvider).permissionGroups.any((g) => g.id == 'pg_test'), isTrue);

    final target = container.read(appProvider).users.firstWhere((u) => u.role == AppRole.student);
    expect(
      ctrl.setUserPermissions(
        target.id,
        groupIds: const ['pg_test'],
        directPermissions: const ['manageTickets'],
        deniedPermissions: const ['publishNews'],
      ),
      isTrue,
    );
    final updated = container.read(appProvider).users.firstWhere((u) => u.id == target.id);
    expect(updated.permissionGroupIds, contains('pg_test'));
    expect(updated.permissions, contains('managePayments'));
    expect(updated.permissions, contains('manageTickets'));
    expect(updated.permissions, isNot(contains('publishNews')));
    expect(Permissions.can(updated, Permission.managePayments), isTrue);
    expect(Permissions.can(updated, Permission.manageTickets), isTrue);
    expect(Permissions.can(updated, Permission.publishNews), isFalse);
    expect(Permissions.can(updated, Permission.manageSchedule), isFalse);

    expect(ctrl.deletePermissionGroup('pg_test'), isTrue);
    final after = container.read(appProvider).users.firstWhere((u) => u.id == target.id);
    expect(after.permissions, isNot(contains('managePayments')));
    expect(after.permissions, contains('manageTickets'));
  });

  test('students cannot change permissions or save groups', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final ctrl = container.read(appProvider.notifier);
    expect(ctrl.login('student@ci.edu.eg', AppConfig.demoPasswords[AppRole.student]!), isNull);
    expect(ctrl.savePermissionGroup(PermissionGroup(
      id: 'pg_denied',
      name: 'مرفوضة',
      permissions: const ['managePermissions'],
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    )), isFalse);
    expect(ctrl.setUserPermissions('u_student_1', groupIds: const [], directPermissions: const ['manageUsers'], deniedPermissions: const []), isFalse);
    expect(container.read(appProvider).permissionGroups.any((g) => g.id == 'pg_denied'), isFalse);
  });

  test('student attendance analytics compute attendance and absence rates', () {
    final summary = StudentAttendanceAnalytics.summarize([
      StudentAttendance(id: 'a1', studentId: 's1', courseId: 'c1', date: DateTime(2026, 1, 1), status: AttendanceStatus.present),
      StudentAttendance(id: 'a2', studentId: 's1', courseId: 'c1', date: DateTime(2026, 1, 2), status: AttendanceStatus.late),
      StudentAttendance(id: 'a3', studentId: 's1', courseId: 'c1', date: DateTime(2026, 1, 3), status: AttendanceStatus.present),
      StudentAttendance(id: 'a4', studentId: 's1', courseId: 'c1', date: DateTime(2026, 1, 4), status: AttendanceStatus.absent),
    ]);
    expect(summary.total, 4);
    expect(summary.attended, 3);
    expect(summary.attendanceRate, closeTo(75, 0.01));
    expect(summary.absenceRate, closeTo(25, 0.01));
    final empty = StudentAttendanceAnalytics.summarize(const []);
    expect(empty.total, 0);
    expect(empty.attendanceRate, 0);
  });

  testWidgets('permissions page renders groups for administrators', (tester) async {
    tester.view.physicalSize = const Size(1200, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final container = ProviderContainer();
    addTearDown(container.dispose);
    expect(container.read(appProvider.notifier).login('admin@ci.edu.eg', AppConfig.demoPasswords[AppRole.admin]!), isNull);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: Scaffold(body: PermissionsPage())),
      ),
    );
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.textContaining('الأدوار والصلاحيات'), findsOneWidget);
    expect(find.textContaining('مجموعات الصلاحيات'), findsWidgets);
    expect(find.textContaining('مشرف أكاديمي'), findsWidgets);
  });

  testWidgets('doctor students page lists enrolled students and attendance rates', (tester) async {
    tester.view.physicalSize = const Size(1400, 3200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final container = ProviderContainer();
    addTearDown(container.dispose);
    expect(container.read(appProvider.notifier).login('doctor@ci.edu.eg', AppConfig.demoPasswords[AppRole.doctor]!), isNull);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: Scaffold(body: DoctorStudentsPage())),
      ),
    );
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.textContaining('طلابي'), findsWidgets);
    expect(find.textContaining('الطلاب المسجلون'), findsWidgets);
    expect(find.textContaining('نسبة الحضور'), findsOneWidget);
    // Students enrolled in the doctor's courses (c1, c2, c5) appear.
    expect(find.text('محمد أحمد'), findsOneWidget);
    expect(find.text('سارة مصطفى'), findsOneWidget);
    expect(find.text('مريم كامل'), findsOneWidget);
    // A student only registered in another doctor's courses is excluded.
    expect(find.text('عمر عبد الرحمن'), findsNothing);

    await tester.tap(find.text('محمد أحمد'));
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.textContaining('توزيع الحضور والغياب'), findsOneWidget);
  });
}
