import 'package:flutter/material.dart';

import '../core/locale_controller.dart';
import '../core/translations.dart';

import '../core/enums.dart';

DateTime _date(dynamic v) => DateTime.tryParse(v?.toString() ?? '') ?? DateTime.now();

List<String> _strings(dynamic value) {
  if (value is! List) return const [];
  return value.map((e) => e?.toString() ?? '').where((e) => e.trim().isNotEmpty).toList();
}

class AppUser {
  final String id;
  final String name;
  final String nameEn;
  final String email;
  final String phone;
  final AppRole role;
  final Branch branch;
  final String department;
  final String? studentCode;
  final String? academicNumber;
  final String? academicNumberSeal;
  final String? jobTitle;
  final String? avatarBase64;
  final String? cardFrontBase64;
  final String? cardBackBase64;
  final bool active;
  final DateTime joinedAt;

  /// Authentication (local-first, salted SHA-256). Empty for legacy records
  /// until they are migrated on first launch.
  final String? passwordHash;
  final String? passwordSalt;
  final DateTime? passwordUpdatedAt;
  final bool mustChangePassword;

  /// Permission groups assigned by an administrator.
  final List<String> permissionGroupIds;

  /// Effective extra permissions (group union + direct grants). Kept in sync
  /// by [AppController] so permission checks stay synchronous everywhere.
  final List<String> permissions;

  /// Permissions explicitly granted to this user (not inherited from a group).
  final List<String> directPermissions;

  /// Permissions explicitly denied to this user even if their role/group grants
  /// them.
  final List<String> deniedPermissions;

  /// System tables/modules explicitly selected by an administrator for this
  /// account. Empty keeps the default modules of the user's role.
  final List<String> tableIds;

  /// Effective table/module ids after combining role defaults, permission
  /// groups and direct selections. Kept in sync by [AppController].
  final List<String> tables;

  const AppUser({
    required this.id,
    required this.name,
    this.nameEn = '',
    required this.email,
    required this.phone,
    required this.role,
    required this.branch,
    required this.department,
    this.studentCode,
    this.academicNumber,
    this.academicNumberSeal,
    this.jobTitle,
    this.avatarBase64,
    this.cardFrontBase64,
    this.cardBackBase64,
    this.active = true,
    required this.joinedAt,
    this.passwordHash,
    this.passwordSalt,
    this.passwordUpdatedAt,
    this.mustChangePassword = false,
    this.permissionGroupIds = const [],
    this.permissions = const [],
    this.directPermissions = const [],
    this.deniedPermissions = const [],
    this.tableIds = const [],
    this.tables = const [],
  });

  static String academicSeal(String id, String number) {
    var hash = 0x811c9dc5;
    for (final codeUnit in 'MyCIC|$id|$number'.codeUnits) {
      hash ^= codeUnit;
      hash = (hash * 0x01000193) & 0xffffffff;
    }
    return hash.toRadixString(16).padLeft(8, '0');
  }

  static String fallbackAcademicNumber(AppRole role, String id, String? studentCode) {
    final code = studentCode?.trim();
    if (code != null && code.isNotEmpty) return code;
    return role == AppRole.student ? 'CI-ST-$id' : 'CI-${role.code}-$id';
  }

  String get initials {
    final english = appLocale.value.languageCode == 'en' && nameEn.trim().isNotEmpty;
    final source = english ? nameEn : name;
    return source
        .trim()
        .split(RegExp(r'\s+'))
        .take(2)
        .map((p) => p.isNotEmpty ? p[0] : '')
        .join();
  }

  String localizedName(String languageCode) {
    if (languageCode == 'en') return nameEn.trim().isEmpty ? name : nameEn;
    return name.trim().isEmpty ? nameEn : name;
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'nameEn': nameEn,
        'email': email,
        'phone': phone,
        'role': role.code,
        'branch': branch.name,
        'department': department,
        'studentCode': studentCode,
        'academicNumber': academicNumber,
        'academicNumberSeal': academicNumberSeal,
        'jobTitle': jobTitle,
        'avatarBase64': avatarBase64,
        'cardFrontBase64': cardFrontBase64,
        'cardBackBase64': cardBackBase64,
        'active': active,
        'joinedAt': joinedAt.toIso8601String(),
        'passwordHash': passwordHash,
        'passwordSalt': passwordSalt,
        'passwordUpdatedAt': passwordUpdatedAt?.toIso8601String(),
        'mustChangePassword': mustChangePassword,
        'permissionGroupIds': permissionGroupIds,
        'permissions': permissions,
        'directPermissions': directPermissions,
        'deniedPermissions': deniedPermissions,
        'tableIds': tableIds,
        'tables': tables,
      };

  factory AppUser.fromJson(Map<String, dynamic> j) {
    final role = AppRole.fromCode(j['role'] ?? 'student');
    final id = (j['id'] ?? '').toString();
    final storedStudentCode = j['studentCode']?.toString();
    final studentCode = storedStudentCode == null || storedStudentCode.isEmpty ? null : storedStudentCode;
    final storedAcademic = j['academicNumber']?.toString();
    final storedSeal = j['academicNumberSeal']?.toString();
    final fallback = fallbackAcademicNumber(role, id, studentCode);
    final sealMatches = storedSeal == null || storedSeal == academicSeal(id, storedAcademic ?? '');
    final academicNumber = storedAcademic == null || storedAcademic.isEmpty || !sealMatches ? fallback : storedAcademic;
    return AppUser(
      id: id,
      name: j['name'] ?? '',
      nameEn: j['nameEn'] ?? j['name'] ?? '',
      email: j['email'] ?? '',
      phone: j['phone'] ?? '',
      role: role,
      branch: Branch.values.firstWhere(
        (b) => b.name == j['branch'],
        orElse: () => Branch.zayed,
      ),
      department: j['department'] ?? '',
      studentCode: studentCode,
      academicNumber: academicNumber,
      academicNumberSeal: academicSeal(id, academicNumber),
      jobTitle: j['jobTitle'],
      avatarBase64: j['avatarBase64'],
      cardFrontBase64: j['cardFrontBase64'],
      cardBackBase64: j['cardBackBase64'],
      active: j['active'] ?? true,
      joinedAt: _date(j['joinedAt']),
      passwordHash: j['passwordHash']?.toString(),
      passwordSalt: j['passwordSalt']?.toString(),
      passwordUpdatedAt: j['passwordUpdatedAt'] == null ? null : _date(j['passwordUpdatedAt']),
      mustChangePassword: j['mustChangePassword'] ?? false,
      permissionGroupIds: _strings(j['permissionGroupIds']),
      permissions: _strings(j['permissions']),
      directPermissions: _strings(j['directPermissions']),
      deniedPermissions: _strings(j['deniedPermissions']),
      tableIds: _strings(j['tableIds']),
      tables: _strings(j['tables']),
    );
  }

