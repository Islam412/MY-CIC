import 'package:flutter/material.dart';

import '../core/enums.dart';
import 'models.dart';

class MockData {
  static final DateTime now = DateTime.now();

  static final List<AppUser> users = [
    AppUser(
      id: 'u_student_1',
      name: 'محمد أحمد',
      nameEn: 'Mohamed Ahmed',
      email: 'student@ci.edu.eg',
      phone: '0100 123 4567',
      role: AppRole.student,
      branch: Branch.zayed,
      department: 'هندسة الحاسبات',
      studentCode: 'CI-2024-0142',
      academicNumber: 'CI-2024-0142',
      joinedAt: DateTime(2024, 9, 12),
    ),
    AppUser(
      id: 'u_student_2',
      name: 'سارة مصطفى',
      nameEn: 'Sara Mostafa',
      email: 'sara@ci.edu.eg',
      phone: '0101 222 1188',
      role: AppRole.student,
      branch: Branch.zayed,
      department: 'هندسة الحاسبات',
      studentCode: 'CI-2024-0158',
      academicNumber: 'CI-2024-0158',
      joinedAt: DateTime(2024, 9, 12),
    ),
    AppUser(
      id: 'u_student_3',
      name: 'عمر عبد الرحمن',
      nameEn: 'Omar Abdelrahman',
      email: 'omar@ci.edu.eg',
      phone: '0111 456 7890',
      role: AppRole.student,
      branch: Branch.tagamo3,
      department: 'إدارة الأعمال',
      studentCode: 'CI-2023-0091',
      academicNumber: 'CI-2023-0091',
      joinedAt: DateTime(2023, 9, 20),
    ),
    AppUser(
      id: 'u_student_4',
      name: 'نور الدين حسن',
      nameEn: 'Nour El-Din Hassan',
      email: 'nour@ci.edu.eg',
      phone: '0122 333 4477',
      role: AppRole.student,
      branch: Branch.tagamo3,
      department: 'إدارة الأعمال',
      studentCode: 'CI-2024-0170',
      academicNumber: 'CI-2024-0170',
      joinedAt: DateTime(2024, 9, 12),
    ),
    AppUser(
      id: 'u_student_5',
      name: 'مريم كامل',
      nameEn: 'Mariam Kamel',
      email: 'mariam@ci.edu.eg',
      phone: '0109 888 2211',
      role: AppRole.student,
      branch: Branch.zayed,
      department: 'هندسة الحاسبات',
      studentCode: 'CI-2023-0064',
      academicNumber: 'CI-2023-0064',
      joinedAt: DateTime(2023, 9, 20),
    ),
    AppUser(
      id: 'u_doctor_1',
      name: 'د. أحمد الشريف',
      nameEn: 'Dr. Ahmed El-Sharif',
      email: 'doctor@ci.edu.eg',
      phone: '0105 555 0101',
      role: AppRole.doctor,
      branch: Branch.zayed,
      department: 'هندسة الحاسبات',
      jobTitle: 'أستاذ مساعد - قاعدة البيانات',
      academicNumber: 'CI-EMP-001',
      joinedAt: DateTime(2021, 10, 1),
    ),
    AppUser(
      id: 'u_doctor_2',
      name: 'د. منى كمال',
      nameEn: 'Dr. Mona Kamel',
      email: 'mona@ci.edu.eg',
      phone: '0106 444 0202',
      role: AppRole.doctor,
      branch: Branch.both,
      department: 'إدارة الأعمال',
      jobTitle: 'مدرس - التسويق',
      academicNumber: 'CI-EMP-002',
      joinedAt: DateTime(2020, 10, 1),
    ),
    AppUser(
      id: 'u_doctor_3',
      name: 'د. خالد فؤاد',
      nameEn: 'Dr. Khaled Fouad',
      email: 'khaled@ci.edu.eg',
      phone: '0107 333 0303',
      role: AppRole.doctor,
      branch: Branch.tagamo3,
      department: 'هندسة الحاسبات',
      jobTitle: 'مدرس - الشبكات',
      academicNumber: 'CI-EMP-003',
      joinedAt: DateTime(2022, 10, 1),
    ),
    AppUser(
      id: 'u_admin_1',
      name: 'أ. هيثم عبد العزيز',
      nameEn: 'Mr. Haitham Abdelaziz',
      email: 'admin@ci.edu.eg',
      phone: '0108 222 0404',
      role: AppRole.admin,
      branch: Branch.both,
      department: 'الإدارة الأكاديمية',
      jobTitle: 'مدير النظام',
      academicNumber: 'CI-EMP-004',
      joinedAt: DateTime(2019, 5, 1),
    ),
    AppUser(
      id: 'u_finance_1',
      name: 'أ. رانيا فتحي',
      nameEn: 'Ms. Rania Fathy',
      email: 'finance@ci.edu.eg',
      phone: '0102 111 0505',
      role: AppRole.finance,
      branch: Branch.both,
      department: 'الشؤون المالية',
      jobTitle: 'مدير الحسابات',
      academicNumber: 'CI-EMP-005',
      joinedAt: DateTime(2020, 3, 1),
    ),
    AppUser(
      id: 'u_tech_1',
      name: 'م. كريم صلاح',
      nameEn: 'Eng. Karim Salah',
      email: 'technical@ci.edu.eg',
      phone: '0103 999 0606',
      role: AppRole.technical,
      branch: Branch.both,
      department: 'تقنية المعلومات',
      jobTitle: 'مسؤول الدعم الفني',
      academicNumber: 'CI-EMP-006',
      joinedAt: DateTime(2021, 7, 1),
    ),
    AppUser(
      id: 'u_admin_owner',
      name: 'مدير المعهد',
      nameEn: 'Institute Owner',
      email: 'owner@ci.edu.eg',
      phone: '0100 000 0707',
      role: AppRole.admin,
      branch: Branch.both,
      department: 'الإدارة العليا',
      jobTitle: 'مالك الحساب ومدير النظام',
      academicNumber: 'CI-EMP-007',
      joinedAt: DateTime(2026, 12, 18),
      passwordSalt: 'Iy-MhrNDCvIIhdZ6GkitOs1NSHOkM8Dc',
      passwordHash: '4cd7c31ba02d06ce1404fa0bf5b0e02d966d871ac617ab047f36c2f6bb7584b6',
      passwordUpdatedAt: DateTime(2026, 12, 18),
    ),
  ];

