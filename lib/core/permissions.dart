import 'package:flutter/material.dart';

import '../data/models.dart';
import 'enums.dart';

/// Every capability in the platform. Permissions are granted to a role by
/// default, and can additionally be granted/denied per user or through a
/// reusable permission group created by an administrator.
enum Permission {
  manageUsers,
  changeRoles,
  managePermissions,
  viewAuditLog,
  createExam,
  gradeExams,
  viewAllGrades,
  managePayments,
  publishNews,
  manageTickets,
  sendEmails,
  uploadMaterials,
  manageMeetings,
  manageLectures,
  manageSchedule,
  viewStudentProgress,
  manageStudentAttendance,
  viewAttendance,
  manageEnrollments,
  manageOperations,
  manageProjects,
}

enum PermissionCategory {
  administration('الإدارة', Icons.admin_panel_settings_outlined),
  academic('الأكاديمي', Icons.school_outlined),
  analytics('التحليلات والمتابعة', Icons.insights_outlined),
  finance('المالية', Icons.account_balance_wallet_outlined),
  support('الدعم والتواصل', Icons.support_agent_outlined),
  content('المحتوى', Icons.menu_book_outlined);

  const PermissionCategory(this.label, this.icon);

  final String label;
  final IconData icon;
}

extension PermissionX on Permission {
  String get label => switch (this) {
        Permission.manageUsers => 'إدارة المستخدمين',
        Permission.changeRoles => 'تغيير أدوار الحسابات',
        Permission.managePermissions => 'إدارة الصلاحيات والمجموعات',
        Permission.viewAuditLog => 'عرض سجل النشاط',
        Permission.createExam => 'إنشاء الامتحانات',
        Permission.gradeExams => 'تصحيح الامتحانات',
        Permission.viewAllGrades => 'عرض درجات جميع الطلاب',
        Permission.managePayments => 'إدارة المدفوعات والفواتير',
        Permission.publishNews => 'نشر الأخبار والإعلانات',
        Permission.manageTickets => 'إدارة تذاكر الدعم',
        Permission.sendEmails => 'إرسال الإيميلات',
        Permission.uploadMaterials => 'رفع الملازم والكتب',
        Permission.manageMeetings => 'إدارة الميتنجات',
        Permission.manageLectures => 'إدارة المحاضرات المرئية',
        Permission.manageSchedule => 'تعديل الجدول الأسبوعي',
        Permission.viewStudentProgress => 'عرض تطور الطلاب',
        Permission.manageStudentAttendance => 'تسجيل حضور الطلاب',
        Permission.viewAttendance => 'عرض سجلات الحضور',
        Permission.manageEnrollments => 'تسجيل الطلاب في المواد',
        Permission.manageOperations => 'إدارة عمليات المعهد',
        Permission.manageProjects => 'إدارة مشاريع الطلاب',
      };

  String get description => switch (this) {
        Permission.manageUsers => 'إضافة الحسابات وتعديل بياناتها وإيقافها',
        Permission.changeRoles => 'نقل الحساب بين طالب/دكتور/إدارة/مالي/تقني',
        Permission.managePermissions => 'إنشاء مجموعات صلاحيات وتخصيصها للمستخدمين',
        Permission.viewAuditLog => 'مراجعة كل العمليات الحساسة التي تمت في النظام',
        Permission.createExam => 'بناء امتحانات جديدة وربطها بالمواد',
        Permission.gradeExams => 'مراجعة إجابات الطلاب ورصد الدرجات',
        Permission.viewAllGrades => 'الاطلاع على درجات كل الطلاب في كل المواد',
        Permission.managePayments => 'إضافة الفواتير وتحديث حالات السداد',
        Permission.publishNews => 'إضافة الأخبار والإعلانات وحذفها',
        Permission.manageTickets => 'الرد على تذاكر الدعم وتحديث حالتها',
        Permission.sendEmails => 'إرسال رسائل بريدية من قوالب النظام',
        Permission.uploadMaterials => 'رفع الكتب والملازم والملخصات للطلاب',
        Permission.manageMeetings => 'جدولة الميتنجات وإدارتها',
        Permission.manageLectures => 'إضافة محاضرات الفيديو وحذفها',
        Permission.manageSchedule => 'إضافة المحاضرات الأسبوعية وتعديلها وحذفها',
        Permission.viewStudentProgress => 'متابعة تطور الطلاب ودرجاتهم وحضورهم',
        Permission.manageStudentAttendance => 'تسجيل حضور وغياب الطلاب في المواد',
        Permission.viewAttendance => 'عرض سجلات حضور الدكاترة والطلاب',
        Permission.manageEnrollments => 'تسجيل الطلاب في المواد وإلغاء التسجيل',
        Permission.manageOperations => 'إدارة المصروفات والأصول والتوسع والسكن',
        Permission.manageProjects => 'إنشاء مجموعات المشاريع ومتابعة مراحلها',
      };

