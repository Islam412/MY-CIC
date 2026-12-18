import 'package:flutter/material.dart';

import '../data/models.dart';
import 'enums.dart';
import 'permissions.dart';

/// A selectable module/table in the system. Administrators can grant any of
/// these to a permission group or directly to an account.
enum SystemTableSection {
  general('عام', Icons.dashboard_customize_outlined),
  academic('الأكاديمي', Icons.school_outlined),
  followUp('المتابعة والتحليلات', Icons.insights_outlined),
  administration('الإدارة والأمان', Icons.admin_panel_settings_outlined),
  finance('المالية والعمليات', Icons.account_balance_wallet_outlined),
  content('المحتوى والإعلام', Icons.campaign_outlined),
  support('الدعم والتواصل', Icons.support_agent_outlined),
  system('النظام والشخصي', Icons.settings_outlined);

  const SystemTableSection(this.label, this.icon);

  final String label;
  final IconData icon;
}

enum SystemTable {
  dashboard(
    'لوحة التحكم',
    '/dashboard',
    Icons.dashboard_outlined,
    ['dashboard'],
    SystemTableSection.general,
  ),
  notifications(
    'الإشعارات',
    '/notifications',
    Icons.notifications_none_outlined,
    ['notifications'],
    SystemTableSection.general,
  ),
  ai(
    'المساعد الذكي كي',
    '/ai',
    Icons.auto_awesome_outlined,
    ['chat', 'ai.*'],
    SystemTableSection.general,
  ),
  schedule(
    'الجدول الأسبوعي',
    '/schedule',
    Icons.calendar_month_outlined,
    ['schedule'],
    SystemTableSection.academic,
  ),
  grades(
    'الدرجات',
    '/grades',
    Icons.grading_outlined,
    ['grades'],
    SystemTableSection.academic,
  ),
  materials(
    'الملازم والكتب',
    '/materials',
    Icons.menu_book_outlined,
    ['materials'],
    SystemTableSection.academic,
  ),
  exams(
    'الامتحانات',
    '/exams',
    Icons.assignment_outlined,
    ['exams'],
    SystemTableSection.academic,
  ),
  submissions(
    'حلول الامتحانات',
    '/submissions',
    Icons.rule_folder_outlined,
    ['submissions'],
    SystemTableSection.academic,
  ),
  lectures(
    'المحاضرات المرئية',
    '/lectures',
    Icons.video_library_outlined,
    ['lectureVideos', 'videoProgress'],
    SystemTableSection.academic,
  ),
  meetings(
    'الميتنجات',
    '/meetings',
    Icons.video_call_outlined,
    ['meetings'],
    SystemTableSection.academic,
  ),
  projects(
    'مجموعات المشاريع',
    '/groups',
    Icons.workspaces_outline,
    ['projectGroups', 'milestones', 'groupMessages'],
    SystemTableSection.academic,
  ),
  generator(
    'التوليد الأكاديمي',
    '/generator',
    Icons.auto_fix_high_outlined,
    ['generator'],
    SystemTableSection.academic,
  ),
  progress(
    'تطور الطلاب',
    '/progress',
    Icons.trending_up_outlined,
    ['progress'],
    SystemTableSection.followUp,
  ),
  analytics(
    'تحليلات الطلاب',
    '/progress-analytics',
    Icons.insights_outlined,
    ['quizResults', 'analytics'],
    SystemTableSection.followUp,
  ),
  doctorStudents(
    'متابعة طلاب الدكتور',
    '/doctor-students',
    Icons.groups_2_outlined,
    ['enrollments', 'studentAttendance'],
    SystemTableSection.followUp,
  ),
  attendance(
    'الحضور والانصراف',
    '/attendance',
    Icons.access_time_outlined,
    ['doctorAttendance', 'studentAttendance'],
    SystemTableSection.followUp,
  ),
  users(
    'المستخدمون والحسابات',
    '/people',
    Icons.groups_outlined,
    ['users'],
    SystemTableSection.administration,
  ),
  permissions(
    'الأدوار والصلاحيات',
    '/permissions',
    Icons.admin_panel_settings_outlined,
    ['permissionGroups', 'auditLog'],
    SystemTableSection.administration,
  ),
  importData(
    'استيراد البيانات',
    '/import',
    Icons.file_upload_outlined,
    ['import'],
    SystemTableSection.administration,
  ),
  payments(
    'المدفوعات والفواتير',
    '/payments',
    Icons.payments_outlined,
    ['payments'],
    SystemTableSection.finance,
  ),
  operations(
    'عمليات المعهد والمالية',
    '/operations',
    Icons.account_balance_wallet_outlined,
    ['expenses', 'assets', 'expansionPlans', 'housing'],
    SystemTableSection.finance,
  ),
  news(
    'الأخبار والإعلانات',
    '/news',
    Icons.campaign_outlined,
    ['news'],
    SystemTableSection.content,
  ),
  tickets(
    'تذاكر الدعم',
    '/tickets',
    Icons.confirmation_number_outlined,
    ['tickets'],
    SystemTableSection.support,
  ),
  emails(
    'الإيميلات والقوالب',
    '/emails',
    Icons.mail_outline,
    ['emailTemplates', 'sentEmails'],
    SystemTableSection.support,
  ),
  profile(
    'الملف الشخصي',
    '/profile',
    Icons.person_outline,
    ['user', 'profile'],
    SystemTableSection.system,
  ),
  appearance(
    'المظهر والتخصيص',
    '/appearance',
    Icons.palette_outlined,
    ['appearance.*'],
    SystemTableSection.system,
  ),
  database(
    'قاعدة البيانات والنسخ',
    '/database',
    Icons.storage_outlined,
    ['ci_v1_*'],
    SystemTableSection.system,
  );

