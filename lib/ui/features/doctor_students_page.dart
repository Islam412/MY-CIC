import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config.dart';
import '../../core/enums.dart';
import '../../core/permissions.dart';
import '../../core/theme.dart';
import '../../core/translations.dart';
import '../../data/models.dart';
import '../../services/progress_analytics_service.dart';
import '../../services/student_attendance_service.dart';
import '../../state/app_controller.dart';
import '../common/progress_charts.dart';
import '../common/widgets.dart';

class _StudentInsight {
  final AppUser student;
  final List<CourseProgress> reports;
  final StudentAttendanceSummary attendance;
  final double overall;
  final DateTime? latestActivity;

  const _StudentInsight({
    required this.student,
    required this.reports,
    required this.attendance,
    required this.overall,
    required this.latestActivity,
  });

  bool get atRisk =>
      (reports.isNotEmpty && overall < 50) ||
      (attendance.total >= 3 && attendance.attendanceRate < 70);
}

class DoctorStudentsPage extends ConsumerStatefulWidget {
  const DoctorStudentsPage({super.key});

  @override
  ConsumerState<DoctorStudentsPage> createState() => _DoctorStudentsPageState();
}

class _DoctorStudentsPageState extends ConsumerState<DoctorStudentsPage> {
  String? _courseId;
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(appProvider);
    final me = s.currentUser!;
    final owned = me.role == AppRole.doctor ? s.courses.where((c) => c.doctorId == me.id).toList() : s.courses;
    final courses = _courseId == null ? owned : owned.where((c) => c.id == _courseId).toList();
    final courseIds = courses.map((c) => c.id).toSet();
    final enrolledIds = s.enrollments
        .where((e) => e.active && courseIds.contains(e.courseId))
        .map((e) => e.studentId)
        .toSet();
    final query = _query.trim().toLowerCase();
    final students = s.users.where((u) {
      if (u.role != AppRole.student || !enrolledIds.contains(u.id)) return false;
      if (query.isEmpty) return true;
      return u.name.toLowerCase().contains(query) ||
          u.nameEn.toLowerCase().contains(query) ||
          u.email.toLowerCase().contains(query) ||
          (u.academicNumber ?? '').toLowerCase().contains(query);
    }).toList();
    final insights = students.map((u) => _insightFor(s, u, courses)).toList();
    final totalAttendance = StudentAttendanceAnalytics.summarize(s.studentAttendance.where((a) => enrolledIds.contains(a.studentId) && courseIds.contains(a.courseId)));
    final averageProgress = insights.isEmpty ? 0.0 : insights.map((i) => i.overall).reduce((a, b) => a + b) / insights.length;
    final atRisk = insights.where((i) => i.atRisk).length;
    final canManageAttendance = Permissions.can(me, Permission.manageStudentAttendance);
    final canManageEnrollments = Permissions.can(me, Permission.manageEnrollments);