  PermissionCategory get category => switch (this) {
        Permission.manageUsers ||
        Permission.changeRoles ||
        Permission.managePermissions ||
        Permission.viewAuditLog =>
          PermissionCategory.administration,
        Permission.createExam ||
        Permission.gradeExams ||
        Permission.viewAllGrades ||
        Permission.manageSchedule ||
        Permission.manageMeetings ||
        Permission.manageEnrollments ||
        Permission.manageStudentAttendance =>
          PermissionCategory.academic,
        Permission.viewStudentProgress || Permission.viewAttendance => PermissionCategory.analytics,
        Permission.managePayments || Permission.manageOperations => PermissionCategory.finance,
        Permission.manageTickets || Permission.sendEmails => PermissionCategory.support,
        Permission.publishNews ||
        Permission.uploadMaterials ||
        Permission.manageLectures ||
        Permission.manageProjects =>
          PermissionCategory.content,
      };

  static Permission? parse(String name) {
    for (final permission in Permission.values) {
      if (permission.name == name) return permission;
    }
    return null;
  }
}

class Permissions {
  /// Default capabilities granted by the base role. Administrators always have
  /// every permission; their explicit lists are kept in sync as a convenience.
  static Set<Permission> defaultsForRole(AppRole role) => switch (role) {
        AppRole.student => <Permission>{},
        AppRole.doctor => <Permission>{
            Permission.createExam,
            Permission.gradeExams,
            Permission.uploadMaterials,
            Permission.viewAllGrades,
            Permission.manageMeetings,
            Permission.manageLectures,
            Permission.manageSchedule,
            Permission.viewStudentProgress,
            Permission.manageStudentAttendance,
            Permission.viewAttendance,
            Permission.manageProjects,
          },
        AppRole.admin => Permission.values.toSet(),
        AppRole.finance => <Permission>{
            Permission.managePayments,
            Permission.sendEmails,
            Permission.viewAttendance,
            Permission.manageOperations,
          },
        AppRole.technical => <Permission>{
            Permission.manageUsers,
            Permission.manageTickets,
            Permission.sendEmails,
            Permission.viewAuditLog,
          },
      };

  static bool can(AppUser user, Permission permission) {
    if (user.role == AppRole.admin) return true;
    if (user.deniedPermissions.contains(permission.name)) return false;
    if (user.permissions.contains(permission.name)) return true;
    return defaultsForRole(user.role).contains(permission);
  }

  /// Full effective set for a user after applying defaults, group/direct
  /// grants and explicit denies.
  static Set<Permission> effective(AppUser user) {
    if (user.role == AppRole.admin) return Permission.values.toSet();
    final result = defaultsForRole(user.role);
    for (final name in user.permissions) {
      final permission = PermissionX.parse(name);
      if (permission != null) result.add(permission);
    }
    for (final name in user.deniedPermissions) {
      final permission = PermissionX.parse(name);
      if (permission != null) result.remove(permission);
    }
    return result;
  }

  static List<Permission> grouped(PermissionCategory category) =>
      Permission.values.where((p) => p.category == category).toList();

  /// Union of all permissions in the given group ids. Unknown ids are ignored.
  static Set<Permission> fromGroups(Iterable<PermissionGroup> groups) {
    final result = <Permission>{};
    for (final group in groups) {
      for (final name in group.permissions) {
        final permission = PermissionX.parse(name);
        if (permission != null) result.add(permission);
      }
    }
    return result;
  }

  static List<String> names(Iterable<Permission> permissions) => permissions.map((p) => p.name).toList()..sort();
}
