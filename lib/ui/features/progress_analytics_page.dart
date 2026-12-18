import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/enums.dart';
import '../../core/theme.dart';
import '../../core/translations.dart';
import '../../data/models.dart';
import '../../services/progress_analytics_service.dart';
import '../../state/app_controller.dart';
import '../common/progress_charts.dart';
import '../common/qr_code_widget.dart';
import '../common/widgets.dart';

class ProgressAnalyticsPage extends ConsumerStatefulWidget {
  const ProgressAnalyticsPage({super.key});

  @override
  ConsumerState<ProgressAnalyticsPage> createState() => _ProgressAnalyticsPageState();
}

class _ProgressAnalyticsPageState extends ConsumerState<ProgressAnalyticsPage> {
  String? _studentId;
  String? _courseId;

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(appProvider);
    final me = s.currentUser!;
    final isStudent = me.role == AppRole.student;
    final students = isStudent ? [me] : s.users.where((u) => u.role == AppRole.student).toList();
    final courses = me.role == AppRole.doctor ? s.courses.where((c) => c.doctorId == me.id).toList() : s.courses;
    final studentId = isStudent ? me.id : (_studentId ?? students.firstOrNull?.id);
    final student = students.where((u) => u.id == studentId).cast<AppUser?>().firstOrNull;
    final filteredCourses = courses.where((c) => _courseId == null || c.id == _courseId).toList();
    final reports = studentId == null
        ? <CourseProgress>[]
        : filteredCourses.map((c) => _report(s, studentId, c)).toList();
    final overall = reports.isEmpty ? 0.0 : reports.map((r) => r.overall).reduce((a, b) => a + b) / reports.length;