  AppUser copyWith({
    bool? active,
    String? phone,
    String? name,
    String? nameEn,
    String? email,
    String? studentCode,
    String? academicNumber,
    String? academicNumberSeal,
    String? department,
    AppRole? role,
    Branch? branch,
    String? jobTitle,
    String? avatarBase64,
    String? cardFrontBase64,
    String? cardBackBase64,
    String? passwordHash,
    String? passwordSalt,
    DateTime? passwordUpdatedAt,
    bool? mustChangePassword,
    List<String>? permissionGroupIds,
    List<String>? permissions,
    List<String>? directPermissions,
    List<String>? deniedPermissions,
    List<String>? tableIds,
    List<String>? tables,
  }) =>
      AppUser(
        id: id,
        name: name ?? this.name,
        nameEn: nameEn ?? this.nameEn,
        email: email ?? this.email,
        phone: phone ?? this.phone,
        role: role ?? this.role,
        branch: branch ?? this.branch,
        department: department ?? this.department,
        studentCode: studentCode ?? this.studentCode,
        academicNumber: academicNumber ?? this.academicNumber,
        academicNumberSeal: academicNumberSeal ?? this.academicNumberSeal,
        jobTitle: jobTitle ?? this.jobTitle,
        avatarBase64: avatarBase64 ?? this.avatarBase64,
        cardFrontBase64: cardFrontBase64 ?? this.cardFrontBase64,
        cardBackBase64: cardBackBase64 ?? this.cardBackBase64,
        active: active ?? this.active,
        joinedAt: joinedAt,
        passwordHash: passwordHash ?? this.passwordHash,
        passwordSalt: passwordSalt ?? this.passwordSalt,
        passwordUpdatedAt: passwordUpdatedAt ?? this.passwordUpdatedAt,
        mustChangePassword: mustChangePassword ?? this.mustChangePassword,
        permissionGroupIds: permissionGroupIds ?? this.permissionGroupIds,
        permissions: permissions ?? this.permissions,
        directPermissions: directPermissions ?? this.directPermissions,
        deniedPermissions: deniedPermissions ?? this.deniedPermissions,
        tableIds: tableIds ?? this.tableIds,
        tables: tables ?? this.tables,
      );
}

class Course {
  final String id;
  final String code;
  final String name;
  final String doctorId;
  final Branch branch;
  final String term;
  final int credits;
  final ColorSeed color;

  const Course({
    required this.id,
    required this.code,
    required this.name,
    required this.doctorId,
    required this.branch,
    required this.term,
    required this.credits,
    required this.color,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'code': code,
        'name': name,
        'doctorId': doctorId,
        'branch': branch.name,
        'term': term,
        'credits': credits,
        'color': color.name,
      };

  factory Course.fromJson(Map<String, dynamic> j) => Course(
        id: j['id'] ?? '',
        code: j['code'] ?? '',
        name: j['name'] ?? '',
        doctorId: j['doctorId'] ?? '',
        branch: Branch.values.firstWhere((b) => b.name == j['branch'], orElse: () => Branch.zayed),
        term: j['term'] ?? '',
        credits: j['credits'] ?? 3,
        color: ColorSeed.values.firstWhere((c) => c.name == j['color'], orElse: () => ColorSeed.blue),
      );
}

enum ColorSeed { blue, purple, teal, orange, green, red }

enum LectureType { lecture, lab, tutorial }

extension LectureTypeLabel on LectureType {
  String get label => tx(switch (this) {
        LectureType.lecture => 'محاضرة',
        LectureType.lab => 'لاب',
        LectureType.tutorial => 'تيتوريال',
      });
}

class ScheduleItem {
  final String id;
  final String courseId;
  final int weekday;
  final TimeOfDay start;
  final TimeOfDay end;
  final String room;
  final Branch branch;
  final LectureType type;

  const ScheduleItem({
    required this.id,
    required this.courseId,
    required this.weekday,
    required this.start,
    required this.end,
    required this.room,
    required this.branch,
    this.type = LectureType.lecture,
  });

  String get dayLabel => const ['السبت', 'الأحد', 'الإثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة'][weekday];

  Map<String, dynamic> toJson() => {
        'id': id,
        'courseId': courseId,
        'weekday': weekday,
        'start': '${start.hour}:${start.minute}',
        'end': '${end.hour}:${end.minute}',
        'room': room,
        'branch': branch.name,
        'type': type.name,
      };

  factory ScheduleItem.fromJson(Map<String, dynamic> j) {
    TimeOfDay parse(String key) {
      final parts = (j[key] ?? '09:00').toString().split(':');
      return TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
    }

    return ScheduleItem(
      id: j['id'] ?? '',
      courseId: j['courseId'] ?? '',
      weekday: j['weekday'] ?? 0,
      start: parse('start'),
      end: parse('end'),
      room: j['room'] ?? '',
      branch: Branch.values.firstWhere((b) => b.name == j['branch'], orElse: () => Branch.zayed),
      type: LectureType.values.firstWhere((t) => t.name == j['type'], orElse: () => LectureType.lecture),
    );
  }
}

class StudyMaterial {
  final String id;
  final String courseId;
  final String title;
  final String description;
  final StudyMaterialType type;
  final String uploadedBy;
  final DateTime uploadedAt;
  final String size;
  final String? fileName;
  final String? fileBase64;

  const StudyMaterial({
    required this.id,
    required this.courseId,
    required this.title,
    required this.description,
    required this.type,
    required this.uploadedBy,
    required this.uploadedAt,
    required this.size,
    this.fileName,
    this.fileBase64,
  });

  bool get hasFile => (fileBase64 ?? '').isNotEmpty;

  Map<String, dynamic> toJson() => {
        'id': id,
        'courseId': courseId,
        'title': title,
        'description': description,
        'type': type.name,
        'uploadedBy': uploadedBy,
        'uploadedAt': uploadedAt.toIso8601String(),
        'size': size,
        'fileName': fileName,
        'fileBase64': fileBase64,
      };

  factory StudyMaterial.fromJson(Map<String, dynamic> j) => StudyMaterial(
        id: j['id'] ?? '',
        courseId: j['courseId'] ?? '',
        title: j['title'] ?? '',
        description: j['description'] ?? '',
        type: StudyMaterialType.values.firstWhere((t) => t.name == j['type'], orElse: () => StudyMaterialType.pdf),
        uploadedBy: j['uploadedBy'] ?? '',
        uploadedAt: _date(j['uploadedAt']),
        size: j['size'] ?? '',
        fileName: j['fileName'],
        fileBase64: j['fileBase64'],
      );
}

class ExamQuestion {
  final String id;
  final String text;
  final String type;
  final List<String> options;
  final String correctAnswer;
  final double marks;

