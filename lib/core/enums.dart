import 'package:flutter/material.dart';

import 'translations.dart';

enum AppRole {
  student('طالب', Icons.school, 'ST'),
  doctor('دكتور', Icons.menu_book, 'DR'),
  admin('إدارة', Icons.admin_panel_settings, 'AD'),
  finance('مالي', Icons.account_balance_wallet, 'FI'),
  technical('تقني', Icons.support_agent, 'TE');

  const AppRole(this.labelAr, this.icon, this.code);

  final String labelAr;
  String get label => tx(labelAr);
  final IconData icon;
  final String code;

  static AppRole fromCode(String code) =>
      AppRole.values.firstWhere((r) => r.code == code, orElse: () => AppRole.student);
}

enum Branch {
  zayed('الشيخ زايد'),
  tagamo3('التجمع الخامس'),
  both('الفرعان');

  const Branch(this.labelAr);
  final String labelAr;
  String get label => tx(labelAr);
}

enum PaymentStatus { paid, pending, overdue }

enum ExamStatus { draft, published, closed }

enum SubmissionStatus { submitted, graded, late }

enum TicketStatus { open, inProgress, resolved }

enum NewsCategory { academic, events, admissions, finance }

enum StudyMaterialType { pdf, video, notes, link, practical, book, handout, summary }

enum ProjectStatus { planning, active, review, done }

extension ProjectStatusX on ProjectStatus {
  String get label => tx(switch (this) {
        ProjectStatus.planning => 'تخطيط',
        ProjectStatus.active => 'قيد التنفيذ',
        ProjectStatus.review => 'تحت المراجعة',
        ProjectStatus.done => 'مكتمل',
      });
}

enum MilestoneStatus { pending, inProgress, submitted, reviewed }

extension MilestoneStatusX on MilestoneStatus {
  String get label => tx(switch (this) {
        MilestoneStatus.pending => 'لم يبدأ',
        MilestoneStatus.inProgress => 'قيد التنفيذ',
        MilestoneStatus.submitted => 'تم التسليم',
        MilestoneStatus.reviewed => 'تمت المراجعة',
      });
}

enum AssetStatus { available, low, needed, ordered, maintenance }

extension AssetStatusX on AssetStatus {
  String get label => tx(switch (this) {
        AssetStatus.available => 'متوفر',
        AssetStatus.low => 'منخفض',
        AssetStatus.needed => 'مطلوب',
        AssetStatus.ordered => 'تم الطلب',
        AssetStatus.maintenance => 'تحت الصيانة',
      });
}

enum AttendanceStatus { present, late, absent, leave }

extension AttendanceStatusX on AttendanceStatus {
  String get label => tx(switch (this) {
        AttendanceStatus.present => 'حاضر',
        AttendanceStatus.late => 'متأخر عن الحضور',
        AttendanceStatus.absent => 'غائب',
        AttendanceStatus.leave => 'إجازة',
      });
}

enum PlanStatus { planning, active, done }

extension PlanStatusX on PlanStatus {
  String get label => tx(switch (this) {
        PlanStatus.planning => 'تخطيط',
        PlanStatus.active => 'قيد التنفيذ',
        PlanStatus.done => 'مكتمل',
      });
}

enum HousingStatus { confirmed, pending, issue }

extension HousingStatusX on HousingStatus {
  String get label => tx(switch (this) {
        HousingStatus.confirmed => 'مؤكد',
        HousingStatus.pending => 'قيد الانتظار',
        HousingStatus.issue => 'يحتاج مراجعة',
      });
}

enum AiMode { local, gemini, online }

extension PaymentStatusX on PaymentStatus {
  String get label => tx(switch (this) {
        PaymentStatus.paid => 'مدفوع',
        PaymentStatus.pending => 'قيد الانتظار',
        PaymentStatus.overdue => 'متأخر',
      });
}

extension ExamStatusX on ExamStatus {
  String get label => tx(switch (this) {
        ExamStatus.draft => 'مسودة',
        ExamStatus.published => 'منشور',
        ExamStatus.closed => 'مغلق',
      });
}

extension TicketStatusX on TicketStatus {
  String get label => tx(switch (this) {
        TicketStatus.open => 'مفتوح',
        TicketStatus.inProgress => 'قيد المعالجة',
        TicketStatus.resolved => 'محلول',
      });
}

extension NewsCategoryX on NewsCategory {
  String get label => tx(switch (this) {
        NewsCategory.academic => 'أكاديمي',
        NewsCategory.events => 'فعاليات',
        NewsCategory.admissions => 'قبول',
        NewsCategory.finance => 'مالي',
      });
}

extension StudyMaterialTypeX on StudyMaterialType {
  String get label => tx(switch (this) {
        StudyMaterialType.pdf => 'PDF',
        StudyMaterialType.video => 'فيديو',
        StudyMaterialType.notes => 'ملاحظات',
        StudyMaterialType.link => 'رابط',
        StudyMaterialType.practical => 'عملي',
        StudyMaterialType.book => 'كتاب جامعي',
        StudyMaterialType.handout => 'ملزمة',
        StudyMaterialType.summary => 'ملخص دكتور',
      });
  IconData get icon => switch (this) {
        StudyMaterialType.pdf => Icons.picture_as_pdf,
        StudyMaterialType.video => Icons.play_circle_outline,
        StudyMaterialType.notes => Icons.sticky_note_2_outlined,
        StudyMaterialType.link => Icons.link,
        StudyMaterialType.practical => Icons.science_outlined,
        StudyMaterialType.book => Icons.menu_book,
        StudyMaterialType.handout => Icons.auto_stories_outlined,
        StudyMaterialType.summary => Icons.summarize_outlined,
      };
}