  static final List<Course> courses = [
    const Course(id: 'c1', code: 'CS301', name: 'قواعد البيانات المتقدمة', doctorId: 'u_doctor_1', branch: Branch.zayed, term: 'الفصل 2 - 2025/2026', credits: 3, color: ColorSeed.blue),
    const Course(id: 'c2', code: 'CS302', name: 'نظم التشغيل', doctorId: 'u_doctor_1', branch: Branch.zayed, term: 'الفصل 2 - 2025/2026', credits: 3, color: ColorSeed.purple),
    const Course(id: 'c3', code: 'CS401', name: 'شبكات الحاسوب', doctorId: 'u_doctor_3', branch: Branch.tagamo3, term: 'الفصل 2 - 2025/2026', credits: 4, color: ColorSeed.teal),
    const Course(id: 'c4', code: 'BUS201', name: 'أساسيات التسويق', doctorId: 'u_doctor_2', branch: Branch.both, term: 'الفصل 2 - 2025/2026', credits: 3, color: ColorSeed.orange),
    const Course(id: 'c5', code: 'CS303', name: 'هندسة البرمجيات', doctorId: 'u_doctor_1', branch: Branch.zayed, term: 'الفصل 2 - 2025/2026', credits: 3, color: ColorSeed.green),
    const Course(id: 'c6', code: 'BUS305', name: 'إدارة المشروعات', doctorId: 'u_doctor_2', branch: Branch.tagamo3, term: 'الفصل 2 - 2025/2026', credits: 2, color: ColorSeed.red),
  ];

  static final List<ScheduleItem> schedule = [
    ScheduleItem(id: 'sc1', courseId: 'c1', weekday: 0, start: const TimeOfDay(hour: 9, minute: 0), end: const TimeOfDay(hour: 11, minute: 0), room: 'A-204', branch: Branch.zayed, type: LectureType.lecture),
    ScheduleItem(id: 'sc9', courseId: 'c5', weekday: 0, start: const TimeOfDay(hour: 11, minute: 30), end: const TimeOfDay(hour: 13, minute: 30), room: 'Lab-3', branch: Branch.zayed, type: LectureType.lab),
    ScheduleItem(id: 'sc6', courseId: 'c3', weekday: 0, start: const TimeOfDay(hour: 13, minute: 0), end: const TimeOfDay(hour: 15, minute: 0), room: 'T-201', branch: Branch.tagamo3, type: LectureType.lecture),
    ScheduleItem(id: 'sc2', courseId: 'c2', weekday: 1, start: const TimeOfDay(hour: 11, minute: 0), end: const TimeOfDay(hour: 13, minute: 0), room: 'B-101', branch: Branch.zayed, type: LectureType.lecture),
    ScheduleItem(id: 'sc10', courseId: 'c4', weekday: 1, start: const TimeOfDay(hour: 14, minute: 0), end: const TimeOfDay(hour: 16, minute: 0), room: 'C-12', branch: Branch.both, type: LectureType.tutorial),
    ScheduleItem(id: 'sc3', courseId: 'c5', weekday: 2, start: const TimeOfDay(hour: 10, minute: 0), end: const TimeOfDay(hour: 12, minute: 0), room: 'A-305', branch: Branch.zayed, type: LectureType.lecture),
    ScheduleItem(id: 'sc7', courseId: 'c6', weekday: 2, start: const TimeOfDay(hour: 11, minute: 0), end: const TimeOfDay(hour: 13, minute: 0), room: 'T-105', branch: Branch.tagamo3, type: LectureType.tutorial),
    ScheduleItem(id: 'sc4', courseId: 'c1', weekday: 3, start: const TimeOfDay(hour: 12, minute: 0), end: const TimeOfDay(hour: 14, minute: 0), room: 'Lab-2', branch: Branch.zayed, type: LectureType.lab),
    ScheduleItem(id: 'sc8', courseId: 'c4', weekday: 3, start: const TimeOfDay(hour: 10, minute: 0), end: const TimeOfDay(hour: 12, minute: 0), room: 'T-110', branch: Branch.tagamo3, type: LectureType.lecture),
    ScheduleItem(id: 'sc11', courseId: 'c2', weekday: 4, start: const TimeOfDay(hour: 9, minute: 0), end: const TimeOfDay(hour: 11, minute: 0), room: 'B-102', branch: Branch.zayed, type: LectureType.tutorial),
    ScheduleItem(id: 'sc5', courseId: 'c4', weekday: 4, start: const TimeOfDay(hour: 12, minute: 0), end: const TimeOfDay(hour: 14, minute: 0), room: 'C-14', branch: Branch.both, type: LectureType.lecture),
    ScheduleItem(id: 'sc12', courseId: 'c3', weekday: 5, start: const TimeOfDay(hour: 10, minute: 0), end: const TimeOfDay(hour: 12, minute: 0), room: 'T-202', branch: Branch.tagamo3, type: LectureType.lab),
    ScheduleItem(id: 'sc13', courseId: 'c5', weekday: 5, start: const TimeOfDay(hour: 13, minute: 0), end: const TimeOfDay(hour: 15, minute: 0), room: 'A-205', branch: Branch.zayed, type: LectureType.lecture),
  ];