  const ExamQuestion({
    required this.id,
    required this.text,
    required this.type,
    required this.options,
    required this.correctAnswer,
    required this.marks,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'text': text,
        'type': type,
        'options': options,
        'correctAnswer': correctAnswer,
        'marks': marks,
      };

  factory ExamQuestion.fromJson(Map<String, dynamic> j) => ExamQuestion(
        id: j['id'] ?? '',
        text: j['text'] ?? '',
        type: j['type'] ?? 'mcq',
        options: List<String>.from(j['options'] ?? []),
        correctAnswer: j['correctAnswer'] ?? '',
        marks: (j['marks'] ?? 1).toDouble(),
      );
}

class Exam {
  final String id;
  final String courseId;
  final String title;
  final DateTime date;
  final int durationMinutes;
  final double totalMarks;
  final ExamStatus status;
  final List<ExamQuestion> questions;
  final String createdBy;

  const Exam({
    required this.id,
    required this.courseId,
    required this.title,
    required this.date,
    required this.durationMinutes,
    required this.totalMarks,
    required this.status,
    required this.questions,
    required this.createdBy,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'courseId': courseId,
        'title': title,
        'date': date.toIso8601String(),
        'durationMinutes': durationMinutes,
        'totalMarks': totalMarks,
        'status': status.name,
        'questions': questions.map((q) => q.toJson()).toList(),
        'createdBy': createdBy,
      };

  factory Exam.fromJson(Map<String, dynamic> j) => Exam(
        id: j['id'] ?? '',
        courseId: j['courseId'] ?? '',
        title: j['title'] ?? '',
        date: _date(j['date']),
        durationMinutes: j['durationMinutes'] ?? 60,
        totalMarks: (j['totalMarks'] ?? 100).toDouble(),
        status: ExamStatus.values.firstWhere((s) => s.name == j['status'], orElse: () => ExamStatus.draft),
        questions: (j['questions'] as List? ?? [])
            .map((e) => ExamQuestion.fromJson(Map<String, dynamic>.from(e)))
            .toList(),
        createdBy: j['createdBy'] ?? '',
      );

  Exam copyWith({ExamStatus? status, String? title, DateTime? date}) => Exam(
        id: id,
        courseId: courseId,
        title: title ?? this.title,
        date: date ?? this.date,
        durationMinutes: durationMinutes,
        totalMarks: totalMarks,
        status: status ?? this.status,
        questions: questions,
        createdBy: createdBy,
      );
}

class ExamSubmission {
  final String id;
  final String examId;
  final String studentId;
  final Map<String, String> answers;
  final DateTime submittedAt;
  final double? grade;
  final String feedback;
  final SubmissionStatus status;
  final double? autoGrade;
  final bool needsManualReview;

  const ExamSubmission({
    required this.id,
    required this.examId,
    required this.studentId,
    required this.answers,
    required this.submittedAt,
    this.grade,
    this.feedback = '',
    required this.status,
    this.autoGrade,
    this.needsManualReview = false,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'examId': examId,
        'studentId': studentId,
        'answers': answers,
        'submittedAt': submittedAt.toIso8601String(),
        'grade': grade,
        'feedback': feedback,
        'status': status.name,
        'autoGrade': autoGrade,
        'needsManualReview': needsManualReview,
      };

  factory ExamSubmission.fromJson(Map<String, dynamic> j) => ExamSubmission(
        id: j['id'] ?? '',
        examId: j['examId'] ?? '',
        studentId: j['studentId'] ?? '',
        answers: Map<String, String>.from(j['answers'] ?? {}),
        submittedAt: _date(j['submittedAt']),
        grade: j['grade']?.toDouble(),
        feedback: j['feedback'] ?? '',
        autoGrade: j['autoGrade']?.toDouble(),
        needsManualReview: j['needsManualReview'] ?? false,
        status: SubmissionStatus.values.firstWhere(
          (s) => s.name == j['status'],
          orElse: () => SubmissionStatus.submitted,
        ),
      );

  ExamSubmission copyWith({double? grade, String? feedback, SubmissionStatus? status, double? autoGrade, bool? needsManualReview}) => ExamSubmission(
        id: id,
        examId: examId,
        studentId: studentId,
        answers: answers,
        submittedAt: submittedAt,
        grade: grade ?? this.grade,
        feedback: feedback ?? this.feedback,
        status: status ?? this.status,
        autoGrade: autoGrade ?? this.autoGrade,
        needsManualReview: needsManualReview ?? this.needsManualReview,
      );
}

class Grade {
  final String id;
  final String studentId;
  final String courseId;
  final String examId;
  final double value;
  final double max;
  final String term;
  final String remark;

  const Grade({
    required this.id,
    required this.studentId,
    required this.courseId,
    required this.examId,
    required this.value,
    required this.max,
    required this.term,
    this.remark = '',
  });

  double get percent => max == 0 ? 0 : (value / max) * 100;

  Map<String, dynamic> toJson() => {
        'id': id,
        'studentId': studentId,
        'courseId': courseId,
        'examId': examId,
        'value': value,
        'max': max,
        'term': term,
        'remark': remark,
      };

  factory Grade.fromJson(Map<String, dynamic> j) => Grade(
        id: j['id'] ?? '',
        studentId: j['studentId'] ?? '',
        courseId: j['courseId'] ?? '',
        examId: j['examId'] ?? '',
        value: (j['value'] ?? 0).toDouble(),
        max: (j['max'] ?? 100).toDouble(),
        term: j['term'] ?? '',
        remark: j['remark'] ?? '',
      );
}

class Payment {
  final String id;
  final String studentId;
  final String invoiceNo;
  final String description;
  final double amount;
  final DateTime dueDate;
  final DateTime? paidDate;
  final PaymentStatus status;
  final String method;

