import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../core/enums.dart';
import '../core/permissions.dart';
import '../core/system_tables.dart';
import '../data/mock_data.dart';
import '../data/models.dart';
import '../services/academic_number_service.dart';
import '../services/auth_service.dart';
import '../services/local_store.dart';
import '../services/grading_service.dart';
import '../services/notification_service.dart';

const _uuid = Uuid();

class AppState {
  final AppUser? currentUser;
  final List<AppUser> users;
  final List<Course> courses;
  final List<ScheduleItem> schedule;
  final List<StudyMaterial> materials;
  final List<Exam> exams;
  final List<ExamSubmission> submissions;
  final List<Grade> grades;
  final List<Payment> payments;
  final List<NewsItem> news;
  final List<SupportTicket> tickets;
  final List<EmailTemplate> emailTemplates;
  final List<SentEmail> sentEmails;
  final List<AiChatMessage> chat;
  final List<AppNotification> notifications;
  final List<Meeting> meetings;
  final List<LectureVideo> lectureVideos;
  final List<VideoProgress> videoProgress;
  final List<Expense> expenses;
  final List<InstituteAsset> assets;
  final List<ExpansionPlan> expansionPlans;
  final List<HousingRecord> housing;
  final List<ProjectGroup> projectGroups;
  final List<ProjectMilestone> milestones;
  final List<GroupMessage> groupMessages;
  final List<QuizResult> quizResults;
  final List<DoctorAttendance> doctorAttendance;
  final List<PermissionGroup> permissionGroups;
  final List<Enrollment> enrollments;
  final List<StudentAttendance> studentAttendance;
  final List<AuditLogEntry> auditLog;

  const AppState({
    this.currentUser,
    required this.users,
    required this.courses,
    required this.schedule,
    required this.materials,
    required this.exams,
    required this.submissions,
    required this.grades,
    required this.payments,
    required this.news,
    required this.tickets,
    required this.emailTemplates,
    required this.sentEmails,
    required this.chat,
    required this.notifications,
    required this.meetings,
    required this.lectureVideos,
    required this.videoProgress,
    required this.expenses,
    required this.assets,
    required this.expansionPlans,
    required this.housing,
    this.projectGroups = const [],
    this.milestones = const [],
    this.groupMessages = const [],
    this.quizResults = const [],
    this.doctorAttendance = const [],
    this.permissionGroups = const [],
    this.enrollments = const [],
    this.studentAttendance = const [],
    this.auditLog = const [],
  });

  factory AppState.initial() => AppState(
        users: MockData.users,
        courses: MockData.courses,
        schedule: MockData.schedule,
        materials: MockData.materials,
        exams: MockData.exams,
        submissions: MockData.submissions,
        grades: MockData.grades,
        payments: MockData.payments,
        news: MockData.news,
        tickets: MockData.tickets,
        emailTemplates: MockData.emailTemplates,
        sentEmails: MockData.sentEmails,
        chat: const [],
        notifications: MockData.notifications,
        meetings: MockData.meetings,
        lectureVideos: MockData.lectureVideos,
        videoProgress: MockData.videoProgress,
        expenses: MockData.expenses,
        assets: MockData.assets,
        expansionPlans: MockData.expansionPlans,
        housing: MockData.housing,
        projectGroups: MockData.projectGroups,
        milestones: MockData.projectMilestones,
        groupMessages: MockData.groupMessages,
        quizResults: MockData.quizResults,
        doctorAttendance: MockData.doctorAttendance,
        permissionGroups: MockData.permissionGroups,
        enrollments: MockData.enrollments,
        studentAttendance: MockData.studentAttendance,
        auditLog: MockData.auditLog,
      );
}

final appProvider = NotifierProvider<AppController, AppState>(AppController.new);

class AppController extends Notifier<AppState> {
  static const _kPrefix = 'ci_v1_';