  static final List<StudyMaterial> materials = [
    StudyMaterial(id: 'm1', courseId: 'c1', title: 'محاضرة 4 - التطبيع (Normalization)', description: 'شرح مفاهيم BCNF مع أمثلة تطبيقية', type: StudyMaterialType.pdf, uploadedBy: 'u_doctor_1', uploadedAt: now.subtract(const Duration(days: 2)), size: '2.4 MB'),
    StudyMaterial(id: 'm2', courseId: 'c1', title: 'ملخص SQL المتقدم', description: 'JOINS, Views, Indexes', type: StudyMaterialType.notes, uploadedBy: 'u_doctor_1', uploadedAt: now.subtract(const Duration(days: 6)), size: '860 KB'),
    StudyMaterial(id: 'm3', courseId: 'c1', title: 'فيديو شرح Transaction', description: 'شرح خصائص ACID بالتفصيل', type: StudyMaterialType.video, uploadedBy: 'u_doctor_1', uploadedAt: now.subtract(const Duration(days: 9)), size: '48 MB'),
    StudyMaterial(id: 'm4', courseId: 'c2', title: 'جدولة العمليات', description: 'Round Robin و Priority Scheduling', type: StudyMaterialType.pdf, uploadedBy: 'u_doctor_1', uploadedAt: now.subtract(const Duration(days: 3)), size: '1.8 MB'),
    StudyMaterial(id: 'm5', courseId: 'c3', title: 'مبادئ OSPF', description: 'شرح بروتوكول التوجيه الداخلي', type: StudyMaterialType.pdf, uploadedBy: 'u_doctor_3', uploadedAt: now.subtract(const Duration(days: 4)), size: '3.1 MB'),
    StudyMaterial(id: 'm6', courseId: 'c4', title: 'نموذج STP Marketing', description: 'Segmentation, Targeting, Positioning', type: StudyMaterialType.notes, uploadedBy: 'u_doctor_2', uploadedAt: now.subtract(const Duration(days: 5)), size: '540 KB'),
    StudyMaterial(id: 'm7', courseId: 'c5', title: 'دورة حياة تطوير البرمجيات', description: 'Waterfall مقابل Agile', type: StudyMaterialType.video, uploadedBy: 'u_doctor_1', uploadedAt: now.subtract(const Duration(days: 11)), size: '35 MB'),
    StudyMaterial(id: 'm8', courseId: 'c6', title: 'إدارة المخاطر', description: 'Risk Register نموذج عملي', type: StudyMaterialType.link, uploadedBy: 'u_doctor_2', uploadedAt: now.subtract(const Duration(days: 7)), size: 'رابط'),
    StudyMaterial(id: 'm9', courseId: 'c1', title: 'كتاب قواعد البيانات الجامعي', description: 'المرجع الرسمي للمادة - الفصل الدراسي الثاني', type: StudyMaterialType.book, uploadedBy: 'u_doctor_1', uploadedAt: now.subtract(const Duration(days: 30)), size: '6.8 MB'),
    StudyMaterial(id: 'm10', courseId: 'c1', title: 'ملزمة محاضرات قواعد البيانات', description: 'ملخص أوراق المحاضرات من 1 إلى 12', type: StudyMaterialType.handout, uploadedBy: 'u_doctor_1', uploadedAt: now.subtract(const Duration(days: 14)), size: '3.2 MB'),
    StudyMaterial(id: 'm11', courseId: 'c2', title: 'ملخص د. أحمد - نظم التشغيل', description: 'ملخص شامل قبل الامتحان النهائي', type: StudyMaterialType.summary, uploadedBy: 'u_doctor_1', uploadedAt: now.subtract(const Duration(days: 3)), size: '1.1 MB'),
  ];

  static final List<Exam> exams = [
    Exam(
      id: 'e1',
      courseId: 'c1',
      title: 'اختبار منتصف الفصل - قاعدة البيانات',
      date: now.add(const Duration(days: 3)),
      durationMinutes: 90,
      totalMarks: 100,
      status: ExamStatus.published,
      createdBy: 'u_doctor_1',
      questions: [
        const ExamQuestion(id: 'q1', text: 'ما المقصود بـ Normalization في قاعدة البيانات؟', type: 'mcq', options: ['تقليل التكرار وتحسين التكامل', 'زيادة سرعة الاستعلام فقط', 'عمل نسخة احتياطية', 'تشفير البيانات'], correctAnswer: 'تقليل التكرار وتحسين التكامل', marks: 10),
        const ExamQuestion(id: 'q2', text: 'الـ Primary Key يسمح بقيم مكررة.', type: 'trueFalse', options: ['صح', 'خطأ'], correctAnswer: 'خطأ', marks: 10),
        const ExamQuestion(id: 'q3', text: 'اكتب استعلام لاستخراج أسماء الطلاب من جدول Students.', type: 'text', options: [], correctAnswer: 'SELECT name FROM Students;', marks: 20),
      ],
    ),
    Exam(
      id: 'e2',
      courseId: 'c2',
      title: 'اختبار عملي - نظم التشغيل',
      date: now.add(const Duration(days: 8)),
      durationMinutes: 60,
      totalMarks: 80,
      status: ExamStatus.published,
      createdBy: 'u_doctor_1',
      questions: [
        const ExamQuestion(id: 'q4', text: 'أي خوارزمية جدولة تمنع المجاعة (Starvation)؟', type: 'mcq', options: ['FCFS', 'SJF', 'Round Robin', 'Priority'], correctAnswer: 'Round Robin', marks: 15),
      ],
    ),
    Exam(
      id: 'e3',
      courseId: 'c4',
      title: 'quiz - أساسيات التسويق',
      date: now.subtract(const Duration(days: 4)),
      durationMinutes: 30,
      totalMarks: 40,
      status: ExamStatus.closed,
      createdBy: 'u_doctor_2',
      questions: [
        const ExamQuestion(id: 'q5', text: 'ما المقصود بـ 4Ps؟', type: 'text', options: [], correctAnswer: 'Product, Price, Place, Promotion', marks: 20),
      ],
    ),
    Exam(
      id: 'e4',
      courseId: 'c5',
      title: 'اختبار هندسة البرمجيات (مسودة)',
      date: now.add(const Duration(days: 14)),
      durationMinutes: 90,
      totalMarks: 100,
      status: ExamStatus.draft,
      createdBy: 'u_doctor_1',
      questions: [],
    ),
  ];