  const Payment({
    required this.id,
    required this.studentId,
    required this.invoiceNo,
    required this.description,
    required this.amount,
    required this.dueDate,
    this.paidDate,
    required this.status,
    required this.method,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'studentId': studentId,
        'invoiceNo': invoiceNo,
        'description': description,
        'amount': amount,
        'dueDate': dueDate.toIso8601String(),
        'paidDate': paidDate?.toIso8601String(),
        'status': status.name,
        'method': method,
      };

  factory Payment.fromJson(Map<String, dynamic> j) => Payment(
        id: j['id'] ?? '',
        studentId: j['studentId'] ?? '',
        invoiceNo: j['invoiceNo'] ?? '',
        description: j['description'] ?? '',
        amount: (j['amount'] ?? 0).toDouble(),
        dueDate: _date(j['dueDate']),
        paidDate: j['paidDate'] == null ? null : _date(j['paidDate']),
        status: PaymentStatus.values.firstWhere((s) => s.name == j['status'], orElse: () => PaymentStatus.pending),
        method: j['method'] ?? '',
      );

  Payment copyWith({PaymentStatus? status, DateTime? paidDate, String? method}) => Payment(
        id: id,
        studentId: studentId,
        invoiceNo: invoiceNo,
        description: description,
        amount: amount,
        dueDate: dueDate,
        paidDate: paidDate ?? this.paidDate,
        status: status ?? this.status,
        method: method ?? this.method,
      );
}

class NewsItem {
  final String id;
  final String title;
  final String body;
  final NewsCategory category;
  final DateTime date;
  final String authorId;
  final Branch? branch;
  final bool pinned;

  const NewsItem({
    required this.id,
    required this.title,
    required this.body,
    required this.category,
    required this.date,
    required this.authorId,
    this.branch,
    this.pinned = false,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'body': body,
        'category': category.name,
        'date': date.toIso8601String(),
        'authorId': authorId,
        'branch': branch?.name,
        'pinned': pinned,
      };

  factory NewsItem.fromJson(Map<String, dynamic> j) => NewsItem(
        id: j['id'] ?? '',
        title: j['title'] ?? '',
        body: j['body'] ?? '',
        category: NewsCategory.values.firstWhere(
          (c) => c.name == j['category'],
          orElse: () => NewsCategory.academic,
        ),
        date: _date(j['date']),
        authorId: j['authorId'] ?? '',
        branch: j['branch'] == null
            ? null
            : Branch.values.firstWhere((b) => b.name == j['branch'], orElse: () => Branch.both),
        pinned: j['pinned'] ?? false,
      );
}

class SupportTicket {
  final String id;
  final String subject;
  final String body;
  final String createdBy;
  final String category;
  final TicketStatus status;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final List<String> messages;

  const SupportTicket({
    required this.id,
    required this.subject,
    required this.body,
    required this.createdBy,
    required this.category,
    required this.status,
    required this.createdAt,
    this.updatedAt,
    this.messages = const [],
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'subject': subject,
        'body': body,
        'createdBy': createdBy,
        'category': category,
        'status': status.name,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt?.toIso8601String(),
        'messages': messages,
      };

  factory SupportTicket.fromJson(Map<String, dynamic> j) => SupportTicket(
        id: j['id'] ?? '',
        subject: j['subject'] ?? '',
        body: j['body'] ?? '',
        createdBy: j['createdBy'] ?? '',
        category: j['category'] ?? '',
        status: TicketStatus.values.firstWhere((s) => s.name == j['status'], orElse: () => TicketStatus.open),
        createdAt: _date(j['createdAt']),
        updatedAt: j['updatedAt'] == null ? null : _date(j['updatedAt']),
        messages: List<String>.from(j['messages'] ?? []),
      );

  SupportTicket copyWith({TicketStatus? status, List<String>? messages}) => SupportTicket(
        id: id,
        subject: subject,
        body: body,
        createdBy: createdBy,
        category: category,
        status: status ?? this.status,
        createdAt: createdAt,
        updatedAt: DateTime.now(),
        messages: messages ?? this.messages,
      );
}

class EmailTemplate {
  final String id;
  final String name;
  final String subject;
  final String body;
  final String category;

  const EmailTemplate({
    required this.id,
    required this.name,
    required this.subject,
    required this.body,
    required this.category,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'subject': subject,
        'body': body,
        'category': category,
      };

  factory EmailTemplate.fromJson(Map<String, dynamic> j) => EmailTemplate(
        id: j['id'] ?? '',
        name: j['name'] ?? '',
        subject: j['subject'] ?? '',
        body: j['body'] ?? '',
        category: j['category'] ?? '',
      );
}

class SentEmail {
  final String id;
  final String to;
  final String subject;
  final String body;
  final DateTime sentAt;
  final String sentBy;

  const SentEmail({
    required this.id,
    required this.to,
    required this.subject,
    required this.body,
    required this.sentAt,
    required this.sentBy,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'to': to,
        'subject': subject,
        'body': body,
        'sentAt': sentAt.toIso8601String(),
        'sentBy': sentBy,
      };

  factory SentEmail.fromJson(Map<String, dynamic> j) => SentEmail(
        id: j['id'] ?? '',
        to: j['to'] ?? '',
        subject: j['subject'] ?? '',
        body: j['body'] ?? '',
        sentAt: _date(j['sentAt']),
        sentBy: j['sentBy'] ?? '',
      );
}

enum AiAttachmentKind { image, video, file }

class AiAttachment {
  final String id;
  final String name;
  final String path;
  final String mimeType;
  final AiAttachmentKind kind;

  const AiAttachment({
    required this.id,
    required this.name,
    required this.path,
    required this.mimeType,
    required this.kind,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'path': path,
        'mimeType': mimeType,
        'kind': kind.name,
      };

  factory AiAttachment.fromJson(Map<String, dynamic> j) => AiAttachment(
        id: j['id'] ?? '',
        name: j['name'] ?? 'مرفق',
        path: j['path'] ?? '',
        mimeType: j['mimeType'] ?? 'application/octet-stream',
        kind: AiAttachmentKind.values.firstWhere((k) => k.name == j['kind'], orElse: () => AiAttachmentKind.file),
      );
}

class AiChatMessage {
  final String id;
  final String text;
  final bool isUser;
  final DateTime at;
  final AiMode mode;
  final List<AiAttachment> attachments;

  const AiChatMessage({
    required this.id,
    required this.text,
    required this.isUser,
    required this.at,
    required this.mode,
    this.attachments = const [],
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'text': text,
        'isUser': isUser,
        'at': at.toIso8601String(),
        'mode': mode.name,
        'attachments': attachments.map((a) => a.toJson()).toList(),
      };

  factory AiChatMessage.fromJson(Map<String, dynamic> j) => AiChatMessage(
        id: j['id'] ?? '',
        text: j['text'] ?? '',
        isUser: j['isUser'] ?? false,
        at: _date(j['at']),
        mode: AiMode.values.firstWhere((m) => m.name == j['mode'], orElse: () => AiMode.local),
        attachments: (j['attachments'] as List<dynamic>? ?? [])
            .whereType<Map<String, dynamic>>()
            .map(AiAttachment.fromJson)
            .toList(),
      );
}


enum AppNotificationType { academic, finance, ticket, system, user }

extension AppNotificationTypeX on AppNotificationType {
  String get label => tx(switch (this) {
        AppNotificationType.academic => 'أكاديمي',
        AppNotificationType.finance => 'مالي',
        AppNotificationType.ticket => 'دعم',
        AppNotificationType.system => 'نظام',
        AppNotificationType.user => 'مستخدمون',
      });
}

class AppNotification {
  final String id;
  final String title;
  final String body;
  final AppNotificationType type;
  final DateTime createdAt;
  final bool isRead;
  final String? targetUserId;
  final AppRole? targetRole;