  @override
  AppState build() {
    final s = AppState.initial();
    final storedUser = _readOne<AppUser>('user', AppUser.fromJson);
    final groups = _readList<PermissionGroup>('permissionGroups', PermissionGroup.fromJson, s.permissionGroups, seedEmpty: true);
    final rawUsers = AcademicNumberService.lockAll(_readList<AppUser>('users', AppUser.fromJson, s.users, seedEmpty: true));
    var usersChanged = false;
    final users = rawUsers.map((user) {
      final migrated = AuthService.ensureCredentials(user);
      final synced = _syncPermissions(migrated, groups);
      if (jsonEncode(synced.toJson()) != jsonEncode(user.toJson())) usersChanged = true;
      return synced;
    }).toList();
    // Ensure the owner account is available on devices that already stored
    // an older seed list before this account was introduced.
    final ownerSeed = s.users.where((u) => u.id == 'u_admin_owner').cast<AppUser?>().firstOrNull;
    if (ownerSeed != null && !users.any((u) => u.id == ownerSeed.id || u.email.toLowerCase() == ownerSeed.email.toLowerCase())) {
      final locked = AcademicNumberService.lock(ownerSeed, AcademicNumberService.numbers(users));
      users.add(_syncPermissions(AuthService.ensureCredentials(locked), groups));
      usersChanged = true;
    }
    if (usersChanged) _write('users', users);
    AppUser? currentUser;
    if (storedUser != null) {
      final storedId = storedUser.id;
      final match = users.where((u) => u.id == storedId).cast<AppUser?>().firstOrNull;
      currentUser = match ?? _syncPermissions(AuthService.ensureCredentials(AcademicNumberService.lock(storedUser, AcademicNumberService.numbers(users))), groups);
    }
    return AppState(
      currentUser: currentUser,
      users: users,
      courses: _readList<Course>('courses', Course.fromJson, s.courses, seedEmpty: true),
      schedule: _readList<ScheduleItem>('schedule', ScheduleItem.fromJson, s.schedule, seedEmpty: true),
      materials: _readList<StudyMaterial>('materials', StudyMaterial.fromJson, s.materials, seedEmpty: true),
      exams: _readList<Exam>('exams', Exam.fromJson, s.exams, seedEmpty: true),
      submissions: _readList<ExamSubmission>('submissions', ExamSubmission.fromJson, s.submissions, seedEmpty: true),
      grades: _readList<Grade>('grades', Grade.fromJson, s.grades, seedEmpty: true),
      payments: _readList<Payment>('payments', Payment.fromJson, s.payments, seedEmpty: true),
      news: _readList<NewsItem>('news', NewsItem.fromJson, s.news, seedEmpty: true),
      tickets: _readList<SupportTicket>('tickets', SupportTicket.fromJson, s.tickets, seedEmpty: true),
      emailTemplates: _readList<EmailTemplate>('emailTemplates', EmailTemplate.fromJson, s.emailTemplates, seedEmpty: true),
      sentEmails: _readList<SentEmail>('sentEmails', SentEmail.fromJson, s.sentEmails, seedEmpty: true),
      chat: _readList<AiChatMessage>('chat', AiChatMessage.fromJson, const []),
      notifications: _readList<AppNotification>('notifications', AppNotification.fromJson, s.notifications),
      meetings: _readList<Meeting>('meetings', Meeting.fromJson, s.meetings, seedEmpty: true),
      lectureVideos: _readList<LectureVideo>('lectureVideos', LectureVideo.fromJson, s.lectureVideos, seedEmpty: true),
      videoProgress: _readList<VideoProgress>('videoProgress', VideoProgress.fromJson, s.videoProgress, seedEmpty: true),
      expenses: _readList<Expense>('expenses', Expense.fromJson, s.expenses, seedEmpty: true),
      assets: _readList<InstituteAsset>('assets', InstituteAsset.fromJson, s.assets, seedEmpty: true),
      expansionPlans: _readList<ExpansionPlan>('expansionPlans', ExpansionPlan.fromJson, s.expansionPlans, seedEmpty: true),
      housing: _readList<HousingRecord>('housing', HousingRecord.fromJson, s.housing, seedEmpty: true),
      projectGroups: _readList<ProjectGroup>('projectGroups', ProjectGroup.fromJson, s.projectGroups, seedEmpty: true),
      milestones: _readList<ProjectMilestone>('milestones', ProjectMilestone.fromJson, s.milestones, seedEmpty: true),
      groupMessages: _readList<GroupMessage>('groupMessages', GroupMessage.fromJson, s.groupMessages, seedEmpty: true),
      quizResults: _readList<QuizResult>('quizResults', QuizResult.fromJson, s.quizResults, seedEmpty: true),
      doctorAttendance: _readList<DoctorAttendance>('doctorAttendance', DoctorAttendance.fromJson, s.doctorAttendance, seedEmpty: true),
      permissionGroups: groups,
      enrollments: _readList<Enrollment>('enrollments', Enrollment.fromJson, s.enrollments, seedEmpty: true),
      studentAttendance: _readList<StudentAttendance>('studentAttendance', StudentAttendance.fromJson, s.studentAttendance, seedEmpty: true),
      auditLog: _readList<AuditLogEntry>('auditLog', AuditLogEntry.fromJson, s.auditLog),
    );
  }