  const SystemTable(
    this.label,
    this.route,
    this.icon,
    this.storageTables,
    this.section,
  );

  final String label;
  final String route;
  final IconData icon;

  /// Local-first storage tables / modules covered by this module.
  final List<String> storageTables;
  final SystemTableSection section;

  String get storageLabel => storageTables.join(' · ');
}

class Tables {
  const Tables._();

  static List<SystemTable> get all => SystemTable.values;

  static String label(SystemTable table, String languageCode) =>
      languageCode == 'en' ? _enLabels[table.name] ?? table.label : table.label;

  static SystemTable? parse(String name) {
    for (final table in SystemTable.values) {
      if (table.name == name) return table;
    }
    return null;
  }

  static SystemTable? forPath(String path) {
    for (final table in SystemTable.values) {
      if (table.route == path) return table;
    }
    return null;
  }

  static List<String> ids(Iterable<SystemTable> tables) =>
      tables.map((t) => t.name).toSet().toList()..sort();

  static List<SystemTable> fromIds(Iterable<String> ids) {
    final wanted = ids.toSet();
    return SystemTable.values.where((t) => wanted.contains(t.name)).toList();
  }

  static List<String> normalizeIds(Iterable<String> ids) =>
      fromIds(ids).map((t) => t.name).toList()..sort();

  static List<SystemTable> grouped(SystemTableSection section) =>
      SystemTable.values.where((t) => t.section == section).toList();

  /// Default modules per base role. Kept in sync with the legacy route lists.
  static Set<SystemTable> defaultsForRole(AppRole role) => switch (role) {
        AppRole.student => {
            SystemTable.dashboard,
            SystemTable.notifications,
            SystemTable.schedule,
            SystemTable.grades,
            SystemTable.materials,
            SystemTable.exams,
            SystemTable.payments,
            SystemTable.news,
            SystemTable.meetings,
            SystemTable.lectures,
            SystemTable.projects,
            SystemTable.analytics,
            SystemTable.ai,
            SystemTable.profile,
            SystemTable.appearance,
            SystemTable.database,
          },
        AppRole.doctor => {
            SystemTable.dashboard,
            SystemTable.notifications,
            SystemTable.exams,
            SystemTable.submissions,
            SystemTable.materials,
            SystemTable.grades,
            SystemTable.news,
            SystemTable.meetings,
            SystemTable.lectures,
            SystemTable.projects,
            SystemTable.ai,
            SystemTable.profile,
            SystemTable.schedule,
            SystemTable.appearance,
            SystemTable.database,
            SystemTable.generator,
            SystemTable.progress,
            SystemTable.analytics,
            SystemTable.attendance,
            SystemTable.doctorStudents,
          },
        AppRole.admin => SystemTable.values.toSet(),
        AppRole.finance => {
            SystemTable.dashboard,
            SystemTable.notifications,
            SystemTable.payments,
            SystemTable.emails,
            SystemTable.news,
            SystemTable.meetings,
            SystemTable.ai,
            SystemTable.profile,
            SystemTable.importData,
            SystemTable.appearance,
            SystemTable.database,
            SystemTable.operations,
            SystemTable.attendance,
          },
        AppRole.technical => {
            SystemTable.dashboard,
            SystemTable.notifications,
            SystemTable.tickets,
            SystemTable.emails,
            SystemTable.users,
            SystemTable.meetings,
            SystemTable.lectures,
            SystemTable.ai,
            SystemTable.profile,
            SystemTable.importData,
            SystemTable.appearance,
            SystemTable.database,
            SystemTable.generator,
          },
      };