  /// In-app page opened when the notification is tapped (for example `/exams`).
  final String? route;

  /// Per-user read receipts so role-targeted notifications can be marked read
  /// independently by each account.
  final List<String> readBy;

  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.type,
    required this.createdAt,
    this.isRead = false,
    this.targetUserId,
    this.targetRole,
    this.route,
    this.readBy = const [],
  });

  bool isReadBy(String? userId) => isRead || (userId != null && readBy.contains(userId));

  AppNotification markRead(String? userId) {
    if (userId == null) return copyWith(isRead: true);
    if (readBy.contains(userId)) return this;
    return copyWith(readBy: [...readBy, userId]..sort());
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'body': body,
        'type': type.name,
        'createdAt': createdAt.toIso8601String(),
        'isRead': isRead,
        'targetUserId': targetUserId,
        'targetRole': targetRole?.code,
        'route': route,
        'readBy': readBy,
      };

  factory AppNotification.fromJson(Map<String, dynamic> j) => AppNotification(
        id: j['id'] ?? '',
        title: j['title'] ?? '',
        body: j['body'] ?? '',
        type: AppNotificationType.values.firstWhere(
          (t) => t.name == j['type'],
          orElse: () => AppNotificationType.system,
        ),
        createdAt: _date(j['createdAt']),
        isRead: j['isRead'] ?? false,
        targetUserId: j['targetUserId'],
        targetRole: j['targetRole'] == null ? null : AppRole.fromCode(j['targetRole']),
        route: j['route'],
        readBy: _strings(j['readBy']),
      );

  AppNotification copyWith({bool? isRead, String? route, List<String>? readBy}) => AppNotification(
        id: id,
        title: title,
        body: body,
        type: type,
        createdAt: createdAt,
        isRead: isRead ?? this.isRead,
        targetUserId: targetUserId,
        targetRole: targetRole,
        route: route ?? this.route,
        readBy: readBy ?? this.readBy,
      );
}

enum MeetingState { scheduled, live, ended }

extension MeetingStateX on MeetingState {
  String get label => tx(switch (this) {
        MeetingState.scheduled => 'قادمة',
        MeetingState.live => 'جارية الآن',
        MeetingState.ended => 'منتهية',
      });
}

class Meeting {
  final String id;
  final String title;
  final String courseId;
  final String doctorId;
  final Branch branch;
  final String room;
  final DateTime startsAt;
  final int durationMinutes;
  final MeetingState state;

  const Meeting({
    required this.id,
    required this.title,
    required this.courseId,
    required this.doctorId,
    required this.branch,
    required this.room,
    required this.startsAt,
    this.durationMinutes = 60,
    this.state = MeetingState.scheduled,
  });

  String get joinUrl => 'https://meet.jit.si/${Uri.encodeComponent(room)}';

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'courseId': courseId,
        'doctorId': doctorId,
        'branch': branch.name,
        'room': room,
        'startsAt': startsAt.toIso8601String(),
        'durationMinutes': durationMinutes,
        'state': state.name,
      };

  factory Meeting.fromJson(Map<String, dynamic> j) => Meeting(
        id: j['id'] ?? '',
        title: j['title'] ?? '',
        courseId: j['courseId'] ?? '',
        doctorId: j['doctorId'] ?? '',
        branch: Branch.values.firstWhere((b) => b.name == j['branch'], orElse: () => Branch.zayed),
        room: j['room'] ?? 'CanadianInstitute-${j['id'] ?? ''}',
        startsAt: _date(j['startsAt']),
        durationMinutes: j['durationMinutes'] ?? 60,
        state: MeetingState.values.firstWhere((s) => s.name == j['state'], orElse: () => MeetingState.scheduled),
      );

  Meeting copyWith({MeetingState? state, String? title, DateTime? startsAt}) => Meeting(
        id: id,
        title: title ?? this.title,
        courseId: courseId,
        doctorId: doctorId,
        branch: branch,
        room: room,
        startsAt: startsAt ?? this.startsAt,
        durationMinutes: durationMinutes,
        state: state ?? this.state,
      );
}

class LectureVideo {
  final String id;
  final String courseId;
  final String title;
  final String description;
  final String videoUrl;
  final String uploadedBy;
  final DateTime uploadedAt;
  final int durationSeconds;

  const LectureVideo({
    required this.id,
    required this.courseId,
    required this.title,
    required this.description,
    required this.videoUrl,
    required this.uploadedBy,
    required this.uploadedAt,
    this.durationSeconds = 0,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'courseId': courseId,
        'title': title,
        'description': description,
        'videoUrl': videoUrl,
        'uploadedBy': uploadedBy,
        'uploadedAt': uploadedAt.toIso8601String(),
        'durationSeconds': durationSeconds,
      };

  factory LectureVideo.fromJson(Map<String, dynamic> j) => LectureVideo(
        id: j['id'] ?? '',
        courseId: j['courseId'] ?? '',
        title: j['title'] ?? '',
        description: j['description'] ?? '',
        videoUrl: j['videoUrl'] ?? '',
        uploadedBy: j['uploadedBy'] ?? '',
        uploadedAt: _date(j['uploadedAt']),
        durationSeconds: j['durationSeconds'] ?? 0,
      );
}

class VideoProgress {
  final String id;
  final String videoId;
  final String studentId;
  final int watchedSeconds;
  final int lastPositionSeconds;
  final bool completed;
  final DateTime updatedAt;
  final List<List<int>> ranges;
  final int actualSeconds;

  const VideoProgress({
    required this.id,
    required this.videoId,
    required this.studentId,
    required this.watchedSeconds,
    required this.lastPositionSeconds,
    this.completed = false,
    required this.updatedAt,
    this.ranges = const [],
    this.actualSeconds = 0,
  });

  int coveredSeconds(int duration) {
    if (ranges.isEmpty) return watchedSeconds;
    return _mergedWatchSeconds(ranges, duration);
  }

  double percent(LectureVideo video) {
    if (video.durationSeconds <= 0) return 0;
    return (coveredSeconds(video.durationSeconds) / video.durationSeconds).clamp(0, 1).toDouble();
  }

  String get watchedLabel => _label(watchedSeconds);

  String get actualLabel => _label(actualSeconds);