  static final List<ExamSubmission> submissions = [
    ExamSubmission(id: 'sub1', examId: 'e3', studentId: 'u_student_1', answers: {'q5': 'Product, Price, Place, Promotion'}, submittedAt: now.subtract(const Duration(days: 4)), grade: 38, feedback: 'ممتاز', status: SubmissionStatus.graded),
    ExamSubmission(id: 'sub2', examId: 'e1', studentId: 'u_student_2', answers: {'q1': 'تقليل التكرار وتحسين التكامل', 'q2': 'خطأ', 'q3': 'SELECT name FROM Students;'}, submittedAt: now.subtract(const Duration(hours: 5)), status: SubmissionStatus.submitted),
    ExamSubmission(id: 'sub3', examId: 'e1', studentId: 'u_student_5', answers: {'q1': 'تقليل التكرار وتحسين التكامل', 'q2': 'خطأ', 'q3': 'SELECT * FROM Students;'}, submittedAt: now.subtract(const Duration(hours: 2)), status: SubmissionStatus.submitted),
    ExamSubmission(id: 'sub4', examId: 'e3', studentId: 'u_student_3', answers: {'q5': 'المنتج والسعر'}, submittedAt: now.subtract(const Duration(days: 3, hours: 20)), grade: 24, feedback: 'راجع عناصر التوزيع والترويج', status: SubmissionStatus.graded),
  ];

  static final List<Grade> grades = [
    const Grade(id: 'g1', studentId: 'u_student_1', courseId: 'c1', examId: 'e0', value: 92, max: 100, term: 'الفصل 1', remark: 'متميز'),
    const Grade(id: 'g2', studentId: 'u_student_1', courseId: 'c2', examId: 'e0', value: 78, max: 100, term: 'الفصل 1', remark: 'جيد جداً'),
    const Grade(id: 'g3', studentId: 'u_student_1', courseId: 'c4', examId: 'e3', value: 38, max: 40, term: 'الفصل 2', remark: 'ممتاز'),
    const Grade(id: 'g4', studentId: 'u_student_1', courseId: 'c5', examId: 'e0', value: 85, max: 100, term: 'الفصل 2', remark: 'جيد جداً'),
    const Grade(id: 'g5', studentId: 'u_student_2', courseId: 'c1', examId: 'e0', value: 88, max: 100, term: 'الفصل 1'),
    const Grade(id: 'g6', studentId: 'u_student_3', courseId: 'c4', examId: 'e3', value: 24, max: 40, term: 'الفصل 2'),
  ];

  static final List<Payment> payments = [
    Payment(id: 'p1', studentId: 'u_student_1', invoiceNo: 'INV-2026-0142', description: 'الرسوم الدراسية - الفصل 2', amount: 12500, dueDate: DateTime(2026, 3, 15), paidDate: DateTime(2026, 3, 10), status: PaymentStatus.paid, method: 'بطاقة ائتمان'),
    Payment(id: 'p2', studentId: 'u_student_1', invoiceNo: 'INV-2026-1142', description: 'رسوم المختبر', amount: 1200, dueDate: now.add(const Duration(days: 12)), status: PaymentStatus.pending, method: 'تحويل بنكي'),
    Payment(id: 'p3', studentId: 'u_student_2', invoiceNo: 'INV-2026-0158', description: 'الرسوم الدراسية - الفصل 2', amount: 12500, dueDate: now.subtract(const Duration(days: 20)), status: PaymentStatus.overdue, method: '—'),
    Payment(id: 'p4', studentId: 'u_student_3', invoiceNo: 'INV-2026-0091', description: 'الرسوم الدراسية - الفصل 2', amount: 11000, dueDate: DateTime(2026, 3, 15), paidDate: DateTime(2026, 3, 12), status: PaymentStatus.paid, method: 'كاش'),
    Payment(id: 'p5', studentId: 'u_student_4', invoiceNo: 'INV-2026-0170', description: 'رسوم الأنشطة', amount: 850, dueDate: now.add(const Duration(days: 5)), status: PaymentStatus.pending, method: '—'),
    Payment(id: 'p6', studentId: 'u_student_5', invoiceNo: 'INV-2026-0064', description: 'الرسوم الدراسية - الفصل 2', amount: 12500, dueDate: DateTime(2026, 3, 15), paidDate: DateTime(2026, 3, 1), status: PaymentStatus.paid, method: 'بطاقة ائتمان'),
  ];

  static final List<NewsItem> news = [
    NewsItem(id: 'n1', title: 'بدء التسجيل في الفصل الصيفي 2026', body: 'فتح باب التسجيل للفصل الصيفي لجميع الطلاب الحاليين، آخر موعد للتسجيل 15 مايو. يمكنكم مراجعة قسم الشؤون الأكاديمية للتأكد من المواد المتاحة بكل فرع.', category: NewsCategory.academic, date: now.subtract(const Duration(days: 1)), authorId: 'u_admin_1', branch: Branch.both, pinned: true),
    NewsItem(id: 'n2', title: 'ورشة عمل: أساسيات الذكاء الاصطناعي التوليدي', body: 'ينظم المعهد ورشة عمل مجانية بالفرعين يوم الثلاثاء القادم بمشاركة نخبة من الدكاترة، التسجيل مفتوح لجميع الطلاب والخريجين.', category: NewsCategory.events, date: now.subtract(const Duration(days: 2)), authorId: 'u_admin_1', branch: Branch.zayed),
    NewsItem(id: 'n3', title: 'جدول امتحانات نهاية الفصل', body: 'تم نشر جدول الامتحانات النهائية على الموقع وفي قسم الجداول داخل التطبيق. يرجى المراجعة والتحضير الجيد.', category: NewsCategory.academic, date: now.subtract(const Duration(days: 4)), authorId: 'u_doctor_1', branch: Branch.both),
    NewsItem(id: 'n4', title: 'تيسير الدفع الإلكتروني للرسوم', body: 'أصبحت المدفوعات متاحة عبر التطبيق مباشرة مع إمكانية تحميل الإيصال فوراً. لأي استفسار تواصل مع الفريق المالي.', category: NewsCategory.finance, date: now.subtract(const Duration(days: 6)), authorId: 'u_finance_1', branch: Branch.both),
  ];