  static List<String> defaultIdsForRole(AppRole role) => ids(defaultsForRole(role));

  /// Effective modules for a user. An administrator always has every module.
  /// Empty explicit lists mean the default modules of the user's role so old
  /// stored accounts keep working unchanged.
  static List<SystemTable> effective(AppUser user) {
    if (user.role == AppRole.admin) return SystemTable.values;
    final explicit = fromIds(user.tables);
    if (explicit.isNotEmpty) return explicit;
    return defaultsForRole(user.role).toList();
  }

  static List<String> effectiveIds(AppUser user) => ids(effective(user));

  static bool canAccess(AppUser user, SystemTable table) =>
      user.role == AppRole.admin || effective(user).contains(table);

  /// Table ids granted to the user through their selected permission groups.
  static List<String> groupTableIds(AppUser user, Iterable<PermissionGroup> groups) {
    final selected = groups.where((g) => user.permissionGroupIds.contains(g.id));
    final result = <String>{};
    for (final group in selected) {
      result.addAll(normalizeIds(group.tableIds));
    }
    return result.toList()..sort();
  }

  /// Single gate used by the router, shell and admin UI. Selected tables are
  /// authoritative; explicit permission grants still unlock delegated pages
  /// for accounts that were not limited to a manual table selection.
  static bool canOpen(AppUser user, String path) {
    // The developer/about page is public to every signed-in account.
    if (path == '/developer' || path == '/appearance' || path == '/profile' || path == '/notifications') return true;
    if (user.role == AppRole.admin) return true;
    final table = forPath(path);
    if (table != null && canAccess(user, table)) return true;
    if (user.tableIds.isNotEmpty) return false;
    if (path == '/permissions' && Permissions.can(user, Permission.managePermissions)) return true;
    if (path == '/doctor-students' && Permissions.can(user, Permission.viewStudentProgress)) return true;
    if (path == '/people' && Permissions.can(user, Permission.manageUsers)) return true;
    if (path == '/attendance' && Permissions.can(user, Permission.viewAttendance)) return true;
    return false;
  }

  static const Map<String, String> _enLabels = {
    'dashboard': 'Dashboard',
    'notifications': 'Notifications',
    'ai': 'Ki AI Assistant',
    'schedule': 'Weekly Schedule',
    'grades': 'Grades',
    'materials': 'Materials & Books',
    'exams': 'Exams',
    'submissions': 'Exam Submissions',
    'lectures': 'Lecture Videos',
    'meetings': 'Meetings',
    'projects': 'Project Groups',
    'generator': 'Academic Generator',
    'progress': 'Student Progress',
    'analytics': 'Student Analytics',
    'doctorStudents': 'Doctor Students',
    'attendance': 'Attendance',
    'users': 'Users & Accounts',
    'permissions': 'Roles & Permissions',
    'importData': 'Data Import',
    'payments': 'Payments & Invoices',
    'operations': 'Institute Operations',
    'news': 'News & Announcements',
    'tickets': 'Support Tickets',
    'emails': 'Emails & Templates',
    'profile': 'Profile',
    'appearance': 'Appearance',
    'database': 'Database & Backup',
  };
}