  Map<String, dynamic> toJson() => {
        'id': id,
        'videoId': videoId,
        'studentId': studentId,
        'watchedSeconds': watchedSeconds,
        'lastPositionSeconds': lastPositionSeconds,
        'completed': completed,
        'updatedAt': updatedAt.toIso8601String(),
        'ranges': ranges,
        'actualSeconds': actualSeconds,
      };

  factory VideoProgress.fromJson(Map<String, dynamic> j) => VideoProgress(
        id: j['id'] ?? '',
        videoId: j['videoId'] ?? '',
        studentId: j['studentId'] ?? '',
        watchedSeconds: j['watchedSeconds'] ?? 0,
        lastPositionSeconds: j['lastPositionSeconds'] ?? 0,
        completed: j['completed'] ?? false,
        updatedAt: _date(j['updatedAt']),
        ranges: (j['ranges'] as List? ?? [])
            .map((e) => List<int>.from((e as List).map((v) => (v as num).round())))
            .where((r) => r.length == 2)
            .toList(),
        actualSeconds: j['actualSeconds'] ?? 0,
      );

  VideoProgress copyWith({
    int? watchedSeconds,
    int? lastPositionSeconds,
    bool? completed,
    List<List<int>>? ranges,
    int? actualSeconds,
  }) =>
      VideoProgress(
        id: id,
        videoId: videoId,
        studentId: studentId,
        watchedSeconds: watchedSeconds ?? this.watchedSeconds,
        lastPositionSeconds: lastPositionSeconds ?? this.lastPositionSeconds,
        completed: completed ?? this.completed,
        updatedAt: DateTime.now(),
        ranges: ranges ?? this.ranges,
        actualSeconds: actualSeconds ?? this.actualSeconds,
      );
}

String _label(int seconds) {
  final m = seconds ~/ 60;
  final sec = seconds % 60;
  return '${m.toString().padLeft(2, '0')}:${sec.toString().padLeft(2, '0')}';
}

class Expense {
  final String id;
  final String title;
  final String category;
  final double amount;
  final DateTime date;
  final String note;

  const Expense({
    required this.id,
    required this.title,
    required this.category,
    required this.amount,
    required this.date,
    this.note = '',
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'category': category,
        'amount': amount,
        'date': date.toIso8601String(),
        'note': note,
      };

  factory Expense.fromJson(Map<String, dynamic> j) => Expense(
        id: j['id'] ?? '',
        title: j['title'] ?? '',
        category: j['category'] ?? 'مصروفات',
        amount: (j['amount'] ?? 0).toDouble(),
        date: _date(j['date']),
        note: j['note'] ?? '',
      );
}

class InstituteAsset {
  final String id;
  final String name;
  final String category;
  final int quantity;
  final int requiredQuantity;
  final String unit;
  final AssetStatus status;
  final String note;
  final DateTime? nextMaintenance;

  const InstituteAsset({
    required this.id,
    required this.name,
    required this.category,
    required this.quantity,
    required this.requiredQuantity,
    this.unit = 'وحدة',
    this.status = AssetStatus.available,
    this.note = '',
    this.nextMaintenance,
  });

  int get gap => requiredQuantity - quantity;

  bool get needsAttention => status == AssetStatus.maintenance || status == AssetStatus.needed || gap > 0;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'category': category,
        'quantity': quantity,
        'requiredQuantity': requiredQuantity,
        'unit': unit,
        'status': status.name,
        'note': note,
        'nextMaintenance': nextMaintenance?.toIso8601String(),
      };

  factory InstituteAsset.fromJson(Map<String, dynamic> j) => InstituteAsset(
        id: j['id'] ?? '',
        name: j['name'] ?? '',
        category: j['category'] ?? 'معدات',
        quantity: j['quantity'] ?? 0,
        requiredQuantity: j['requiredQuantity'] ?? 0,
        unit: j['unit'] ?? 'وحدة',
        status: AssetStatus.values.firstWhere((s) => s.name == j['status'], orElse: () => AssetStatus.available),
        note: j['note'] ?? '',
        nextMaintenance: j['nextMaintenance'] == null ? null : DateTime.tryParse(j['nextMaintenance'].toString()),
      );

  InstituteAsset copyWithQuantity(int quantity) => InstituteAsset(
        id: id,
        name: name,
        category: category,
        quantity: quantity,
        requiredQuantity: requiredQuantity,
        unit: unit,
        status: status == AssetStatus.maintenance ? status : (quantity >= requiredQuantity ? AssetStatus.available : AssetStatus.low),
        note: note,
        nextMaintenance: nextMaintenance,
      );
}

class ExpansionPlan {
  final String id;
  final String title;
  final String target;
  final double budget;
  final PlanStatus status;
  final DateTime dueDate;
  final String note;

  const ExpansionPlan({
    required this.id,
    required this.title,
    required this.target,
    this.budget = 0,
    this.status = PlanStatus.planning,
    required this.dueDate,
    this.note = '',
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'target': target,
        'budget': budget,
        'status': status.name,
        'dueDate': dueDate.toIso8601String(),
        'note': note,
      };

  factory ExpansionPlan.fromJson(Map<String, dynamic> j) => ExpansionPlan(
        id: j['id'] ?? '',
        title: j['title'] ?? '',
        target: j['target'] ?? '',
        budget: (j['budget'] ?? 0).toDouble(),
        status: PlanStatus.values.firstWhere((s) => s.name == j['status'], orElse: () => PlanStatus.planning),
        dueDate: _date(j['dueDate']),
        note: j['note'] ?? '',
      );

  ExpansionPlan copyWithStatus(PlanStatus status) => ExpansionPlan(
        id: id,
        title: title,
        target: target,
        budget: budget,
        status: status,
        dueDate: dueDate,
        note: note,
      );
}

class HousingRecord {
  final String id;
  final String studentId;
  final String university;
  final String residence;
  final String room;
  final HousingStatus status;
  final double monthlyCost;
  final String note;

  const HousingRecord({
    required this.id,
    required this.studentId,
    required this.university,
    this.residence = '',
    this.room = '',
    this.status = HousingStatus.pending,
    this.monthlyCost = 0,
    this.note = '',
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'studentId': studentId,
        'university': university,
        'residence': residence,
        'room': room,
        'status': status.name,
        'monthlyCost': monthlyCost,
        'note': note,
      };

  factory HousingRecord.fromJson(Map<String, dynamic> j) => HousingRecord(
        id: j['id'] ?? '',
        studentId: j['studentId'] ?? '',
        university: j['university'] ?? '',
        residence: j['residence'] ?? '',
        room: j['room'] ?? '',
        status: HousingStatus.values.firstWhere((s) => s.name == j['status'], orElse: () => HousingStatus.pending),
        monthlyCost: (j['monthlyCost'] ?? 0).toDouble(),
        note: j['note'] ?? '',
      );

  HousingRecord copyWithStatus(HousingStatus status) => HousingRecord(
        id: id,
        studentId: studentId,
        university: university,
        residence: residence,
        room: room,
        status: status,
        monthlyCost: monthlyCost,
        note: note,
      );
}

class ProjectGroup {
  final String id;
  final String name;
  final String courseId;
  final String doctorId;
  final Branch branch;
  final String projectTitle;
  final String description;
  final List<String> memberIds;
  final ProjectStatus status;
  final DateTime createdAt;