  static final List<SupportTicket> tickets = [
    SupportTicket(id: 't1', subject: 'لا أستطيع تحميل ملخص مادة قاعدة البيانات', body: 'عند محاولة فتح الملف يظهر خطأ في التحميل.', createdBy: 'u_student_2', category: 'ملازم', status: TicketStatus.open, createdAt: now.subtract(const Duration(hours: 6))),
    SupportTicket(id: 't2', subject: 'تعديل كلمة مرور حساب الدكتور', body: 'طلب تغيير كلمة مرور الحساب الأكاديمي.', createdBy: 'u_doctor_3', category: 'حسابات', status: TicketStatus.inProgress, createdAt: now.subtract(const Duration(days: 1)), messages: ['تم تحويل الطلب لفريق الحسابات']),
    SupportTicket(id: 't3', subject: 'خطأ في عرض الدرجات', body: 'درجة اختبار التسويق لا تظهر في الصفحة.', createdBy: 'u_student_3', category: 'درجات', status: TicketStatus.resolved, createdAt: now.subtract(const Duration(days: 3)), messages: ['تم تحديث البيانات من النظام']),
  ];

  static final List<EmailTemplate> emailTemplates = [
    EmailTemplate(id: 'et1', name: 'ترحيب بالطالب الجديد', subject: 'مرحباً بك في المعهد الكندي', body: 'عزيزي {{name}}،\n\nيسعدنا انضمامك إلى عائلة المعهد الكندي. نتمنى لك رحلة دراسية موفقة.\n\nالإدارة الأكاديمية', category: 'طلاب'),
    EmailTemplate(id: 'et2', name: 'تذكير بدفع الرسوم', subject: 'تذكير: موعد سداد الرسوم قريب', body: 'عزيزي {{name}}،\n\nنذكركم بأن موعد سداد الرسوم هو {{date}}. يمكن الدفع مباشرة من داخل التطبيق.\n\nالفريق المالي', category: 'مالي'),
    EmailTemplate(id: 'et3', name: 'إعلان اختبار', subject: 'اختبار قادم: {{course}}', body: 'عزيزي {{name}}،\n\nيعلن المعهد عن اختبار {{course}} في {{date}}.الرجاء التحضير الجيد.\n\nقسم الدراسات', category: 'أكاديمي'),
    EmailTemplate(id: 'et4', name: 'رد على تذكرة دعم', subject: 'بخصوص طلبكم رقم {{ticket}}', body: 'عزيزي {{name}}،\n\nشكراً لتواصلكم معنا. تمت مراجعة طلبكم وسنوافيكم بالنتائج قريباً.\n\nالفريق التقني', category: 'تقني'),
  ];

  static final List<SentEmail> sentEmails = [
    SentEmail(id: 'se1', to: 'sara@ci.edu.eg', subject: 'تذكير: موعد سداد الرسوم قريب', body: 'نذكركم بأن موعد سداد الرسوم قريب.', sentAt: now.subtract(const Duration(days: 1)), sentBy: 'u_finance_1'),
    SentEmail(id: 'se2', to: 'student@ci.edu.eg', subject: 'اختبار قادم: قاعدة البيانات', body: 'الرجاء التحضير الجيد للاختبار.', sentAt: now.subtract(const Duration(days: 2)), sentBy: 'u_doctor_1'),
  ];


  static final List<Meeting> meetings = [
    Meeting(
      id: 'm1',
      title: 'شرح التطبيع - قاعدة البيانات',
      courseId: 'c1',
      doctorId: 'u_doctor_1',
      branch: Branch.zayed,
      room: 'CI-Normalization-Zayed',
      startsAt: now.add(const Duration(hours: 2)),
      durationMinutes: 60,
    ),
    Meeting(
      id: 'm2',
      title: 'مراجعة نظم التشغيل',
      courseId: 'c2',
      doctorId: 'u_doctor_1',
      branch: Branch.zayed,
      room: 'CI-OS-Review',
      startsAt: now.add(const Duration(days: 1, hours: 3)),
      durationMinutes: 90,
    ),
    Meeting(
      id: 'm3',
      title: 'شبكات الحاسوب - OSPF',
      courseId: 'c3',
      doctorId: 'u_doctor_3',
      branch: Branch.tagamo3,
      room: 'CI-OSPF-Tagamo',
      startsAt: now.add(const Duration(days: 2, hours: 1)),
      durationMinutes: 60,
    ),
  ];

  static final List<LectureVideo> lectureVideos = [
    LectureVideo(
      id: 'v1',
      courseId: 'c1',
      title: 'محاضرة 4 - التطبيع (Normalization)',
      description: 'شرح مفاهيم BCNF مع أمثلة تطبيقية',
      videoUrl: 'https://storage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4',
      uploadedBy: 'u_doctor_1',
      uploadedAt: now.subtract(const Duration(days: 3)),
      durationSeconds: 596,
    ),
    LectureVideo(
      id: 'v2',
      courseId: 'c2',
      title: 'جدولة العمليات - Round Robin',
      description: 'شرح خوارزميات الجدولة مع أمثلة',
      videoUrl: 'https://storage.googleapis.com/gtv-videos-bucket/sample/ElephantsDream.mp4',
      uploadedBy: 'u_doctor_1',
      uploadedAt: now.subtract(const Duration(days: 2)),
      durationSeconds: 653,
    ),
    LectureVideo(
      id: 'v3',
      courseId: 'c3',
      title: 'مبادئ OSPF',
      description: 'شرح بروتوكول التوجيه الداخلي',
      videoUrl: 'https://storage.googleapis.com/gtv-videos-bucket/sample/ForBiggerJoyrides.mp4',
      uploadedBy: 'u_doctor_3',
      uploadedAt: now.subtract(const Duration(days: 1)),
      durationSeconds: 15,
    ),
  ];

