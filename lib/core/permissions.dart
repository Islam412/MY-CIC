import '../data/models.dart';
import 'enums.dart';

enum Permission {
  manageUsers,
  changeRoles,
  createExam,
  gradeExams,
  managePayments,
  publishNews,
  manageTickets,
  sendEmails,
  uploadMaterials,
  viewAllGrades,
  manageMeetings,
  manageLectures,
  manageSchedule,
}

class Permissions {
  static bool can(AppUser user, Permission permission) {
    return switch (permission) {
      Permission.manageUsers => user.role == AppRole.admin || user.role == AppRole.technical,
      Permission.changeRoles => user.role == AppRole.admin,
      Permission.createExam => user.role == AppRole.doctor,
      Permission.gradeExams => user.role == AppRole.doctor,
      Permission.managePayments => user.role == AppRole.finance || user.role == AppRole.admin,
      Permission.publishNews => user.role == AppRole.admin,
      Permission.manageTickets => user.role == AppRole.technical || user.role == AppRole.admin,
      Permission.sendEmails => const {AppRole.admin, AppRole.finance, AppRole.technical}.contains(user.role),
      Permission.uploadMaterials => user.role == AppRole.doctor,
      Permission.viewAllGrades => user.role == AppRole.doctor || user.role == AppRole.admin,
      Permission.manageMeetings => const {AppRole.doctor, AppRole.admin}.contains(user.role),
      Permission.manageLectures => user.role == AppRole.doctor,
      Permission.manageSchedule => const {AppRole.doctor, AppRole.admin}.contains(user.role),
    };
  }
}