    return ListView(
      padding: const EdgeInsets.only(bottom: 110),
      children: [
        PageHeader(
          title: 'التحليلات والتطور',
          subtitle: isStudent ? 'تابع تطورك في الامتحانات والكويدز والمحاضرات لكل مادة' : 'تابع مستوى الطلاب ومدى تحقيقهم للإنجازات في كل مادة',
        ),
        if (!isStudent && students.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
            child: DropdownButtonFormField<String>(
              initialValue: studentId,
              isExpanded: true,
              decoration: InputDecoration(labelText: tx('الطالب'), prefixIcon: const Icon(Icons.person_outline)),
              items: students.map((u) => DropdownMenuItem(value: u.id, child: AppText(userName(u), maxLines: 1, overflow: TextOverflow.ellipsis))).toList(),
              onChanged: (v) => setState(() => _studentId = v),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
            child: DropdownButtonFormField<String?>(
              initialValue: _courseId,
              isExpanded: true,
              decoration: InputDecoration(labelText: tx('المادة'), prefixIcon: const Icon(Icons.menu_book_outlined)),
              items: [
                const DropdownMenuItem<String?>(value: null, child: AppText('كل المواد')),
                ...courses.map((c) => DropdownMenuItem<String?>(value: c.id, child: AppText('${c.code} · ${tx(c.name)}', maxLines: 1, overflow: TextOverflow.ellipsis))),
              ],
              onChanged: (v) => setState(() => _courseId = v),
            ),
          ),
        ],
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth >= 640 ? 3 : 2;
              return GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: columns,
                childAspectRatio: columns == 3 ? 1.55 : 1.35,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                children: [
                  StatCard(label: 'التقييم الكلي', value: '${overall.toStringAsFixed(0)}%', icon: Icons.insights_outlined, color: ProgressAnalytics.achievementColor(overall), hint: ProgressAnalytics.achievementLabel(overall)),
                  StatCard(label: 'المواد المتابعة', value: '${reports.length}', icon: Icons.book_outlined, color: AppColors.blue),
                  StatCard(label: 'إجمالي الكويزات', value: '${reports.fold<int>(0, (sum, r) => sum + r.quizCount)}', icon: Icons.quiz_outlined, color: AppColors.gold),
                ],
              );
            },
          ),
        ),
        if (!isStudent) ...[
          const SectionTitle('ترتيب الطلاب حسب الإنجاز'),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
            child: Column(children: _leaderboard(s, students, courses).map((entry) {
              final u = entry.key;
              final value = entry.value;
              return Card(
                child: ListTile(
                  leading: CircleAvatar(backgroundColor: ProgressAnalytics.achievementColor(value).withValues(alpha: 0.14), child: Icon(Icons.emoji_events_outlined, color: ProgressAnalytics.achievementColor(value), size: 18)),
                  title: AppText(userName(u), style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
                  subtitle: AppText('${u.academicNumber ?? u.studentCode ?? ''} · ${ProgressAnalytics.achievementLabel(value)}', style: const TextStyle(fontSize: 10.5)),
                  trailing: AppText('${value.toStringAsFixed(0)}%', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w900, color: ProgressAnalytics.achievementColor(value))),
                  onTap: () => setState(() => _studentId = u.id),
                ),
              );
            }).toList()),
          ),
        ],
        const SectionTitle('التطور لكل مادة'),
        if (reports.isEmpty)
          const EmptyView(title: 'لا توجد بيانات كافية', message: 'ستظهر النتائج بعد إدخال درجات أو كويزات أو مشاهدة محاضرات', icon: Icons.analytics_outlined)
        else
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
            child: Column(
              children: reports.map((p) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Card(
                  child: ListTile(
                    leading: CircleAvatar(backgroundColor: AppColors.blue.withValues(alpha: 0.1), child: const Icon(Icons.trending_up, color: AppColors.blue, size: 19)),
                    title: AppText('${p.courseCode} · ${tx(p.courseName)}', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
                    subtitle: AppText('امتحانات ${p.examCount} · كويزات ${p.quizCount} · محاضرات ${p.lecturesLabel}', style: const TextStyle(fontSize: 10.5, color: AppColors.muted)),
                    trailing: StatusChip(p.achievement, p.achievementColor),
                    onTap: () {
                      if (student != null) _showCourseSheet(context, ref, p, student);
                    },
                  ),
                ),
                const SizedBox(height: 6),
                ProgressMetricBars(progress: p),
                const SizedBox(height: 6),
                ProgressLineChart(points: p.points),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: TextButton.icon(
                    onPressed: () {
                      if (student != null) _showCourseSheet(context, ref, p, student);
                    },
                    icon: const Icon(Icons.qr_code_2, size: 16),
                    label: const AppText('التفاصيل ورمز QR'),
                  ),
                ),
                const SizedBox(height: 10),
              ])).toList(),
            ),
          ),
      ],
    );
  }

  CourseProgress _report(AppState s, String studentId, Course course) => ProgressAnalytics.build(
        studentId: studentId,
        course: course,
        grades: s.grades,
        exams: s.exams,
        submissions: s.submissions,
        quizResults: s.quizResults,
        videos: s.lectureVideos,
        videoProgress: s.videoProgress,
      );

  List<MapEntry<AppUser, double>> _leaderboard(AppState s, List<AppUser> students, List<Course> courses) {
    final entries = students.map((u) {
      final values = courses.map((c) => _report(s, u.id, c).overall).toList();
      final value = values.isEmpty ? 0.0 : values.reduce((a, b) => a + b) / values.length;
      return MapEntry(u, value);
    }).toList();
    entries.sort((a, b) => b.value.compareTo(a.value));
    return entries;
  }

  void _showCourseSheet(BuildContext context, WidgetRef ref, CourseProgress progress, AppUser student) {
    final canEdit = ref.read(appProvider).currentUser?.role != AppRole.student;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(color: Theme.of(context).colorScheme.surface, borderRadius: const BorderRadius.vertical(top: Radius.circular(24))),
        clipBehavior: Clip.antiAlias,
        constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.92),
        child: ListView(
          padding: const EdgeInsets.only(bottom: 24),
          children: [
            Center(child: Container(width: 42, height: 4, margin: const EdgeInsets.only(top: 12), decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(4)))),
            PageHeader(
              title: '${userName(student)} · ${progress.courseCode}',
              subtitle: progress.courseName,
              actions: [StatusChip(progress.achievement, progress.achievementColor)],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
              child: Row(children: [
                Expanded(child: StatCard(label: 'الامتحانات', value: '${progress.examScore.toStringAsFixed(0)}%', icon: Icons.assignment_outlined, color: AppColors.blue)),
                const SizedBox(width: 8),
                Expanded(child: StatCard(label: 'الكويدز', value: '${progress.quizScore.toStringAsFixed(0)}%', icon: Icons.quiz_outlined, color: AppColors.gold)),
                const SizedBox(width: 8),
                Expanded(child: StatCard(label: 'المحاضرات', value: '${progress.lectureScore.toStringAsFixed(0)}%', icon: Icons.play_circle_outline, color: AppColors.teal)),
              ]),
            ),
            Padding(padding: const EdgeInsets.symmetric(horizontal: 14), child: ProgressLineChart(points: progress.points)),
            const SizedBox(height: 12),
            Padding(padding: const EdgeInsets.symmetric(horizontal: 14), child: ProgressMetricBars(progress: progress)),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: QrCodeCard(
                title: 'كود QR لتقرير الطالب',
                data: ProgressAnalytics.qrPayload(
                  progress: progress,
                  studentName: userName(student),
                  academicNumber: student.academicNumber ?? student.studentCode ?? student.id,
                ),
                caption: 'امسح الكود لعرض ملخص التطور والإنجاز لهذه المادة',
              ),
            ),
            if (canEdit) ...[
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: FilledButton.icon(
                    onPressed: () => _showQuizDialog(context, ref, progress, student),
                    icon: const Icon(Icons.add, size: 16),
                    label: const AppText('إضافة نتيجة كويز'),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _showQuizDialog(BuildContext context, WidgetRef ref, CourseProgress progress, AppUser student) {
    final title = TextEditingController();
    final score = TextEditingController();
    final max = TextEditingController(text: '10');
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const AppText('إضافة نتيجة كويز'),
        content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
          AppTextField(label: 'عنوان الكويز', controller: title),
          AppTextField(label: 'الدرجة', controller: score, keyboard: TextInputType.number),
          AppTextField(label: 'الدرجة القصوى', controller: max, keyboard: TextInputType.number),
        ])),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const AppText('إلغاء')),
          FilledButton(onPressed: () {
            if (title.text.trim().isEmpty) return;
            ref.read(appProvider.notifier).addQuizResult(QuizResult(
                  id: newId(),
                  studentId: student.id,
                  courseId: progress.courseId,
                  title: title.text.trim(),
                  score: double.tryParse(score.text) ?? 0,
                  max: double.tryParse(max.text) ?? 10,
                  date: DateTime.now(),
                ));
            Navigator.pop(context);
            showMessage(context, 'تم حفظ نتيجة الكويز');
          }, child: const AppText('حفظ')),
        ],
      ),
    );
  }
}