  static final List<VideoProgress> videoProgress = [
    VideoProgress(id: 'vp1', videoId: 'v1', studentId: 'u_student_1', watchedSeconds: 240, lastPositionSeconds: 240, updatedAt: now.subtract(const Duration(hours: 5))),
    VideoProgress(id: 'vp2', videoId: 'v1', studentId: 'u_student_2', watchedSeconds: 596, lastPositionSeconds: 596, completed: true, updatedAt: now.subtract(const Duration(hours: 2))),
    VideoProgress(id: 'vp3', videoId: 'v2', studentId: 'u_student_1', watchedSeconds: 120, lastPositionSeconds: 120, updatedAt: now.subtract(const Duration(days: 1))),
  ];

  static final List<QuizResult> quizResults = [
    QuizResult(id: 'qz1', studentId: 'u_student_1', courseId: 'c1', title: 'كويز التطبيع', score: 8, max: 10, date: now.subtract(const Duration(days: 20))),
    QuizResult(id: 'qz2', studentId: 'u_student_1', courseId: 'c1', title: 'كويز SQL', score: 9, max: 10, date: now.subtract(const Duration(days: 5))),
    QuizResult(id: 'qz3', studentId: 'u_student_2', courseId: 'c1', title: 'كويز التطبيع', score: 6, max: 10, date: now.subtract(const Duration(days: 20))),
    QuizResult(id: 'qz4', studentId: 'u_student_2', courseId: 'c1', title: 'كويز SQL', score: 8, max: 10, date: now.subtract(const Duration(days: 4))),
    QuizResult(id: 'qz5', studentId: 'u_student_3', courseId: 'c3', title: 'كويز OSPF', score: 7, max: 10, date: now.subtract(const Duration(days: 8))),
  ];

  static final List<DoctorAttendance> doctorAttendance = [
    DoctorAttendance(id: 'da1', doctorId: 'u_doctor_1', courseId: 'c1', date: now.subtract(const Duration(days: 2)), checkIn: DateTime(now.year, now.month, now.day, 9).subtract(const Duration(days: 2)), checkOut: DateTime(now.year, now.month, now.day, 11).subtract(const Duration(days: 2)), status: AttendanceStatus.present),
    DoctorAttendance(id: 'da2', doctorId: 'u_doctor_1', courseId: 'c2', date: now.subtract(const Duration(days: 1)), checkIn: DateTime(now.year, now.month, now.day, 11, 15).subtract(const Duration(days: 1)), checkOut: DateTime(now.year, now.month, now.day, 13).subtract(const Duration(days: 1)), status: AttendanceStatus.late),
    DoctorAttendance(id: 'da3', doctorId: 'u_doctor_2', courseId: 'c4', date: now.subtract(const Duration(days: 2)), status: AttendanceStatus.absent, note: 'ظروف طارئة'),
    DoctorAttendance(id: 'da4', doctorId: 'u_doctor_3', courseId: 'c3', date: now.subtract(const Duration(days: 3)), checkIn: DateTime(now.year, now.month, now.day, 10).subtract(const Duration(days: 3)), checkOut: DateTime(now.year, now.month, now.day, 12).subtract(const Duration(days: 3)), status: AttendanceStatus.present),
  ];

  static final List<Expense> expenses = [
    Expense(id: 'ex1', title: 'إيجار المقر الرئيسي', category: 'إيجار', amount: 42000, date: now.subtract(const Duration(days: 12)), note: 'فرع زايد'),
    Expense(id: 'ex2', title: 'رواتب المدرسين', category: 'رواتب', amount: 68000, date: now.subtract(const Duration(days: 9))),
    Expense(id: 'ex3', title: 'صيانة أجهزة المعمل', category: 'صيانة', amount: 5400, date: now.subtract(const Duration(days: 4))),
  ];

  static final List<InstituteAsset> assets = [
    InstituteAsset(id: 'as1', name: 'لابتوب طلابي', category: 'أجهزة', quantity: 24, requiredQuantity: 40, unit: 'جهاز', status: AssetStatus.low, note: 'يحتاج 16 جهازاً للتوسع'),
    InstituteAsset(id: 'as2', name: 'كرسي دراسي', category: 'أثاث', quantity: 86, requiredQuantity: 120, unit: 'كرسي', status: AssetStatus.needed, note: 'فرع التجمع'),
    InstituteAsset(id: 'as3', name: 'شاشة عرض', category: 'أجهزة', quantity: 12, requiredQuantity: 12, unit: 'شاشة', status: AssetStatus.available),
    InstituteAsset(id: 'as4', name: 'جهاز عرض بيانات', category: 'أجهزة', quantity: 4, requiredQuantity: 8, unit: 'جهاز', status: AssetStatus.ordered, note: 'تم الطلب'),
    InstituteAsset(id: 'as5', name: 'مايكروفون لاسلكي', category: 'أجهزة', quantity: 6, requiredQuantity: 6, unit: 'جهاز', status: AssetStatus.maintenance, nextMaintenance: now.add(const Duration(days: 12)), note: 'صيانة دورية للبطاريات'),
  ];

  static final List<ExpansionPlan> expansionPlans = [
    ExpansionPlan(id: 'pl1', title: 'توسيع فرع التجمع', target: 'زيادة السعة إلى 180 طالباً', budget: 250000, status: PlanStatus.active, dueDate: now.add(const Duration(days: 90)), note: 'تجهيز قاعتين ومعمل'),
    ExpansionPlan(id: 'pl2', title: 'معمل الذكاء الاصطناعي', target: 'إنشاء معمل تدريبي جديد', budget: 180000, status: PlanStatus.planning, dueDate: now.add(const Duration(days: 150))),
  ];