  List<T> _readList<T>(String key, T Function(Map<String, dynamic>) fromJson, List<T> fallback, {bool seedEmpty = false}) {
    final raw = LocalStore.read('$_kPrefix$key');
    if (raw == null || raw.isEmpty) return fallback;
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      final items = decoded.map((e) => fromJson(Map<String, dynamic>.from(e as Map))).toList();
      if (items.isEmpty && seedEmpty) return fallback;
      return items;
    } catch (_) {
      return fallback;
    }
  }

  T? _readOne<T>(String key, T Function(Map<String, dynamic>) fromJson) {
    final raw = LocalStore.read('$_kPrefix$key');
    if (raw == null || raw.isEmpty) return null;
    try {
      return fromJson(Map<String, dynamic>.from(jsonDecode(raw) as Map));
    } catch (_) {
      return null;
    }
  }

  void _write(String key, Object? value) {
    try {
      if (value == null) {
        LocalStore.clear('$_kPrefix$key');
        return;
      }
      final json = value is List
          ? jsonEncode(value.map((e) => (e as dynamic).toJson()).toList())
          : jsonEncode((value as dynamic).toJson());
      LocalStore.write('$_kPrefix$key', json);
    } catch (_) {}
  }

  AppUser? get user => state.currentUser;

  String? login(String email, String password) {
    final normalized = email.trim().toLowerCase();
    final found = state.users
        .where((u) => u.email.toLowerCase() == normalized)
        .cast<AppUser?>()
        .firstOrNull;
    if (found == null) return 'البريد الإلكتروني غير مسجل في النظام';
    if (!found.active) return 'تم إيقاف هذا الحساب، تواصل مع الإدارة';
    if (!AuthService.verify(found, password)) return 'كلمة المرور غير صحيحة';
    var user = found;
    if ((user.passwordHash ?? '').isEmpty) {
      user = AuthService.ensureCredentials(user);
      final users = state.users.map((u) => u.id == user.id ? user : u).toList();
      state = _copy(currentUser: user, users: users);
      _write('users', users);
    } else {
      state = _copy(currentUser: user);
    }
    _write('user', user);
    return null;
  }

  void logout() {
    state = _copy(clearUser: true, clearChatList: true);
    _write('user', null);
  }

  /// Changes the signed-in user's password after verifying the current one.
  String? changePassword(String userId, String currentPassword, String newPassword) {
    final target = state.users.where((u) => u.id == userId).cast<AppUser?>().firstOrNull;
    if (target == null) return 'المستخدم غير موجود';
    if (!AuthService.verify(target, currentPassword)) return 'كلمة المرور الحالية غير صحيحة';
    final validation = AuthService.validatePassword(newPassword);
    if (validation != null) return validation;
    if (currentPassword == newPassword) return 'كلمة المرور الجديدة يجب أن تختلف عن الحالية';
    final updated = AuthService.withPassword(target, newPassword);
    final users = state.users.map((u) => u.id == userId ? updated : u).toList();
    final current = state.currentUser?.id == userId ? updated : state.currentUser;
    state = _copy(users: users, currentUser: current);
    _write('users', users);
    if (current != null && current.id == userId) _write('user', current);
    _audit('تغيير كلمة المرور', 'قام ${target.name} بتغيير كلمة مرور حسابه', actorId: userId);
    return null;
  }

  /// Lets an administrator set a temporary password for another account.
  String? resetPassword(String userId, String newPassword) {
    final actor = state.currentUser;
    if (actor == null || !Permissions.can(actor, Permission.manageUsers)) {
      return 'لا تملك صلاحية إدارة المستخدمين';
    }
    final target = state.users.where((u) => u.id == userId).cast<AppUser?>().firstOrNull;
    if (target == null) return 'المستخدم غير موجود';
    final validation = AuthService.validatePassword(newPassword);
    if (validation != null) return validation;
    final updated = AuthService.withPassword(target, newPassword, mustChangePassword: true);
    final users = state.users.map((u) => u.id == userId ? updated : u).toList();
    final current = state.currentUser?.id == userId ? updated : state.currentUser;
    state = _copy(users: users, currentUser: current);
    _write('users', users);
    if (current != null && current.id == userId) _write('user', current);
    _audit('إعادة تعيين كلمة المرور', 'تم تغيير كلمة مرور ${target.name} بواسطة ${actor.name}');
    return null;
  }

  /// Replaces a user's group assignments, direct grants and explicit denies.
  bool setUserPermissions(
    String userId, {
    required List<String> groupIds,
    required List<String> directPermissions,
    required List<String> deniedPermissions,
    List<String>? tableIds,
  }) {
    final actor = state.currentUser;
    if (actor == null || !Permissions.can(actor, Permission.managePermissions)) return false;
    final target = state.users.where((u) => u.id == userId).cast<AppUser?>().firstOrNull;
    if (target == null) return false;
    final validGroups = state.permissionGroups.map((g) => g.id).toSet();
    final validPermissions = Permission.values.map((p) => p.name).toSet();
    final next = target.copyWith(
      permissionGroupIds: groupIds.where(validGroups.contains).toSet().toList(),
      directPermissions: directPermissions.where(validPermissions.contains).toSet().toList()..sort(),
      deniedPermissions: deniedPermissions.where(validPermissions.contains).toSet().toList()..sort(),
      tableIds: tableIds == null ? target.tableIds : Tables.normalizeIds(tableIds),
    );
    final synced = _syncPermissions(next, state.permissionGroups);
    final users = state.users.map((u) => u.id == userId ? synced : u).toList();
    final current = state.currentUser?.id == userId ? synced : state.currentUser;
    state = _copy(users: users, currentUser: current);
    _write('users', users);
    if (current != null && current.id == userId) _write('user', current);
    _audit('تعديل صلاحيات مستخدم', 'تم تحديث صلاحيات ${synced.name} (${synced.permissions.length} صلاحية · ${synced.tables.length} جدول/وحدة)');
    return true;
  }

  bool savePermissionGroup(PermissionGroup group) {
    final actor = state.currentUser;
    if (actor == null || !Permissions.can(actor, Permission.managePermissions)) return false;
    final valid = Permission.values.map((p) => p.name).toSet();
    final cleaned = group.copyWith(
      permissions: group.permissions.where(valid.contains).toSet().toList()..sort(),
      tableIds: Tables.normalizeIds(group.tableIds),
      updatedAt: DateTime.now(),
    );
    final groups = state.permissionGroups.any((g) => g.id == cleaned.id)
        ? state.permissionGroups.map((g) => g.id == cleaned.id ? cleaned : g).toList()
        : [...state.permissionGroups, cleaned];
    _applyGroups(groups, 'حفظ مجموعة صلاحيات', 'تم حفظ مجموعة «${cleaned.name}» (${cleaned.permissions.length} صلاحية · ${cleaned.tableIds.length} جدول/وحدة)');
    return true;
  }

  bool deletePermissionGroup(String id) {
    final actor = state.currentUser;
    if (actor == null || !Permissions.can(actor, Permission.managePermissions)) return false;
    final group = state.permissionGroups.where((g) => g.id == id).cast<PermissionGroup?>().firstOrNull;
    if (group == null) return false;
    final groups = state.permissionGroups.where((g) => g.id != id).toList();
    _applyGroups(groups, 'حذف مجموعة صلاحيات', 'تم حذف مجموعة «${group.name}»');
    return true;
  }

  void _applyGroups(List<PermissionGroup> groups, String action, String details) {
    final users = state.users.map((u) => _syncPermissions(u, groups)).toList();
    final current = state.currentUser == null
        ? null
        : users.where((u) => u.id == state.currentUser!.id).cast<AppUser?>().firstOrNull ?? state.currentUser;
    state = _copy(permissionGroups: groups, users: users, currentUser: current);
    _write('permissionGroups', groups);
    _write('users', users);
    if (current != null) _write('user', current);
    _audit(action, details);
  }

  void addEnrollment(Enrollment enrollment) {
    if (state.enrollments.any((e) => e.studentId == enrollment.studentId && e.courseId == enrollment.courseId)) return;
    _commit(_copy(enrollments: [...state.enrollments, enrollment]));
    _audit('تسجيل طالب في مادة', 'تم تسجيل ${_userLabel(enrollment.studentId)} في ${_courseLabel(enrollment.courseId)}');
  }

  void removeEnrollment(String id) {
    final existing = state.enrollments.where((e) => e.id == id).cast<Enrollment?>().firstOrNull;
    if (existing == null) return;
    _commit(_copy(enrollments: state.enrollments.where((e) => e.id != id).toList()));
    _audit('إلغاء تسجيل طالب', 'تم إلغاء تسجيل ${_userLabel(existing.studentId)} من ${_courseLabel(existing.courseId)}');
  }

  void addStudentAttendance(StudentAttendance record) {
    _commit(_copy(studentAttendance: [...state.studentAttendance, record]));
  }

  void updateStudentAttendance(StudentAttendance record) {
    _commit(_copy(studentAttendance: state.studentAttendance.map((a) => a.id == record.id ? record : a).toList()));
  }

  void deleteStudentAttendance(String id) {
    _commit(_copy(studentAttendance: state.studentAttendance.where((a) => a.id != id).toList()));
  }

  void recordAudit(String action, String details) => _audit(action, details);

  void _audit(String action, String details, {String? actorId}) {
    final entry = AuditLogEntry(
      id: _uuid.v4(),
      actorId: actorId ?? state.currentUser?.id ?? 'system',
      action: action,
      details: details,
      at: DateTime.now(),
    );
    state = _copy(auditLog: [entry, ...state.auditLog]);
    _write('auditLog', state.auditLog);
  }

  String _userLabel(String id) => state.users.where((u) => u.id == id).cast<AppUser?>().firstOrNull?.name ?? 'مستخدم';

  String _courseLabel(String id) => state.courses.where((c) => c.id == id).cast<Course?>().firstOrNull?.name ?? 'مادة';

  void _commit(AppState next) {
    state = next;
    _write('users', next.users);
    _write('permissionGroups', next.permissionGroups);
    _write('enrollments', next.enrollments);
    _write('studentAttendance', next.studentAttendance);
    _write('auditLog', next.auditLog);
    _write('courses', next.courses);
    _write('schedule', next.schedule);
    _write('materials', next.materials);
    _write('exams', next.exams);
    _write('submissions', next.submissions);
    _write('grades', next.grades);
    _write('payments', next.payments);
    _write('news', next.news);
    _write('tickets', next.tickets);
    _write('emailTemplates', next.emailTemplates);
    _write('sentEmails', next.sentEmails);
    _write('notifications', next.notifications);
    _write('meetings', next.meetings);
    _write('lectureVideos', next.lectureVideos);
    _write('videoProgress', next.videoProgress);
    _write('expenses', next.expenses);
    _write('assets', next.assets);
    _write('expansionPlans', next.expansionPlans);
    _write('housing', next.housing);
    _write('projectGroups', next.projectGroups);
    _write('milestones', next.milestones);
    _write('groupMessages', next.groupMessages);
    _write('quizResults', next.quizResults);
    _write('doctorAttendance', next.doctorAttendance);
    _write('chat', next.chat);
  }

  AppState _copy({
    AppUser? currentUser,
    bool clearUser = false,
    List<AppUser>? users,
    List<Course>? courses,
    List<ScheduleItem>? schedule,
    List<StudyMaterial>? materials,
    List<Exam>? exams,
    List<ExamSubmission>? submissions,
    List<Grade>? grades,
    List<Payment>? payments,
    List<NewsItem>? news,
    List<SupportTicket>? tickets,
    List<EmailTemplate>? emailTemplates,
    List<SentEmail>? sentEmails,
    List<AiChatMessage>? chat,
    List<AppNotification>? notifications,
    List<Meeting>? meetings,
    List<LectureVideo>? lectureVideos,
    List<VideoProgress>? videoProgress,
    List<Expense>? expenses,
    List<InstituteAsset>? assets,
    List<ExpansionPlan>? expansionPlans,
    List<HousingRecord>? housing,
    List<ProjectGroup>? projectGroups,
    List<ProjectMilestone>? milestones,
    List<GroupMessage>? groupMessages,
    List<QuizResult>? quizResults,
    List<DoctorAttendance>? doctorAttendance,
    List<PermissionGroup>? permissionGroups,
    List<Enrollment>? enrollments,
    List<StudentAttendance>? studentAttendance,
    List<AuditLogEntry>? auditLog,
    bool clearChatList = false,
  }) =>
      AppState(
        currentUser: clearUser ? null : currentUser ?? state.currentUser,
        users: users ?? state.users,
        courses: courses ?? state.courses,
        schedule: schedule ?? state.schedule,
        materials: materials ?? state.materials,
        exams: exams ?? state.exams,
        submissions: submissions ?? state.submissions,
        grades: grades ?? state.grades,
        payments: payments ?? state.payments,
        news: news ?? state.news,
        tickets: tickets ?? state.tickets,
        emailTemplates: emailTemplates ?? state.emailTemplates,
        sentEmails: sentEmails ?? state.sentEmails,
        chat: clearChatList ? const [] : chat ?? state.chat,
        notifications: notifications ?? state.notifications,
        meetings: meetings ?? state.meetings,
        lectureVideos: lectureVideos ?? state.lectureVideos,
        videoProgress: videoProgress ?? state.videoProgress,
        expenses: expenses ?? state.expenses,
        assets: assets ?? state.assets,
        expansionPlans: expansionPlans ?? state.expansionPlans,
        housing: housing ?? state.housing,
        projectGroups: projectGroups ?? state.projectGroups,
        milestones: milestones ?? state.milestones,
        groupMessages: groupMessages ?? state.groupMessages,
        quizResults: quizResults ?? state.quizResults,
        doctorAttendance: doctorAttendance ?? state.doctorAttendance,
        permissionGroups: permissionGroups ?? state.permissionGroups,
        enrollments: enrollments ?? state.enrollments,
        studentAttendance: studentAttendance ?? state.studentAttendance,
        auditLog: auditLog ?? state.auditLog,
      );

  /// Recomputes the effective permission list stored on a user from their role,
  /// permission groups and explicit direct grants/denies.
  static AppUser _syncPermissions(AppUser user, List<PermissionGroup> groups) {
    final allTables = Tables.ids(SystemTable.values);
    if (user.role == AppRole.admin) {
      return user.copyWith(
        permissions: Permissions.names(Permission.values),
        directPermissions: const [],
        deniedPermissions: const [],
        tableIds: const [],
        tables: allTables,
      );
    }
    final selected = groups.where((g) => user.permissionGroupIds.contains(g.id));
    final fromGroups = Permissions.fromGroups(selected).map((p) => p.name).toSet();
    final direct = user.directPermissions
        .map((name) => PermissionX.parse(name)?.name)
        .whereType<String>()
        .toSet();
    final denied = user.deniedPermissions
        .map((name) => PermissionX.parse(name)?.name)
        .whereType<String>()
        .toSet();
    final effective = {...fromGroups, ...direct}..removeAll(denied);
    final sorted = effective.toList()..sort();
    final sortedDirect = direct.toList()..sort();
    final sortedDenied = denied.toList()..sort();
    final directTables = Tables.normalizeIds(user.tableIds);
    final fromGroupsTables = Tables.groupTableIds(user, groups);
    final combinedTables = {...directTables, ...fromGroupsTables};
    final effectiveTables = combinedTables.isEmpty
        ? Tables.defaultIdsForRole(user.role)
        : (combinedTables.toList()..sort());
    return user.copyWith(
      permissions: sorted,
      directPermissions: sortedDirect,
      deniedPermissions: sortedDenied,
      tableIds: directTables,
      tables: effectiveTables,
    );
  }


  void notify(
    String title,
    String body,
    AppNotificationType type, {
    String? targetUserId,
    AppRole? targetRole,
    String? route,
  }) {
    final item = AppNotification(
      id: _uuid.v4(),
      title: title,
      body: body,
      type: type,
      createdAt: DateTime.now(),
      targetUserId: targetUserId,
      targetRole: targetRole,
      route: route,
    );
    state = _copy(notifications: [item, ...state.notifications]);
    _write('notifications', state.notifications);
    if (LocalStore.read('notifications.enabled') == '0') return;
    NotificationService.instance.show(
      title: title,
      body: body,
      type: type,
      route: route,
      sound: LocalStore.read('sound.notification') ?? 'tone_chime',
    );
  }

  bool _visibleTo(AppNotification n, AppUser user) =>
      (n.targetUserId == null || n.targetUserId == user.id) &&
      (n.targetRole == null || n.targetRole == user.role);

  void markNotificationRead(String id, {String? userId}) {
    final uid = userId ?? state.currentUser?.id;
    if (uid == null) return;
    _updateNotifications(state.notifications.map((n) => n.id == id ? n.markRead(uid) : n).toList());
  }

  void markAllNotificationsRead({String? userId}) {
    final actor = state.currentUser;
    final uid = userId ?? actor?.id;
    if (uid == null) return;
    _updateNotifications(state.notifications.map((n) {
      final visible = actor != null ? _visibleTo(n, actor) : (n.targetUserId == null || n.targetUserId == uid);
      return visible ? n.markRead(uid) : n;
    }).toList());
  }

  void clearNotifications({AppUser? user}) {
    final actor = user ?? state.currentUser;
    if (actor == null) {
      _updateNotifications(const []);
      return;
    }
    _updateNotifications(state.notifications.where((n) => !_visibleTo(n, actor)).toList());
  }

  void deleteNotification(String id) => _updateNotifications(
        state.notifications.where((n) => n.id != id).toList(),
      );

  void _updateNotifications(List<AppNotification> items) {
    state = _copy(notifications: items);
    _write('notifications', items);
  }

  List<AppNotification> notificationsFor(AppUser user) =>
      state.notifications.where((n) => _visibleTo(n, user)).toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  int unreadCount(AppUser user) => notificationsFor(user).where((n) => !n.isReadBy(user.id)).length;

  void addExam(Exam exam) {
    _commit(_copy(exams: [...state.exams, exam]));
    notify('امتحان جديد', 'تم إنشاء امتحان: ${exam.title}', AppNotificationType.academic, targetRole: AppRole.student, route: '/exams');
  }

  void updateExam(Exam exam) {
    _commit(_copy(exams: state.exams.map((e) => e.id == exam.id ? exam : e).toList()));
    notify('تحديث امتحان', 'تم تحديث: ${exam.title} · ${exam.status.label}', AppNotificationType.academic, targetRole: AppRole.student, route: '/exams');
  }

  void deleteExam(String id) {
    _commit(_copy(exams: state.exams.where((e) => e.id != id).toList()));
    notify('حذف امتحان', 'تم حذف امتحان من النظام', AppNotificationType.academic, targetRole: AppRole.student, route: '/exams');
  }

  void addMaterial(StudyMaterial material) {
    _commit(_copy(materials: [...state.materials, material]));
    notify('ملزمة جديدة', 'تم رفع: ${material.title}', AppNotificationType.academic, route: '/materials');
  }

  void deleteMaterial(String id) {
    _commit(_copy(materials: state.materials.where((m) => m.id != id).toList()));
    notify('حذف ملزمة', 'تم حذف إحدى الملازم', AppNotificationType.academic, route: '/materials');
  }

  void submitExam(String examId, Map<String, String> answers) {
    final uid = state.currentUser?.id;
    if (uid == null) return;
    final exam = state.exams.firstWhere((e) => e.id == examId);
    final result = GradingService.grade(exam, answers);
    final fullyAuto = !result.needsReview;
    final submission = ExamSubmission(
      id: _uuid.v4(),
      examId: examId,
      studentId: uid,
      answers: answers,
      submittedAt: DateTime.now(),
      grade: fullyAuto ? result.autoScore : null,
      feedback: result.feedback,
      status: fullyAuto ? SubmissionStatus.graded : SubmissionStatus.submitted,
      autoGrade: result.autoScore,
      needsManualReview: result.needsReview,
    );
    _commit(_copy(submissions: [...state.submissions, submission]));
    notify('تم تسليم الامتحان', 'استلمنا إجابتك على: ${exam.title}', AppNotificationType.academic, targetUserId: uid, route: '/exams');
    notify('تسليم جديد', 'تم تسليم إجابة تحتاج مراجعتك', AppNotificationType.academic, targetRole: AppRole.doctor, route: '/submissions');
    if (fullyAuto) {
      _commit(_copy(grades: [
        ...state.grades,
        Grade(
          id: _uuid.v4(),
          studentId: uid,
          courseId: exam.courseId,
          examId: examId,
          value: result.autoScore,
          max: exam.totalMarks,
          term: 'الفصل 2',
          remark: result.feedback,
        ),
      ]));
    }
  }

  void gradeSubmission(String id, double grade, String feedback) {
    final updated = state.submissions.map((s) {
      if (s.id != id) return s;
      return s.copyWith(grade: grade, feedback: feedback, status: SubmissionStatus.graded, needsManualReview: false);
    }).toList();
    final target = state.submissions.firstWhere((s) => s.id == id);
    final exam = state.exams.where((e) => e.id == target.examId).cast<Exam?>().firstOrNull;
    if (exam == null) return;
    final gradeRecord = Grade(
      id: _uuid.v4(),
      studentId: target.studentId,
      courseId: exam.courseId,
      examId: target.examId,
      value: grade,
      max: exam.totalMarks,
      term: 'الفصل 2',
      remark: feedback,
    );
    final existing = state.grades.indexWhere((g) => g.examId == target.examId && g.studentId == target.studentId);
    final grades = existing == -1
        ? [...state.grades, gradeRecord]
        : state.grades.map((g) => g == state.grades[existing] ? gradeRecord : g).toList();
    _commit(_copy(submissions: updated, grades: grades));
    notify('تم رصد درجتك', '${target.studentId} · ${grade.toStringAsFixed(0)}/${exam.totalMarks.toStringAsFixed(0)}', AppNotificationType.academic, targetUserId: target.studentId, route: '/grades');
  }

  void addPayment(Payment payment) {
    _commit(_copy(payments: [...state.payments, payment]));
    notify('فاتورة جديدة', '${payment.description} · ${payment.amount.toStringAsFixed(0)} ج.م', AppNotificationType.finance, targetUserId: payment.studentId, route: '/payments');
  }

  void updatePayment(String id, PaymentStatus status, {String? method}) {
    final payments = state.payments.map((p) {
      if (p.id != id) return p;
      return p.copyWith(
        status: status,
        paidDate: status == PaymentStatus.paid ? DateTime.now() : null,
        method: method ?? p.method,
      );
    }).toList();
    _commit(_copy(payments: payments));
    if (status == PaymentStatus.paid) {
      final target = state.payments.firstWhere((p) => p.id == id);
      notify('تم تسجيل الدفع', 'تم استلام دفعتك بنجاح', AppNotificationType.finance, targetUserId: target.studentId, route: '/payments');
    }
  }

  void addNews(NewsItem item) {
    _commit(_copy(news: [item, ...state.news]));
    notify('خبر جديد', item.title, AppNotificationType.system, route: '/news');
  }

  void deleteNews(String id) => _commit(_copy(news: state.news.where((n) => n.id != id).toList()));

  void addTicket(SupportTicket ticket) {
    _commit(_copy(tickets: [ticket, ...state.tickets]));
    notify('تذكرة جديدة', ticket.subject, AppNotificationType.ticket, targetRole: AppRole.technical, route: '/tickets');
    notify('تم استلام طلبك', 'رقم التذكرة: ${ticket.id.substring(0, 6)}', AppNotificationType.ticket, targetUserId: ticket.createdBy, route: '/tickets');
  }

  void updateTicket(String id, TicketStatus status) {
    final ticket = state.tickets.firstWhere((t) => t.id == id);
    _commit(_copy(tickets: state.tickets.map((t) => t.id == id ? t.copyWith(status: status) : t).toList()));
    notify('تحديث التذكرة', '${ticket.subject} · ${status.label}', AppNotificationType.ticket, targetUserId: ticket.createdBy, route: '/tickets');
  }

  void replyTicket(String id, String message) {
    final ticket = state.tickets.firstWhere((t) => t.id == id);
    _commit(_copy(tickets: state.tickets.map((t) => t.id == id ? t.copyWith(messages: [...t.messages, message], status: TicketStatus.inProgress) : t).toList()));
    notify('رد على تذكرتك', '${ticket.subject}: $message', AppNotificationType.ticket, targetUserId: ticket.createdBy, route: '/tickets');
  }

  void addUser(AppUser user) {
    var locked = AcademicNumberService.lock(user, AcademicNumberService.numbers(state.users));
    if ((locked.passwordHash ?? '').isEmpty) {
      locked = AuthService.withPassword(
        locked,
        AuthService.defaultPasswordFor(locked.role),
        mustChangePassword: true,
      );
    }
    locked = _syncPermissions(locked, state.permissionGroups);
    _commit(_copy(users: [...state.users, locked]));
    notify('مستخدم جديد', 'انضم ${locked.name} إلى المعهد', AppNotificationType.user, targetRole: AppRole.admin, route: '/people');
    _audit('إضافة مستخدم', 'تم إنشاء حساب ${locked.name} (${locked.role.label})');
  }

  void addUsers(List<AppUser> users) {
    if (users.isEmpty) return;
    final used = AcademicNumberService.numbers(state.users);
    final locked = <AppUser>[];
    for (final user in users) {
      var item = AcademicNumberService.lock(user, used);
      if ((item.passwordHash ?? '').isEmpty) {
        item = AuthService.withPassword(
          item,
          AuthService.defaultPasswordFor(item.role),
          mustChangePassword: true,
        );
      }
      item = _syncPermissions(item, state.permissionGroups);
      used.add(item.academicNumber!);
      locked.add(item);
    }
    _commit(_copy(users: [...state.users, ...locked]));
    notify('مستخدمون جدد', 'تمت إضافة ${locked.length} حساب جديد', AppNotificationType.user, targetRole: AppRole.admin, route: '/people');
    _audit('إضافة مستخدمين', 'تمت إضافة ${locked.length} حساباً جديداً عبر الاستيراد');
  }

  void updateUser(AppUser user) {
    final existing = state.users.firstWhere(
      (u) => u.id == user.id,
      orElse: () => user,
    );
    final merged = user.copyWith(
      passwordHash: user.passwordHash ?? existing.passwordHash,
      passwordSalt: user.passwordSalt ?? existing.passwordSalt,
      passwordUpdatedAt: user.passwordUpdatedAt ?? existing.passwordUpdatedAt,
      permissionGroupIds: user.permissionGroupIds,
      directPermissions: user.directPermissions,
      deniedPermissions: user.deniedPermissions,
      tableIds: user.tableIds,
    );
    final protected = existing.academicNumber == null
        ? AcademicNumberService.lock(merged, AcademicNumberService.numbers(state.users))
        : merged.copyWith(
            studentCode: existing.studentCode,
            academicNumber: existing.academicNumber,
            academicNumberSeal: existing.academicNumberSeal,
          );
    final synced = _syncPermissions(protected, state.permissionGroups);
    final users = state.users.map((u) => u.id == synced.id ? synced : u).toList();
    final current = state.currentUser?.id == synced.id ? synced : state.currentUser;
    state = _copy(currentUser: current, users: users);
    _write('users', users);
    if (current != null) _write('user', current);
    if (user.role != existing.role) {
      _audit('تغيير دور حساب', 'تم تغيير دور ${synced.name} من ${existing.role.label} إلى ${synced.role.label}');
    }
  }

  void addEmailTemplate(EmailTemplate template) =>
      _commit(_copy(emailTemplates: [...state.emailTemplates, template]));

  void deleteEmailTemplate(String id) =>
      _commit(_copy(emailTemplates: state.emailTemplates.where((t) => t.id != id).toList()));

  void sendEmail(String to, String subject, String body) {
    final sender = state.currentUser?.id ?? 'system';
    _commit(_copy(sentEmails: [
      SentEmail(id: _uuid.v4(), to: to, subject: subject, body: body, sentAt: DateTime.now(), sentBy: sender),
      ...state.sentEmails,
    ]));
  }

  void addChatMessage(AiChatMessage message) {
    state = _copy(chat: [...state.chat, message]);
    _write('chat', state.chat);
  }

  void clearChat() {
    state = _copy(clearChatList: true);
    _write('chat', const []);
  }

  void addMeeting(Meeting meeting) {
    _commit(_copy(meetings: [...state.meetings, meeting]));
    notify('ميتنج جديد', meeting.title, AppNotificationType.academic, targetRole: AppRole.student, route: '/meetings');
  }

  void updateMeeting(Meeting meeting) {
    _commit(_copy(meetings: state.meetings.map((m) => m.id == meeting.id ? meeting : m).toList()));
  }

  void deleteMeeting(String id) => _commit(_copy(meetings: state.meetings.where((m) => m.id != id).toList()));

  void addScheduleItem(ScheduleItem item) {
    _commit(_copy(schedule: [...state.schedule, item]));
    notify('تحديث الجدول', '${item.dayLabel} · ${item.room}', AppNotificationType.academic, targetRole: AppRole.student, route: '/schedule');
  }

  void updateScheduleItem(ScheduleItem item) {
    _commit(_copy(schedule: state.schedule.map((i) => i.id == item.id ? item : i).toList()));
  }

  void deleteScheduleItem(String id) => _commit(_copy(schedule: state.schedule.where((i) => i.id != id).toList()));

  void addLecture(LectureVideo video) {
    _commit(_copy(lectureVideos: [...state.lectureVideos, video]));
    notify('محاضرة فيديو جديدة', video.title, AppNotificationType.academic, targetRole: AppRole.student, route: '/lectures');
  }

  void deleteLecture(String id) {
    _commit(_copy(
      lectureVideos: state.lectureVideos.where((v) => v.id != id).toList(),
      videoProgress: state.videoProgress.where((p) => p.videoId != id).toList(),
    ));
  }

  void recordVideoWatch(
    String videoId, {
    required int fromSeconds,
    required int toSeconds,
    required int realSeconds,
    double playbackRate = 1,
    bool completed = false,
  }) {
    final uid = state.currentUser?.id;
    if (uid == null) return;
    final index = state.videoProgress.indexWhere((p) => p.videoId == videoId && p.studentId == uid);
    final video = state.lectureVideos.where((v) => v.id == videoId).cast<LectureVideo?>().firstOrNull;
    final duration = video?.durationSeconds ?? 0;
    var from = duration > 0 ? fromSeconds.clamp(0, duration) : fromSeconds;
    var to = duration > 0 ? toSeconds.clamp(0, duration) : toSeconds;

    final expectedAdvance = (realSeconds * playbackRate * 1.6 + 3).round();
    if (to - from > expectedAdvance) from = to;
    if (to < from) from = to;

    final previous = index == -1 ? null : state.videoProgress[index];
    final ranges = _mergeWatchRanges(previous?.ranges ?? const [], from, to);
    final covered = _watchSecondsFromRanges(ranges, duration);
    final actual = (previous?.actualSeconds ?? 0) + (realSeconds < 0 ? 0 : realSeconds);
    final isDone = completed || (duration > 0 && covered >= duration * 0.95);

    final progress = previous == null
        ? VideoProgress(
            id: _uuid.v4(),
            videoId: videoId,
            studentId: uid,
            watchedSeconds: covered,
            lastPositionSeconds: toSeconds,
            completed: isDone,
            updatedAt: DateTime.now(),
            ranges: ranges,
            actualSeconds: actual,
          )
        : previous.copyWith(
            watchedSeconds: covered,
            lastPositionSeconds: toSeconds,
            completed: isDone,
            ranges: ranges,
            actualSeconds: actual,
          );
    final list = index == -1
        ? [...state.videoProgress, progress]
        : state.videoProgress.map((p) => p.id == progress.id ? progress : p).toList();
    _commit(_copy(videoProgress: list));
  }

  void updateVideoProgress(String videoId, int positionSeconds, {bool completed = false}) {
    final existing = progressFor(videoId, state.currentUser?.id ?? '');
    recordVideoWatch(
      videoId,
      fromSeconds: existing?.lastPositionSeconds ?? 0,
      toSeconds: positionSeconds,
      realSeconds: 0,
      completed: completed,
    );
  }

  void addExpense(Expense expense) => _commit(_copy(expenses: [...state.expenses, expense]));

  void deleteExpense(String id) => _commit(_copy(expenses: state.expenses.where((e) => e.id != id).toList()));

  void addAsset(InstituteAsset asset) => _commit(_copy(assets: [...state.assets, asset]));

  void updateAsset(InstituteAsset asset) => _commit(_copy(assets: state.assets.map((a) => a.id == asset.id ? asset : a).toList()));

  void deleteAsset(String id) => _commit(_copy(assets: state.assets.where((a) => a.id != id).toList()));

  void addPlan(ExpansionPlan plan) => _commit(_copy(expansionPlans: [...state.expansionPlans, plan]));

  void updatePlan(ExpansionPlan plan) => _commit(_copy(expansionPlans: state.expansionPlans.map((p) => p.id == plan.id ? plan : p).toList()));

  void deletePlan(String id) => _commit(_copy(expansionPlans: state.expansionPlans.where((p) => p.id != id).toList()));

  void addHousing(HousingRecord record) => _commit(_copy(housing: [...state.housing, record]));

  void updateHousing(HousingRecord record) => _commit(_copy(housing: state.housing.map((h) => h.id == record.id ? record : h).toList()));

  void deleteHousing(String id) => _commit(_copy(housing: state.housing.where((h) => h.id != id).toList()));

  void addProjectGroup(ProjectGroup group) {
    _commit(_copy(projectGroups: [...state.projectGroups, group]));
    notify('مجموعة مشروع جديدة', 'تم إنشاء مجموعة: ${group.name}', AppNotificationType.academic, targetUserId: group.doctorId, route: '/groups');
    for (final id in group.memberIds) {
      notify('انضممت لمجموعة مشروع', '${group.name} · ${group.projectTitle}', AppNotificationType.academic, targetUserId: id, route: '/groups');
    }
  }

  void updateProjectGroup(ProjectGroup group) =>
      _commit(_copy(projectGroups: state.projectGroups.map((g) => g.id == group.id ? group : g).toList()));

  void deleteProjectGroup(String id) => _commit(_copy(
        projectGroups: state.projectGroups.where((g) => g.id != id).toList(),
        milestones: state.milestones.where((m) => m.groupId != id).toList(),
        groupMessages: state.groupMessages.where((m) => m.groupId != id).toList(),
      ));

  void addMilestone(ProjectMilestone milestone) {
    _commit(_copy(milestones: [...state.milestones, milestone]));
    final group = state.projectGroups.where((g) => g.id == milestone.groupId).cast<ProjectGroup?>().firstOrNull;
    if (group != null) {
      for (final id in group.memberIds) {
        notify('مرحلة جديدة في مشروعك', '${group.name} · ${milestone.title}', AppNotificationType.academic, targetUserId: id, route: '/groups');
      }
    }
  }

  void updateMilestone(ProjectMilestone milestone, {String? message, String? targetUserId}) {
    _commit(_copy(milestones: state.milestones.map((m) => m.id == milestone.id ? milestone : m).toList()));
    if (message != null && targetUserId != null) {
      notify('تحديث في مشروعك', message, AppNotificationType.academic, targetUserId: targetUserId, route: '/groups');
    }
  }

  void deleteMilestone(String id) => _commit(_copy(milestones: state.milestones.where((m) => m.id != id).toList()));

  void addGroupMessage(GroupMessage message) =>
      _commit(_copy(groupMessages: [...state.groupMessages, message]));

  void addQuizResult(QuizResult result) {
    _commit(_copy(quizResults: [...state.quizResults, result]));
    notify('نتيجة كويز جديدة', '${result.title} · ${result.percent.toStringAsFixed(0)}%', AppNotificationType.academic, targetUserId: result.studentId, route: '/grades');
  }

  void updateQuizResult(QuizResult result) =>
      _commit(_copy(quizResults: state.quizResults.map((q) => q.id == result.id ? result : q).toList()));

  void deleteQuizResult(String id) =>
      _commit(_copy(quizResults: state.quizResults.where((q) => q.id != id).toList()));

  void addDoctorAttendance(DoctorAttendance record) =>
      _commit(_copy(doctorAttendance: [...state.doctorAttendance, record]));

  void updateDoctorAttendance(DoctorAttendance record) =>
      _commit(_copy(doctorAttendance: state.doctorAttendance.map((a) => a.id == record.id ? record : a).toList()));

  void deleteDoctorAttendance(String id) =>
      _commit(_copy(doctorAttendance: state.doctorAttendance.where((a) => a.id != id).toList()));

  VideoProgress? progressFor(String videoId, String studentId) => state.videoProgress
      .where((p) => p.videoId == videoId && p.studentId == studentId)
      .cast<VideoProgress?>()
      .firstOrNull;

}

String newId() => _uuid.v4();

List<List<int>> _mergeWatchRanges(List<List<int>> existing, int from, int to) {
  final ranges = existing.map((r) => List<int>.from(r)).toList();
  if (to > from) ranges.add([from, to]);
  if (ranges.isEmpty) return const [];
  ranges.sort((a, b) => a[0].compareTo(b[0]));
  final merged = <List<int>>[
    [ranges.first[0], ranges.first[1]],
  ];
  for (var i = 1; i < ranges.length; i++) {
    final last = merged.last;
    if (ranges[i][0] <= last[1]) {
      if (ranges[i][1] > last[1]) last[1] = ranges[i][1];
    } else {
      merged.add(List<int>.from(ranges[i]));
    }
  }
  return merged;
}

int _watchSecondsFromRanges(List<List<int>> ranges, int duration) {
  var total = 0;
  for (final range in ranges) {
    final start = range[0].clamp(0, duration);
    final end = range[1].clamp(0, duration);
    if (end > start) total += end - start;
  }
  return total;
}