    return ListView(
      padding: const EdgeInsets.only(bottom: 110),
      children: [
        PageHeader(
          title: 'طلابي',
          subtitle: me.role == AppRole.doctor
              ? 'الطلاب المسجلون في موادك: أحدث تطور، الحضور ونسبة الغياب'
              : 'متابعة الطلاب المسجلين في المواد: التطور والحضور والغياب',
          actions: [
            if (canManageEnrollments)
              IconButton(
                tooltip: tx('تسجيل طالب في مادة'),
                onPressed: () => _showEnrollmentDialog(context, ref),
                icon: const Icon(Icons.person_add_alt_1_outlined),
              ),
            if (canManageAttendance)
              IconButton(
                tooltip: tx('تسجيل حضور طالب'),
                onPressed: () => _showAttendanceDialog(context, ref),
                icon: const Icon(Icons.fact_check_outlined),
              ),
          ],
        ),
        SizedBox(
          height: 54,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 6, 20, 0),
            scrollDirection: Axis.horizontal,
            children: [
              ChoiceChip(
                label: const AppText('كل المواد'),
                selected: _courseId == null,
                onSelected: (_) => setState(() => _courseId = null),
              ),
              const SizedBox(width: 8),
              ...owned.map((c) {
                final count = s.enrollments.where((e) => e.courseId == c.id && e.active).length;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: AppText('${c.code} · $count'),
                    selected: _courseId == c.id,
                    onSelected: (_) => setState(() => _courseId = c.id),
                  ),
                );
              }),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
          child: TextField(
            onChanged: (v) => setState(() => _query = v),
            decoration: InputDecoration(hintText: tx('ابحث عن طالب بالاسم أو الرقم الأكاديمي...'), prefixIcon: Icon(Icons.search)),
          ),
        ),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, constraints) {
            final columns = constraints.maxWidth >= 900 ? 4 : 2;
            final width = (constraints.maxWidth - 40 - (columns - 1) * 8) / columns;
            final cards = [
              StatCard(label: 'الطلاب المسجلون', value: '${insights.length}', icon: Icons.groups_outlined, color: AppColors.blue),
              StatCard(label: 'متوسط التطور', value: '${averageProgress.toStringAsFixed(0)}%', icon: Icons.trending_up, color: ProgressAnalytics.achievementColor(averageProgress), hint: ProgressAnalytics.achievementLabel(averageProgress)),
              StatCard(label: 'نسبة الحضور', value: '${totalAttendance.attendanceRate.toStringAsFixed(0)}%', icon: Icons.fact_check_outlined, color: AppColors.success, hint: 'نسبة الغياب ${totalAttendance.absenceRate.toStringAsFixed(0)}%'),
              StatCard(label: 'يحتاجون متابعة', value: '$atRisk', icon: Icons.warning_amber_outlined, color: AppColors.danger),
            ];
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: cards.map((c) => SizedBox(width: width, child: c)).toList(),
              ),
            );
          },
        ),
        SectionTitle(
          'الطلاب المسجلون (${insights.length})',
          trailing: canManageEnrollments
              ? TextButton.icon(
                  onPressed: () => _showEnrollmentDialog(context, ref, presetCourseId: _courseId),
                  icon: const Icon(Icons.add, size: 16),
                  label: const AppText('تسجيل طالب'),
                )
              : null,
        ),
        if (insights.isEmpty)
          EmptyView(
            title: 'لا يوجد طلاب مسجلون',
            message: 'سجّل الطلاب في موادك لتظهر هنا متابعتهم وتطورهم ونسب الحضور.',
            icon: Icons.groups_2_outlined,
            action: canManageEnrollments
                ? FilledButton.icon(
                    onPressed: () => _showEnrollmentDialog(context, ref, presetCourseId: _courseId),
                    icon: const Icon(Icons.person_add_alt_1_outlined, size: 17),
                    label: const AppText('تسجيل طالب في مادة'),
                  )
                : null,
          )
        else
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
            child: Column(
              children: insights.map((insight) {
                final student = insight.student;
                final attendanceColor = insight.attendance.total == 0
                    ? AppColors.muted
                    : insight.attendance.attendanceRate >= 80
                        ? AppColors.success
                        : insight.attendance.attendanceRate >= 60
                            ? AppColors.warning
                            : AppColors.danger;
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: () => _showStudentDetails(context, ref, student.id, courses.map((c) => c.id).toList()),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(children: [
                            CircleAvatar(
                              backgroundColor: ProgressAnalytics.achievementColor(insight.overall).withValues(alpha: 0.14),
                              child: AppText(
                                student.initials,
                                style: TextStyle(color: ProgressAnalytics.achievementColor(insight.overall), fontWeight: FontWeight.w800, fontSize: 12),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                AppText(userName(student), style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800)),
                                AppText(
                                  '${student.academicNumber ?? student.studentCode ?? ''} · ${student.branch.label}',
                                  style: const TextStyle(fontSize: 10.5, color: AppColors.muted),
                                ),
                              ]),
                            ),
                            StatusChip(
                              insight.reports.isEmpty ? 'لا بيانات' : '${insight.overall.toStringAsFixed(0)}%',
                              insight.reports.isEmpty ? AppColors.muted : ProgressAnalytics.achievementColor(insight.overall),
                            ),
                          ]),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: [
                              StatusChip('الحضور ${insight.attendance.attendanceRate.toStringAsFixed(0)}%', attendanceColor),
                              StatusChip('الغياب ${insight.attendance.absenceRate.toStringAsFixed(0)}%', insight.attendance.absenceRate > 20 ? AppColors.danger : AppColors.muted),
                              if (insight.reports.isNotEmpty)
                                StatusChip(ProgressAnalytics.achievementLabel(insight.overall), ProgressAnalytics.achievementColor(insight.overall)),
                              ...insight.reports.map((r) => StatusChip('${r.courseCode} ${r.overall.toStringAsFixed(0)}%', AppColors.blue)),
                              if (insight.atRisk) const StatusChip('يحتاج متابعة', AppColors.danger),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(children: [
                            const Icon(Icons.update, size: 14, color: AppColors.muted),
                            const SizedBox(width: 5),
                            Expanded(
                              child: AppText(
                                insight.latestActivity == null ? 'لا يوجد نشاط مسجل بعد' : 'آخر تحديث: ${AppConfig.date(insight.latestActivity!)}',
                                style: const TextStyle(fontSize: 10.5, color: AppColors.muted),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 6),
                            const Icon(Icons.chevron_left, size: 18, color: AppColors.muted),
                          ]),
                        ],
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
      ],
    );
  }

  _StudentInsight _insightFor(AppState s, AppUser student, List<Course> courses) {
    final enrolled = s.enrollments.where((e) => e.studentId == student.id && e.active).map((e) => e.courseId).toSet();
    final relevant = courses.where((c) => enrolled.contains(c.id)).toList();
    final reports = relevant.map((c) => ProgressAnalytics.build(
          studentId: student.id,
          course: c,
          grades: s.grades,
          exams: s.exams,
          submissions: s.submissions,
          quizResults: s.quizResults,
          videos: s.lectureVideos,
          videoProgress: s.videoProgress,
        )).toList();
    final courseIds = relevant.map((c) => c.id).toSet();
    final attendanceRecords = s.studentAttendance.where((a) => a.studentId == student.id && courseIds.contains(a.courseId)).toList();
    final attendance = StudentAttendanceAnalytics.summarize(attendanceRecords);
    final overall = reports.isEmpty ? 0.0 : reports.map((r) => r.overall).reduce((a, b) => a + b) / reports.length;
    final dates = <DateTime>[
      ...attendanceRecords.map((a) => a.date),
      ...s.quizResults.where((q) => q.studentId == student.id && courseIds.contains(q.courseId)).map((q) => q.date),
      ...s.submissions.where((x) => x.studentId == student.id && s.exams.any((e) => e.id == x.examId && (courseIds.contains(e.courseId) || relevant.isEmpty))).map((x) => x.submittedAt),
      ...reports.expand((r) => r.points.map((p) => p.date)),
    ]..sort();
    return _StudentInsight(
      student: student,
      reports: reports,
      attendance: attendance,
      overall: overall,
      latestActivity: dates.isEmpty ? null : dates.last,
    );
  }

  void _showStudentDetails(BuildContext context, WidgetRef ref, String studentId, List<String> courseIds) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => Consumer(builder: (sheetContext, ref, _) {
        final s = ref.watch(appProvider);
        final me = s.currentUser!;
        final student = s.users.where((u) => u.id == studentId).cast<AppUser?>().firstOrNull;
        if (student == null) return const SizedBox.shrink();
        final courseSet = courseIds.toSet();
        final courses = s.courses.where((c) => courseSet.contains(c.id)).toList();
        final insight = _insightFor(s, student, courses);
        final canManageAttendance = Permissions.can(me, Permission.manageStudentAttendance);
        final canManageEnrollments = Permissions.can(me, Permission.manageEnrollments);
        final enrolledCourseIds = s.enrollments.where((e) => e.studentId == studentId && e.active).map((e) => e.courseId).toSet();
        final grades = s.grades.where((g) => g.studentId == studentId && courseSet.contains(g.courseId)).toList();
        final quizzes = s.quizResults.where((q) => q.studentId == studentId && courseSet.contains(q.courseId)).toList();
        final records = s.studentAttendance.where((a) => a.studentId == studentId && courseSet.contains(a.courseId)).toList()
          ..sort((a, b) => b.date.compareTo(a.date));

        return Container(
          constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(sheetContext).height * 0.92),
          decoration: BoxDecoration(
            color: Theme.of(sheetContext).colorScheme.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              const SizedBox(height: 10),
              Container(width: 42, height: 4, decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(4))),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 10, 8),
                child: Row(children: [
                  CircleAvatar(
                    backgroundColor: ProgressAnalytics.achievementColor(insight.overall).withValues(alpha: 0.14),
                    child: AppText(student.initials, style: TextStyle(color: ProgressAnalytics.achievementColor(insight.overall), fontWeight: FontWeight.w800, fontSize: 12)),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      AppText(userName(student), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                      AppText('${student.academicNumber ?? student.studentCode ?? ''} · ${student.branch.label} · ${student.department}', style: const TextStyle(fontSize: 10.5, color: AppColors.muted)),
                    ]),
                  ),
                  IconButton(tooltip: tx('إغلاق'), onPressed: () => Navigator.pop(sheetContext), icon: const Icon(Icons.close)),
                ]),
              ),
              const Divider(height: 1),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                  children: [
                    Row(children: [
                      Expanded(child: StatCard(label: 'التطور الكلي', value: '${insight.overall.toStringAsFixed(0)}%', icon: Icons.trending_up, color: ProgressAnalytics.achievementColor(insight.overall), hint: insight.reports.isEmpty ? 'لا بيانات' : ProgressAnalytics.achievementLabel(insight.overall))),
                      const SizedBox(width: 8),
                      Expanded(child: StatCard(label: 'نسبة الحضور', value: '${insight.attendance.attendanceRate.toStringAsFixed(0)}%', icon: Icons.fact_check_outlined, color: AppColors.success, hint: '${insight.attendance.attended}/${insight.attendance.total}')),
                      const SizedBox(width: 8),
                      Expanded(child: StatCard(label: 'نسبة الغياب', value: '${insight.attendance.absenceRate.toStringAsFixed(0)}%', icon: Icons.event_busy_outlined, color: AppColors.danger, hint: '${insight.attendance.absent} غياب')),
                    ]),
                    const SizedBox(height: 8),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          const SectionTitle('توزيع الحضور والغياب'),
                          _attendanceRow('حاضر', insight.attendance.present, insight.attendance.total, AppColors.success),
                          _attendanceRow('متأخر', insight.attendance.late, insight.attendance.total, AppColors.warning),
                          _attendanceRow('غائب', insight.attendance.absent, insight.attendance.total, AppColors.danger),
                          _attendanceRow('إجازة', insight.attendance.leave, insight.attendance.total, AppColors.blue),
                          if (insight.attendance.total == 0)
                            const Padding(
                              padding: EdgeInsets.only(top: 4),
                              child: AppText('لا توجد سجلات حضور لهذا الطالب بعد.', style: TextStyle(fontSize: 11, color: AppColors.muted)),
                            ),
                        ]),
                      ),
                    ),
                    const SizedBox(height: 6),
                    SectionTitle(
                      'المواد المسجل بها (${insight.reports.length})',
                      trailing: canManageEnrollments
                          ? TextButton.icon(
                              onPressed: () => _showEnrollmentDialog(context, ref, presetStudentId: studentId, presetCourseId: _courseId),
                              icon: const Icon(Icons.add, size: 15),
                              label: const AppText('إضافة مادة'),
                            )
                          : null,
                    ),
                    if (insight.reports.isEmpty)
                      const EmptyView(title: 'غير مسجل في مواد ضمن نطاق العرض', icon: Icons.menu_book_outlined)
                    else
                      ...insight.reports.map((report) {
                        final course = courses.where((c) => c.id == report.courseId).cast<Course?>().firstOrNull;
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Card(
                              child: ListTile(
                                leading: CircleAvatar(backgroundColor: AppColors.blue.withValues(alpha: 0.1), child: const Icon(Icons.menu_book_outlined, color: AppColors.blue, size: 18)),
                                title: AppText('${report.courseCode} · ${report.courseName}', style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800)),
                                subtitle: AppText('امتحانات ${report.examScore.toStringAsFixed(0)}% · كويزات ${report.quizScore.toStringAsFixed(0)}% · محاضرات ${report.lectureScore.toStringAsFixed(0)}%', style: const TextStyle(fontSize: 10.5, color: AppColors.muted)),
                                trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                                  StatusChip(report.achievement, report.achievementColor),
                                  if (canManageEnrollments && course != null)
                                    IconButton(
                                      tooltip: tx('إلغاء التسجيل في المادة'),
                                      icon: const Icon(Icons.person_remove_outlined, size: 17, color: AppColors.danger),
                                      onPressed: () async {
                                        final ok = await confirmAction(context, title: 'إلغاء تسجيل الطالب؟', message: 'سيتم إلغاء تسجيل ${userName(student)} من مادة ${course.name}.', danger: true);
                                        if (!ok || !context.mounted) return;
                                        final enrollment = s.enrollments.where((e) => e.studentId == studentId && e.courseId == course.id).cast<Enrollment?>().firstOrNull;
                                        if (enrollment != null) ref.read(appProvider.notifier).removeEnrollment(enrollment.id);
                                        showMessage(context, 'تم إلغاء التسجيل');
                                      },
                                    ),
                                ]),
                              ),
                            ),
                            const SizedBox(height: 4),
                            ProgressMetricBars(progress: report),
                            const SizedBox(height: 4),
                            ProgressLineChart(points: report.points),
                            const SizedBox(height: 10),
                          ],
                        );
                      }),
                    const SectionTitle('أحدث الدرجات والكويزات'),
                    if (grades.isEmpty && quizzes.isEmpty)
                      const EmptyView(title: 'لا توجد درجات أو كويزات مسجلة', icon: Icons.grading_outlined)
                    else
                      Card(
                        child: Column(
                          children: [
                            ...quizzes.take(4).map((q) => ListTile(
                                  dense: true,
                                  leading: const Icon(Icons.quiz_outlined, size: 18, color: AppColors.gold),
                                  title: AppText(q.title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                                  subtitle: AppText('كويز · ${AppConfig.date(q.date)}', style: const TextStyle(fontSize: 10, color: AppColors.muted)),
                                  trailing: AppText('${q.score.toStringAsFixed(0)}/${q.max.toStringAsFixed(0)}', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: q.percent >= 70 ? AppColors.success : AppColors.warning)),
                                )),
                            ...grades.take(4).map((g) {
                              final course = s.courses.where((c) => c.id == g.courseId).cast<Course?>().firstOrNull;
                              return ListTile(
                                dense: true,
                                leading: const Icon(Icons.assignment_outlined, size: 18, color: AppColors.blue),
                                title: AppText('${course?.code ?? ''} · ${g.term}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                                subtitle: AppText(g.remark.isEmpty ? 'درجة امتحان' : g.remark, style: const TextStyle(fontSize: 10, color: AppColors.muted)),
                                trailing: AppText('${g.value.toStringAsFixed(0)}/${g.max.toStringAsFixed(0)}', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: g.percent >= 70 ? AppColors.success : AppColors.warning)),
                              );
                            }),
                          ],
                        ),
                      ),
                    SectionTitle(
                      'سجل الحضور (${records.length})',
                      trailing: canManageAttendance
                          ? TextButton.icon(
                              onPressed: () => _showAttendanceDialog(context, ref, presetStudentId: studentId, presetCourseId: courseIds.length == 1 ? courseIds.first : null),
                              icon: const Icon(Icons.add, size: 15),
                              label: const AppText('تسجيل حضور'),
                            )
                          : null,
                    ),
                    if (records.isEmpty)
                      const EmptyView(title: 'لا توجد سجلات حضور', icon: Icons.access_time_outlined)
                    else
                      ...records.take(8).map((r) {
                        final course = s.courses.where((c) => c.id == r.courseId).cast<Course?>().firstOrNull;
                        final status = _attendanceStatusColor(r.status);
                        return Card(
                          margin: const EdgeInsets.only(bottom: 6),
                          child: ListTile(
                            dense: true,
                            leading: Icon(_attendanceStatusIcon(r.status), color: status, size: 19),
                            title: AppText('${AppConfig.date(r.date)} · ${course?.code ?? 'مادة'}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                            subtitle: r.note.isEmpty ? null : AppText(r.note, style: const TextStyle(fontSize: 10, color: AppColors.muted)),
                            trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                              StatusChip(r.status.label, status),
                              if (canManageAttendance) ...[
                                IconButton(
                                  tooltip: tx('تعديل'),
                                  icon: const Icon(Icons.edit_outlined, size: 17),
                                  onPressed: () => _showAttendanceDialog(context, ref, existing: r),
                                ),
                                IconButton(
                                  tooltip: tx('حذف'),
                                  icon: const Icon(Icons.delete_outline, size: 17, color: AppColors.danger),
                                  onPressed: () async {
                                    final ok = await confirmAction(context, title: 'حذف سجل الحضور؟', message: 'سيتم حذف هذا السجل نهائياً.', danger: true);
                                    if (ok) ref.read(appProvider.notifier).deleteStudentAttendance(r.id);
                                  },
                                ),
                              ],
                            ]),
                          ),
                        );
                      }),
                    if (enrolledCourseIds.isEmpty) const SizedBox.shrink(),
                  ],
                ),
              ),
            ],
          ),
        );
      }),
    );
  }

  Widget _attendanceRow(String label, int count, int total, Color color) {
    final ratio = total == 0 ? 0.0 : count / total;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(children: [
        SizedBox(width: 52, child: AppText(label, style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700))),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: ratio.clamp(0, 1),
              minHeight: 9,
              backgroundColor: color.withValues(alpha: 0.12),
              color: color,
            ),
          ),
        ),
        const SizedBox(width: 10),
        SizedBox(width: 58, child: AppText('$count (${(ratio * 100).toStringAsFixed(0)}%)', textAlign: TextAlign.end, style: const TextStyle(fontSize: 10.5, color: AppColors.muted, fontWeight: FontWeight.w700))),
      ]),
    );
  }

  Color _attendanceStatusColor(AttendanceStatus status) => switch (status) {
        AttendanceStatus.present => AppColors.success,
        AttendanceStatus.late => AppColors.warning,
        AttendanceStatus.absent => AppColors.danger,
        AttendanceStatus.leave => AppColors.blue,
      };

  IconData _attendanceStatusIcon(AttendanceStatus status) => switch (status) {
        AttendanceStatus.present => Icons.check_circle_outline,
        AttendanceStatus.late => Icons.access_time,
        AttendanceStatus.absent => Icons.event_busy_outlined,
        AttendanceStatus.leave => Icons.beach_access_outlined,
      };

  void _showAttendanceDialog(
    BuildContext context,
    WidgetRef ref, {
    StudentAttendance? existing,
    String? presetStudentId,
    String? presetCourseId,
  }) {
    final s = ref.read(appProvider);
    final me = s.currentUser!;
    final myCourses = me.role == AppRole.doctor ? s.courses.where((c) => c.doctorId == me.id).toList() : s.courses.toList();
    if (myCourses.isEmpty) {
      showMessage(context, 'لا توجد مواد متاحة', error: true);
      return;
    }
    final courseIds = myCourses.map((c) => c.id).toSet();
    final enrolledIds = s.enrollments.where((e) => e.active && courseIds.contains(e.courseId)).map((e) => e.studentId).toSet();
    final students = s.users.where((u) => u.role == AppRole.student && (existing == null ? enrolledIds.contains(u.id) : true)).toList();
    if (students.isEmpty) {
      showMessage(context, 'لا يوجد طلاب مسجلون بعد. سجّل طالباً في مادة أولاً.', error: true);
      return;
    }
    var studentId = existing?.studentId ?? (presetStudentId != null && students.any((u) => u.id == presetStudentId) ? presetStudentId : students.first.id);
    final initialCourse = existing?.courseId ?? presetCourseId;
    var courseId = initialCourse != null && myCourses.any((c) => c.id == initialCourse)
        ? initialCourse
        : (s.enrollments.where((e) => e.studentId == studentId && e.active && myCourses.any((c) => c.id == e.courseId)).map((e) => e.courseId).cast<String?>().firstOrNull ?? myCourses.first.id);
    var status = existing?.status ?? AttendanceStatus.present;
    var date = existing?.date ?? DateTime.now();
    final note = TextEditingController(text: existing?.note ?? '');
    final maxWidth = MediaQuery.sizeOf(context).width;

    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(builder: (dialogContext, setState) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: AppText(existing == null ? 'تسجيل حضور طالب' : 'تعديل سجل الحضور', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
          content: SizedBox(
            width: maxWidth > 520 ? 430 : maxWidth * 0.82,
            child: SingleChildScrollView(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                DropdownButtonFormField<String>(
                  initialValue: studentId,
                  decoration: InputDecoration(labelText: tx('الطالب'), prefixIcon: Icon(Icons.person_outline)),
                  items: students.map((u) => DropdownMenuItem(value: u.id, child: AppText(userName(u)))).toList(),
                  onChanged: existing == null
                      ? (v) => setState(() {
                            if (v == null) return;
                            studentId = v;
                            final enrolled = s.enrollments.where((e) => e.studentId == v && e.active && myCourses.any((c) => c.id == e.courseId)).map((e) => e.courseId).toList();
                            if (!enrolled.contains(courseId)) courseId = enrolled.isEmpty ? myCourses.first.id : enrolled.first;
                          })
                      : null,
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: courseId,
                  decoration: InputDecoration(labelText: tx('المادة'), prefixIcon: Icon(Icons.menu_book_outlined)),
                  items: myCourses.map((c) => DropdownMenuItem(value: c.id, child: AppText('${c.code} · ${c.name}'))).toList(),
                  onChanged: existing == null ? (v) => setState(() => courseId = v ?? courseId) : null,
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<AttendanceStatus>(
                  initialValue: status,
                  decoration: InputDecoration(labelText: tx('الحالة'), prefixIcon: Icon(Icons.fact_check_outlined)),
                  items: AttendanceStatus.values.map((v) => DropdownMenuItem(value: v, child: AppText(v.label))).toList(),
                  onChanged: (v) => setState(() => status = v ?? status),
                ),
                const SizedBox(height: 6),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: AppText('التاريخ: ${AppConfig.date(date)}', style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700)),
                  trailing: const Icon(Icons.calendar_month_outlined),
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: dialogContext,
                      firstDate: DateTime.now().subtract(const Duration(days: 365)),
                      lastDate: DateTime.now().add(const Duration(days: 30)),
                      initialDate: date,
                    );
                    if (picked != null) setState(() => date = picked);
                  },
                ),
                AppTextField(label: 'ملاحظة (اختياري)', controller: note, maxLines: 2),
              ]),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialogContext), child: const AppText('إلغاء')),
            FilledButton(
              onPressed: () {
                final record = StudentAttendance(
                  id: existing?.id ?? newId(),
                  studentId: studentId,
                  courseId: courseId,
                  date: date,
                  status: status,
                  note: note.text.trim(),
                );
                if (existing == null) {
                  ref.read(appProvider.notifier).addStudentAttendance(record);
                } else {
                  ref.read(appProvider.notifier).updateStudentAttendance(record);
                }
                Navigator.pop(dialogContext);
                showMessage(context, existing == null ? 'تم تسجيل حضور الطالب' : 'تم تحديث سجل الحضور');
              },
              child: const AppText('حفظ'),
            ),
          ],
        );
      }),
    );
  }

  void _showEnrollmentDialog(BuildContext context, WidgetRef ref, {String? presetStudentId, String? presetCourseId}) {
    final s = ref.read(appProvider);
    final me = s.currentUser!;
    final myCourses = me.role == AppRole.doctor ? s.courses.where((c) => c.doctorId == me.id).toList() : s.courses.toList();
    final students = s.users.where((u) => u.role == AppRole.student).toList();
    if (myCourses.isEmpty || students.isEmpty) {
      showMessage(context, 'لا توجد مواد أو طلاب متاحون', error: true);
      return;
    }
    var studentId = presetStudentId != null && students.any((u) => u.id == presetStudentId) ? presetStudentId : students.first.id;
    var courseId = presetCourseId != null && myCourses.any((c) => c.id == presetCourseId) ? presetCourseId : myCourses.first.id;
    final maxWidth = MediaQuery.sizeOf(context).width;

    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(builder: (dialogContext, setState) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const AppText('تسجيل طالب في مادة', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
          content: SizedBox(
            width: maxWidth > 520 ? 420 : maxWidth * 0.82,
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              DropdownButtonFormField<String>(
                initialValue: studentId,
                decoration: InputDecoration(labelText: tx('الطالب'), prefixIcon: Icon(Icons.person_outline)),
                items: students.map((u) => DropdownMenuItem(value: u.id, child: AppText('${userName(u)} · ${u.academicNumber ?? ''}'))).toList(),
                onChanged: (v) => setState(() => studentId = v ?? studentId),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: courseId,
                decoration: InputDecoration(labelText: tx('المادة'), prefixIcon: Icon(Icons.menu_book_outlined)),
                items: myCourses.map((c) => DropdownMenuItem(value: c.id, child: AppText('${c.code} · ${c.name}'))).toList(),
                onChanged: (v) => setState(() => courseId = v ?? courseId),
              ),
            ]),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialogContext), child: const AppText('إلغاء')),
            FilledButton(
              onPressed: () {
                if (s.enrollments.any((e) => e.studentId == studentId && e.courseId == courseId && e.active)) {
                  showMessage(dialogContext, 'الطالب مسجل بالفعل في هذه المادة', error: true);
                  return;
                }
                ref.read(appProvider.notifier).addEnrollment(Enrollment(
                      id: newId(),
                      studentId: studentId,
                      courseId: courseId,
                      enrolledAt: DateTime.now(),
                    ));
                Navigator.pop(dialogContext);
                showMessage(context, 'تم تسجيل الطالب في المادة');
              },
              child: const AppText('تسجيل'),
            ),
          ],
        );
      }),
    );
  }
}