  static final List<HousingRecord> housing = [
    HousingRecord(id: 'ho1', studentId: 'u_student_1', university: 'جامعة القاهرة', residence: 'سكن المدينة', room: 'B-204', status: HousingStatus.confirmed, monthlyCost: 1800),
    HousingRecord(id: 'ho2', studentId: 'u_student_2', university: 'جامعة عين شمس', residence: 'سكن الجامعة', room: 'A-112', status: HousingStatus.issue, monthlyCost: 1500, note: 'مشكلة في العقد'),
  ];

  static final List<ProjectGroup> projectGroups = [
    ProjectGroup(
      id: 'pg1',
      name: 'المجموعة الأولى',
      courseId: 'c1',
      doctorId: 'u_doctor_1',
      branch: Branch.zayed,
      projectTitle: 'نظام إدارة مكتبة جامعية',
      description: 'تصميم قاعدة بيانات وتطبيق لإدارة الكتب والطلاب',
      memberIds: ['u_student_1', 'u_student_2'],
      status: ProjectStatus.active,
      createdAt: now.subtract(const Duration(days: 21)),
    ),
    ProjectGroup(
      id: 'pg2',
      name: 'المجموعة الثانية',
      courseId: 'c5',
      doctorId: 'u_doctor_1',
      branch: Branch.zayed,
      projectTitle: 'منصة تتبع مهام الفريق',
      memberIds: ['u_student_5'],
      status: ProjectStatus.review,
      createdAt: now.subtract(const Duration(days: 18)),
    ),
  ];

  static final List<ProjectMilestone> projectMilestones = [
    ProjectMilestone(id: 'pm1', groupId: 'pg1', title: 'تحليل المتطلبات', description: 'تحديد الجهات المستفيدة وحالات الاستخدام', progress: 100, status: MilestoneStatus.reviewed, feedback: 'تحليل واضح، واصلوا', dueDate: now.subtract(const Duration(days: 10)), updatedAt: now.subtract(const Duration(days: 9)), updatedBy: 'u_doctor_1'),
    ProjectMilestone(id: 'pm2', groupId: 'pg1', title: 'تصميم قاعدة البيانات', description: 'مخطط ER والجداول والعلاقات', progress: 70, status: MilestoneStatus.inProgress, dueDate: now.add(const Duration(days: 5)), updatedAt: now.subtract(const Duration(days: 2)), updatedBy: 'u_student_1'),
    ProjectMilestone(id: 'pm3', groupId: 'pg2', title: 'واجهة المستخدم', description: 'شاشات تسجيل الدخول والمهام', progress: 90, status: MilestoneStatus.submitted, feedback: 'يرجى تحسين تنقل الشاشات', dueDate: now.add(const Duration(days: 2)), updatedAt: now.subtract(const Duration(days: 1)), updatedBy: 'u_student_5'),
  ];

  static final List<GroupMessage> groupMessages = [
    GroupMessage(id: 'gm1', groupId: 'pg1', senderId: 'u_doctor_1', text: 'التزموا بموعد تسليم تصميم قاعدة البيانات يوم الخميس.', at: now.subtract(const Duration(hours: 8))),
    GroupMessage(id: 'gm2', groupId: 'pg1', senderId: 'u_student_1', text: 'تم تجهيز مخطط ER وسنرفعه غداً إن شاء الله.', at: now.subtract(const Duration(hours: 6))),
  ];

  /// Reusable permission groups seeded for the administrator. Any of them can
  /// be edited, removed or assigned to users from the permissions screen.
  static final List<AppNotification> notifications = [
    AppNotification(
      id: 'n_welcome',
      title: 'مرحباً بك في My CIC',
      body: 'المساعد الذكي كي جاهز للإجابة على أسئلتك في أي وقت.',
      type: AppNotificationType.system,
      createdAt: now.subtract(const Duration(minutes: 25)),
      route: '/ai',
    ),
    AppNotification(
      id: 'n_exam',
      title: 'اختبار قريب',
      body: 'قواعد البيانات المتقدمة · 21/12/2026 · 10:00 ص',
      type: AppNotificationType.academic,
      createdAt: now.subtract(const Duration(hours: 2)),
      targetRole: AppRole.student,
      route: '/exams',
    ),
    AppNotification(
      id: 'n_payment',
      title: 'تذكير بالدفع',
      body: 'لديك دفعة مستحقة خلال 5 أيام · 1500 ج.م',
      type: AppNotificationType.finance,
      createdAt: now.subtract(const Duration(hours: 5)),
      targetUserId: 'u_student_1',
      route: '/payments',
    ),
    AppNotification(
      id: 'n_doctor',
      title: 'حلول تحتاج مراجعة',
      body: 'طالبان سلّما إجابات اختبار قاعدة البيانات',
      type: AppNotificationType.academic,
      createdAt: now.subtract(const Duration(hours: 1)),
      targetRole: AppRole.doctor,
      route: '/submissions',
    ),
    AppNotification(
      id: 'n_ticket',
      title: 'تذكرة دعم جديدة',
      body: 'طالب يواجه مشكلة في تحميل الملزمة',
      type: AppNotificationType.ticket,
      createdAt: now.subtract(const Duration(hours: 3)),
      targetRole: AppRole.technical,
      route: '/tickets',
    ),
    AppNotification(
      id: 'n_admin',
      title: 'تقرير المتابعة الأسبوعي',
      body: 'راجع إحصائيات الحضور والتحصيل لهذا الأسبوع',
      type: AppNotificationType.system,
      createdAt: now.subtract(const Duration(hours: 6)),
      targetRole: AppRole.admin,
      route: '/progress-analytics',
    ),
    AppNotification(
      id: 'n_finance',
      title: 'فواتير متأخرة',
      body: 'يوجد 3 طلاب لديهم فواتير متأخرة تحتاج متابعة',
      type: AppNotificationType.finance,
      createdAt: now.subtract(const Duration(hours: 4)),
      targetRole: AppRole.finance,
      route: '/payments',
    ),
  ];

