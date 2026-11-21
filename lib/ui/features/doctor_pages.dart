import 'package:flutter/material.dart';

import '../../core/translations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config.dart';
import '../../core/enums.dart';
import '../../core/theme.dart';
import '../../data/models.dart';
import '../../services/ai_service.dart';
import '../../state/app_controller.dart';
import '../common/widgets.dart';

class SubmissionsPage extends ConsumerStatefulWidget {
  const SubmissionsPage({super.key});

  @override
  ConsumerState<SubmissionsPage> createState() => _SubmissionsPageState();
}

class _SubmissionsPageState extends ConsumerState<SubmissionsPage> {
  int _filter = 0;

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(appProvider);
    final uid = s.currentUser!.id;
    final all = s.submissions.where((sub) {
      final exam = s.exams.firstWhere((e) => e.id == sub.examId, orElse: () => s.exams.first);
      return exam.createdBy == uid;
    }).toList();
    final items = all.where((sub) => _filter == 0 || (_filter == 1 && sub.status == SubmissionStatus.submitted) || (_filter == 2 && sub.status == SubmissionStatus.graded)).toList();
    final pending = all.where((x) => x.status != SubmissionStatus.graded).length;

    return ListView(
      padding: const EdgeInsets.only(bottom: 100),
      children: [
        PageHeader(
          title: 'حلول الطلاب',
          subtitle: 'راجع الإجابات وارصد الدرجات',
          actions: [
            if (pending > 0) StatusChip('$pending بانتظار التصحيح', AppColors.warning),
          ],
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: SegmentedButton<int>(
            segments: const [
              ButtonSegment(value: 0, label: AppText('الكل')),
              ButtonSegment(value: 1, label: AppText('جديدة')),
              ButtonSegment(value: 2, label: AppText('مصححة')),
            ],
            selected: {_filter},
            onSelectionChanged: (v) => setState(() => _filter = v.first),
          ),
        ),
        if (items.isEmpty)
          const EmptyView(title: 'لا توجد حلول بعد', message: 'ستظهر إجابات الطلاب هنا فور تسليمها', icon: Icons.rule_folder_outlined)
        else
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: Column(
              children: items.map((sub) {
                final student = s.users.firstWhere((u) => u.id == sub.studentId, orElse: () => s.users.first);
                final exam = s.exams.firstWhere((e) => e.id == sub.examId, orElse: () => s.exams.first);
                final course = s.courses.firstWhere((c) => c.id == exam.courseId, orElse: () => s.courses.first);
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Row(children: [
                        CircleAvatar(backgroundColor: AppColors.doctor.withValues(alpha: 0.12), child: AppText(student.initials, style: const TextStyle(color: AppColors.doctor, fontWeight: FontWeight.w800, fontSize: 12))),
                        const SizedBox(width: 10),
                        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          AppText(userName(student), style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800)),
                          AppText('${student.studentCode ?? ''} · ${course.code}', style: const TextStyle(fontSize: 11, color: AppColors.muted)),
                        ])),
                        StatusChip(
                          sub.needsManualReview ? 'مراجعة مقالية' : sub.autoGrade != null ? 'تصحيح آلي' : sub.status == SubmissionStatus.graded ? 'مصحح' : 'جديد',
                          sub.needsManualReview ? AppColors.warning : sub.status == SubmissionStatus.graded ? AppColors.success : AppColors.warning,
                        ),
                      ]),
                      const SizedBox(height: 12),
                      AppText(exam.title, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700)),
                      AppText('وقت التسليم: ${AppConfig.date(sub.submittedAt)}', style: const TextStyle(fontSize: 10.5, color: AppColors.muted)),
                      const SizedBox(height: 12),
                      Row(children: [
                        Expanded(child: OutlinedButton.icon(onPressed: () => _showAnswers(context, sub, exam), icon: const Icon(Icons.visibility_outlined, size: 16), label: const AppText('عرض الإجابات'))),
                        const SizedBox(width: 8),
                        Expanded(child: FilledButton.icon(onPressed: () => _grade(context, ref, sub, exam), icon: const Icon(Icons.grading_outlined, size: 16), label: AppText(sub.needsManualReview ? 'تصحيح مقالي' : sub.grade == null ? 'رصد الدرجة' : 'تعديل'))),
                      ]),
                      if (sub.autoGrade != null) ...[
                        const SizedBox(height: 8),
                        Row(children: [
                          const Icon(Icons.smart_toy_outlined, size: 14, color: AppColors.doctor),
                          const SizedBox(width: 6),
                          AppText('الدرجة الآلية: ${sub.autoGrade!.toStringAsFixed(0)}/${exam.totalMarks.toStringAsFixed(0)}', style: const TextStyle(fontSize: 11, color: AppColors.doctor, fontWeight: FontWeight.w700)),
                        ]),
                      ],
                      if (sub.grade != null) ...[
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(color: AppColors.success.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(10)),
                          child: Row(children: [
                            const Icon(Icons.check_circle, color: AppColors.success, size: 17),
                            const SizedBox(width: 8),
                            AppText('الدرجة: ${sub.grade!.toStringAsFixed(0)}/${exam.totalMarks.toStringAsFixed(0)}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.success)),
                          ]),
                        ),
                        if (sub.feedback.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 6), child: AppText(sub.feedback, style: const TextStyle(fontSize: 11, color: AppColors.muted))),
                      ],
                    ]),
                  ),
                );
              }).toList(),
            ),
          ),
      ],
    );
  }

  void _showAnswers(BuildContext context, ExamSubmission sub, Exam exam) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
      builder: (context) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.7,
        maxChildSize: 0.92,
        builder: (context, controller) => Padding(
          padding: const EdgeInsets.fromLTRB(22, 18, 22, 24),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            AppText(exam.title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
            const SizedBox(height: 14),
            Expanded(
              child: ListView.builder(
                controller: controller,
                itemCount: exam.questions.length,
                itemBuilder: (context, index) {
                  final q = exam.questions[index];
                  final answer = sub.answers[q.id] ?? 'بدون إجابة';
                  final correct = answer.trim().toLowerCase() == q.correctAnswer.trim().toLowerCase();
                  return Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: Padding(padding: const EdgeInsets.all(14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      AppText('${index + 1}. ${q.text}', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 8),
                      AppText('إجابة الطالب: $answer', style: TextStyle(fontSize: 12, color: correct ? AppColors.success : AppColors.danger)),
                      if (q.correctAnswer.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        AppText('الإجابة النموذجية: ${q.correctAnswer}', style: const TextStyle(fontSize: 11.5, color: AppColors.muted)),
                      ],
                    ])),
                  );
                },
              ),
            ),
          ]),
        ),
      ),
    );
  }

  void _grade(BuildContext context, WidgetRef ref, ExamSubmission sub, Exam exam) {
    final grade = TextEditingController(text: sub.grade?.toString() ?? '');
    final feedback = TextEditingController(text: sub.feedback);
    bool loading = false;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(builder: (context, setState) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const AppText('رصد الدرجة'),
          content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
            AppText('الدرجة القصوى: ${exam.totalMarks.toStringAsFixed(0)}', style: const TextStyle(fontSize: 12, color: AppColors.muted)),
            const SizedBox(height: 12),
            AppTextField(label: 'الدرجة', controller: grade, keyboard: TextInputType.number),
            AppTextField(label: 'ملاحظات للطالب', controller: feedback, maxLines: 3),
            const SizedBox(height: 4),
            OutlinedButton.icon(
              onPressed: loading
                  ? null
                  : () async {
                      setState(() => loading = true);
                      final reply = await AiService.instance.ask(
                        'اقترح ملاحظة تصحيحية مختصرة لهذه الإجابة: ${sub.answers.values.join(' | ')}',
                        AppRole.doctor,
                      );
                      if (context.mounted) setState(() => feedback.text = reply.text);
                      if (context.mounted) setState(() => loading = false);
                    },
              icon: loading ? const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.auto_awesome, size: 16),
              label: const AppText('اقتراح ملاحظة بالذكاء الاصطناعي'),
            ),
          ])),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const AppText('إلغاء')),
            FilledButton(onPressed: () {
              final value = double.tryParse(grade.text) ?? 0;
              if (value < 0 || value > exam.totalMarks) {
                showMessage(context, 'الدرجة يجب أن تكون بين 0 و ${exam.totalMarks.toStringAsFixed(0)}', error: true);
                return;
              }
              ref.read(appProvider.notifier).gradeSubmission(sub.id, value, feedback.text.trim());
              Navigator.pop(context);
              showMessage(context, 'تم حفظ الدرجة وإضافتها لسجل الطالب');
            }, child: const AppText('حفظ')),
          ],
        );
      }),
    );
  }
}