  const ProjectGroup({
    required this.id,
    required this.name,
    required this.courseId,
    required this.doctorId,
    this.branch = Branch.zayed,
    this.projectTitle = '',
    this.description = '',
    this.memberIds = const [],
    this.status = ProjectStatus.planning,
    required this.createdAt,
  });

  double progress(List<ProjectMilestone> milestones) {
    final items = milestones.where((m) => m.groupId == id).toList();
    if (items.isEmpty) return 0;
    return items.fold<double>(0, (sum, m) => sum + m.progress) / items.length;
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'courseId': courseId,
        'doctorId': doctorId,
        'branch': branch.name,
        'projectTitle': projectTitle,
        'description': description,
        'memberIds': memberIds,
        'status': status.name,
        'createdAt': createdAt.toIso8601String(),
      };

  factory ProjectGroup.fromJson(Map<String, dynamic> j) => ProjectGroup(
        id: j['id'] ?? '',
        name: j['name'] ?? '',
        courseId: j['courseId'] ?? '',
        doctorId: j['doctorId'] ?? '',
        branch: Branch.values.firstWhere((b) => b.name == j['branch'], orElse: () => Branch.zayed),
        projectTitle: j['projectTitle'] ?? '',
        description: j['description'] ?? '',
        memberIds: List<String>.from(j['memberIds'] ?? []),
        status: ProjectStatus.values.firstWhere((s) => s.name == j['status'], orElse: () => ProjectStatus.planning),
        createdAt: _date(j['createdAt']),
      );

  ProjectGroup copyWith({
    String? name,
    String? courseId,
    Branch? branch,
    String? projectTitle,
    String? description,
    List<String>? memberIds,
    ProjectStatus? status,
  }) =>
      ProjectGroup(
        id: id,
        name: name ?? this.name,
        courseId: courseId ?? this.courseId,
        doctorId: doctorId,
        branch: branch ?? this.branch,
        projectTitle: projectTitle ?? this.projectTitle,
        description: description ?? this.description,
        memberIds: memberIds ?? this.memberIds,
        status: status ?? this.status,
        createdAt: createdAt,
      );
}

class ProjectMilestone {
  final String id;
  final String groupId;
  final String title;
  final String description;
  final double progress;
  final MilestoneStatus status;
  final String feedback;
  final DateTime dueDate;
  final DateTime updatedAt;
  final String updatedBy;

  const ProjectMilestone({
    required this.id,
    required this.groupId,
    required this.title,
    this.description = '',
    this.progress = 0,
    this.status = MilestoneStatus.pending,
    this.feedback = '',
    required this.dueDate,
    required this.updatedAt,
    this.updatedBy = '',
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'groupId': groupId,
        'title': title,
        'description': description,
        'progress': progress,
        'status': status.name,
        'feedback': feedback,
        'dueDate': dueDate.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
        'updatedBy': updatedBy,
      };

  factory ProjectMilestone.fromJson(Map<String, dynamic> j) => ProjectMilestone(
        id: j['id'] ?? '',
        groupId: j['groupId'] ?? '',
        title: j['title'] ?? '',
        description: j['description'] ?? '',
        progress: (j['progress'] ?? 0).toDouble(),
        status: MilestoneStatus.values.firstWhere((s) => s.name == j['status'], orElse: () => MilestoneStatus.pending),
        feedback: j['feedback'] ?? '',
        dueDate: _date(j['dueDate']),
        updatedAt: _date(j['updatedAt']),
        updatedBy: j['updatedBy'] ?? '',
      );

  ProjectMilestone copyWith({
    String? title,
    String? description,
    double? progress,
    MilestoneStatus? status,
    String? feedback,
    DateTime? dueDate,
    String? updatedBy,
  }) =>
      ProjectMilestone(
        id: id,
        groupId: groupId,
        title: title ?? this.title,
        description: description ?? this.description,
        progress: progress ?? this.progress,
        status: status ?? this.status,
        feedback: feedback ?? this.feedback,
        dueDate: dueDate ?? this.dueDate,
        updatedAt: DateTime.now(),
        updatedBy: updatedBy ?? this.updatedBy,
      );
}

class GroupMessage {
  final String id;
  final String groupId;
  final String senderId;
  final String text;
  final DateTime at;

  const GroupMessage({
    required this.id,
    required this.groupId,
    required this.senderId,
    required this.text,
    required this.at,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'groupId': groupId,
        'senderId': senderId,
        'text': text,
        'at': at.toIso8601String(),
      };

  factory GroupMessage.fromJson(Map<String, dynamic> j) => GroupMessage(
        id: j['id'] ?? '',
        groupId: j['groupId'] ?? '',
        senderId: j['senderId'] ?? '',
        text: j['text'] ?? '',
        at: _date(j['at']),
      );
}

class QuizResult {
  final String id;
  final String studentId;
  final String courseId;
  final String title;
  final double score;
  final double max;
  final DateTime date;
  final String note;

  const QuizResult({
    required this.id,
    required this.studentId,
    required this.courseId,
    required this.title,
    required this.score,
    this.max = 10,
    required this.date,
    this.note = '',
  });

  double get percent => max <= 0 ? 0 : (score / max * 100).clamp(0, 100);

  Map<String, dynamic> toJson() => {
        'id': id,
        'studentId': studentId,
        'courseId': courseId,
        'title': title,
        'score': score,
        'max': max,
        'date': date.toIso8601String(),
        'note': note,
      };

  factory QuizResult.fromJson(Map<String, dynamic> j) => QuizResult(
        id: j['id'] ?? '',
        studentId: j['studentId'] ?? '',
        courseId: j['courseId'] ?? '',
        title: j['title'] ?? '',
        score: (j['score'] ?? 0).toDouble(),
        max: (j['max'] ?? 10).toDouble(),
        date: _date(j['date']),
        note: j['note'] ?? '',
      );
}

class DoctorAttendance {
  final String id;
  final String doctorId;
  final String courseId;
  final DateTime date;
  final DateTime? checkIn;
  final DateTime? checkOut;
  final AttendanceStatus status;
  final String note;

  const DoctorAttendance({
    required this.id,
    required this.doctorId,
    this.courseId = '',
    required this.date,
    this.checkIn,
    this.checkOut,
    this.status = AttendanceStatus.present,
    this.note = '',
  });