  static final List<PermissionGroup> permissionGroups = [
    PermissionGroup(
      id: 'pg_academic_supervisor',
      name: 'مشرف أكاديمي',
      description: 'متابعة تطور الطلاب ودرجاتهم وحضورهم وإدارة التسجيل في المواد.',
      permissions: const ['viewStudentProgress', 'viewAllGrades', 'manageStudentAttendance', 'viewAttendance', 'manageEnrollments', 'uploadMaterials'],
      createdAt: now.subtract(const Duration(days: 40)),
      updatedAt: now.subtract(const Duration(days: 40)),
    ),
    PermissionGroup(
      id: 'pg_finance_officer',
      name: 'مسؤول مالية',
      description: 'إدارة الفواتير والمدفوعات وإرسال التذكيرات المالية.',
      permissions: const ['managePayments', 'sendEmails', 'viewAttendance', 'manageOperations'],
      createdAt: now.subtract(const Duration(days: 38)),
      updatedAt: now.subtract(const Duration(days: 38)),
    ),
    PermissionGroup(
      id: 'pg_support_lead',
      name: 'قائد الدعم الفني',
      description: 'إدارة تذاكر الدعم والمستخدمين ومراجعة سجل النشاط.',
      permissions: const ['manageTickets', 'manageUsers', 'sendEmails', 'viewAuditLog'],
      createdAt: now.subtract(const Duration(days: 35)),
      updatedAt: now.subtract(const Duration(days: 35)),
    ),
    PermissionGroup(
      id: 'pg_content_editor',
      name: 'محرر محتوى',
      description: 'نشر الأخبار ورفع الملازم وإدارة المحاضرات والميتنجات.',
      permissions: const ['uploadMaterials', 'manageLectures', 'publishNews', 'manageMeetings'],
      createdAt: now.subtract(const Duration(days: 32)),
      updatedAt: now.subtract(const Duration(days: 32)),
    ),
    PermissionGroup(
      id: 'pg_activity_coordinator',
      name: 'منسق أنشطة ومشاريع',
      description: 'متابعة مجموعات المشاريع والميتنجات وحضور الطلاب.',
      permissions: const ['manageProjects', 'manageMeetings', 'viewAttendance', 'manageStudentAttendance'],
      createdAt: now.subtract(const Duration(days: 30)),
      updatedAt: now.subtract(const Duration(days: 30)),
    ),
  ];

  /// Student-to-course registrations. Doctors only see students registered in
  /// the courses they own.
  static final List<Enrollment> enrollments = [
    Enrollment(id: 'en1', studentId: 'u_student_1', courseId: 'c1', enrolledAt: now.subtract(const Duration(days: 42))),
    Enrollment(id: 'en2', studentId: 'u_student_2', courseId: 'c1', enrolledAt: now.subtract(const Duration(days: 42))),
    Enrollment(id: 'en3', studentId: 'u_student_5', courseId: 'c1', enrolledAt: now.subtract(const Duration(days: 41))),
    Enrollment(id: 'en4', studentId: 'u_student_1', courseId: 'c2', enrolledAt: now.subtract(const Duration(days: 42))),
    Enrollment(id: 'en5', studentId: 'u_student_5', courseId: 'c2', enrolledAt: now.subtract(const Duration(days: 40))),
    Enrollment(id: 'en6', studentId: 'u_student_1', courseId: 'c5', enrolledAt: now.subtract(const Duration(days: 42))),
    Enrollment(id: 'en7', studentId: 'u_student_2', courseId: 'c5', enrolledAt: now.subtract(const Duration(days: 42))),
    Enrollment(id: 'en8', studentId: 'u_student_1', courseId: 'c3', enrolledAt: now.subtract(const Duration(days: 39))),
    Enrollment(id: 'en9', studentId: 'u_student_5', courseId: 'c3', enrolledAt: now.subtract(const Duration(days: 39))),
    Enrollment(id: 'en10', studentId: 'u_student_1', courseId: 'c4', enrolledAt: now.subtract(const Duration(days: 42))),
    Enrollment(id: 'en11', studentId: 'u_student_3', courseId: 'c4', enrolledAt: now.subtract(const Duration(days: 42))),
    Enrollment(id: 'en12', studentId: 'u_student_4', courseId: 'c4', enrolledAt: now.subtract(const Duration(days: 41))),
    Enrollment(id: 'en13', studentId: 'u_student_3', courseId: 'c6', enrolledAt: now.subtract(const Duration(days: 41))),
    Enrollment(id: 'en14', studentId: 'u_student_4', courseId: 'c6', enrolledAt: now.subtract(const Duration(days: 41))),
  ];

  static final List<StudentAttendance> studentAttendance = _seedStudentAttendance();

  static final List<AuditLogEntry> auditLog = [
    AuditLogEntry(id: 'al1', actorId: 'u_admin_1', action: 'تهيئة النظام', details: 'تم إنشاء الحساب الإداري ومجموعات الصلاحيات الافتراضية', at: now.subtract(const Duration(days: 30))),
  ];

  static List<StudentAttendance> _seedStudentAttendance() {
    const statuses = [
      AttendanceStatus.present,
      AttendanceStatus.present,
      AttendanceStatus.late,
      AttendanceStatus.present,
      AttendanceStatus.absent,
      AttendanceStatus.present,
      AttendanceStatus.leave,
      AttendanceStatus.present,
      AttendanceStatus.absent,
      AttendanceStatus.present,
    ];
    final result = <StudentAttendance>[];
    var index = 0;
    for (final enrollment in enrollments) {
      for (var i = 0; i < 8; i++) {
        final status = statuses[(index + i * 3) % statuses.length];
        result.add(StudentAttendance(
          id: 'sa${++index}',
          studentId: enrollment.studentId,
          courseId: enrollment.courseId,
          date: now.subtract(Duration(days: i * 4 + 1)),
          status: status,
          note: status == AttendanceStatus.absent ? 'غياب بدون إذن' : '',
        ));
      }
    }
    return result;
  }
}