  double get hours {
    if (checkIn == null || checkOut == null) return 0;
    final diff = checkOut!.difference(checkIn!).inMinutes / 60;
    return diff < 0 ? 0 : diff;
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'doctorId': doctorId,
        'courseId': courseId,
        'date': date.toIso8601String(),
        'checkIn': checkIn?.toIso8601String(),
        'checkOut': checkOut?.toIso8601String(),
        'status': status.name,
        'note': note,
      };

  factory DoctorAttendance.fromJson(Map<String, dynamic> j) => DoctorAttendance(
        id: j['id'] ?? '',
        doctorId: j['doctorId'] ?? '',
        courseId: j['courseId'] ?? '',
        date: _date(j['date']),
        checkIn: j['checkIn'] == null ? null : DateTime.tryParse(j['checkIn'].toString()),
        checkOut: j['checkOut'] == null ? null : DateTime.tryParse(j['checkOut'].toString()),
        status: AttendanceStatus.values.firstWhere((s) => s.name == j['status'], orElse: () => AttendanceStatus.present),
        note: j['note'] ?? '',
      );

  DoctorAttendance copyWith({
    String? courseId,
    DateTime? date,
    DateTime? checkIn,
    DateTime? checkOut,
    AttendanceStatus? status,
    String? note,
  }) =>
      DoctorAttendance(
        id: id,
        doctorId: doctorId,
        courseId: courseId ?? this.courseId,
        date: date ?? this.date,
        checkIn: checkIn ?? this.checkIn,
        checkOut: checkOut ?? this.checkOut,
        status: status ?? this.status,
        note: note ?? this.note,
      );
}

int _mergedWatchSeconds(List<List<int>> ranges, int duration) {
  if (ranges.isEmpty) return 0;
  final clean = ranges
      .map((r) => [r[0].clamp(0, duration), r[1].clamp(0, duration)])
      .where((r) => r[1] > r[0])
      .toList()
    ..sort((a, b) => a[0].compareTo(b[0]));
  var total = 0;
  var currentStart = clean.first[0];
  var currentEnd = clean.first[1];
  for (var i = 1; i < clean.length; i++) {
    final start = clean[i][0];
    final end = clean[i][1];
    if (start <= currentEnd) {
      if (end > currentEnd) currentEnd = end;
    } else {
      total += currentEnd - currentStart;
      currentStart = start;
      currentEnd = end;
    }
  }
  total += currentEnd - currentStart;
  return total;
}


/// A reusable bundle of permissions created by an administrator. A user can be
/// assigned to any number of groups; the effective grants are stored on the
/// user record so permission checks remain synchronous.
class PermissionGroup {
  final String id;
  final String name;
  final String description;
  final List<String> permissions;

  /// System tables/modules granted to every member of this group.
  final List<String> tableIds;
  final DateTime createdAt;
  final DateTime updatedAt;

  const PermissionGroup({
    required this.id,
    required this.name,
    this.description = '',
    this.permissions = const [],
    this.tableIds = const [],
    required this.createdAt,
    required this.updatedAt,
  });

  int get count => permissions.length;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'description': description,
        'permissions': permissions,
        'tableIds': tableIds,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory PermissionGroup.fromJson(Map<String, dynamic> j) => PermissionGroup(
        id: j['id'] ?? '',
        name: j['name'] ?? '',
        description: j['description'] ?? '',
        permissions: _strings(j['permissions']),
        tableIds: _strings(j['tableIds']),
        createdAt: _date(j['createdAt']),
        updatedAt: _date(j['updatedAt']),
      );

  PermissionGroup copyWith({
    String? name,
    String? description,
    List<String>? permissions,
    List<String>? tableIds,
    DateTime? updatedAt,
  }) =>
      PermissionGroup(
        id: id,
        name: name ?? this.name,
        description: description ?? this.description,
        permissions: permissions ?? this.permissions,
        tableIds: tableIds ?? this.tableIds,
        createdAt: createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
}

/// Links a student to a course. Used by doctors to see exactly which students
/// are registered in the courses they teach.
class Enrollment {
  final String id;
  final String studentId;
  final String courseId;
  final DateTime enrolledAt;
  final bool active;

  const Enrollment({
    required this.id,
    required this.studentId,
    required this.courseId,
    required this.enrolledAt,
    this.active = true,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'studentId': studentId,
        'courseId': courseId,
        'enrolledAt': enrolledAt.toIso8601String(),
        'active': active,
      };

  factory Enrollment.fromJson(Map<String, dynamic> j) => Enrollment(
        id: j['id'] ?? '',
        studentId: j['studentId'] ?? '',
        courseId: j['courseId'] ?? '',
        enrolledAt: _date(j['enrolledAt']),
        active: j['active'] ?? true,
      );
}

/// Student attendance inside a specific course.
class StudentAttendance {
  final String id;
  final String studentId;
  final String courseId;
  final DateTime date;
  final AttendanceStatus status;
  final String note;

  const StudentAttendance({
    required this.id,
    required this.studentId,
    required this.courseId,
    required this.date,
    this.status = AttendanceStatus.present,
    this.note = '',
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'studentId': studentId,
        'courseId': courseId,
        'date': date.toIso8601String(),
        'status': status.name,
        'note': note,
      };

  factory StudentAttendance.fromJson(Map<String, dynamic> j) => StudentAttendance(
        id: j['id'] ?? '',
        studentId: j['studentId'] ?? '',
        courseId: j['courseId'] ?? '',
        date: _date(j['date']),
        status: AttendanceStatus.values.firstWhere(
          (s) => s.name == j['status'],
          orElse: () => AttendanceStatus.present,
        ),
        note: j['note'] ?? '',
      );

  StudentAttendance copyWith({
    DateTime? date,
    AttendanceStatus? status,
    String? note,
  }) =>
      StudentAttendance(
        id: id,
        studentId: studentId,
        courseId: courseId,
        date: date ?? this.date,
        status: status ?? this.status,
        note: note ?? this.note,
      );
}

/// Append-only audit trail for sensitive administrative actions.
class AuditLogEntry {
  final String id;
  final String actorId;
  final String action;
  final String details;
  final DateTime at;

  const AuditLogEntry({
    required this.id,
    required this.actorId,
    required this.action,
    this.details = '',
    required this.at,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'actorId': actorId,
        'action': action,
        'details': details,
        'at': at.toIso8601String(),
      };

  factory AuditLogEntry.fromJson(Map<String, dynamic> j) => AuditLogEntry(
        id: j['id'] ?? '',
        actorId: j['actorId'] ?? '',
        action: j['action'] ?? '',
        details: j['details'] ?? '',
        at: _date(j['at']),
      );
}
