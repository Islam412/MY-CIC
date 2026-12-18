import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/enums.dart';
import '../../core/locale_controller.dart';
import '../../core/theme.dart';
import '../../core/translations.dart';
import '../../state/app_controller.dart';
import '../common/widgets.dart';

class StudentProgressOverviewPage extends ConsumerWidget {
  const StudentProgressOverviewPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(appProvider);
    final students = s.users.where((u) => u.role == AppRole.student).toList();

    final rows = students.map((student) {
      final submissions = s.submissions.where((item) => item.studentId == student.id).toList();
      final grades = s.grades.where((g) => g.studentId == student.id).toList();
      final allMarks = <double>[
        ...grades.map((g) => g.max > 0 ? (g.value / g.max) * 100 : 0),
        ...submissions.map((item) => (item.grade ?? item.autoGrade ?? 0)),
      ].where((value) => value > 0).toList();
      final average = allMarks.isEmpty ? 0.0 : allMarks.reduce((a, b) => a + b) / allMarks.length;
      final watched = s.videoProgress.where((p) => p.studentId == student.id).toList();
      final actualSeconds = watched.fold<int>(0, (sum, p) => sum + p.actualSeconds);
      final completedLectures = watched.where((p) => p.completed).length;
      return (
        student: student,
        average: average,
        solved: submissions.length,
        actualSeconds: actualSeconds,
        completedLectures: completedLectures,
      );
    }).toList()..sort((a, b) => b.average.compareTo(a.average));

    return ListView(
      padding: const EdgeInsets.only(bottom: 110),
      children: [
        PageHeader(title: 'تطور الطلاب', subtitle: 'ملخص الدرجات وحلول الطلاب ومدة الاستماع الفعلي للمحاضرات'),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
          child: Row(children: [
            _stat('الطلاب', '${students.length}', Icons.people_outline, AppColors.blue),
            const SizedBox(width: 8),
            _stat('حلول مسلّمة', '${s.submissions.length}', Icons.rule_folder_outlined, AppColors.doctor),
            const SizedBox(width: 8),
            _stat('محاضرات مكتملة', '${s.videoProgress.where((p) => p.completed).length}', Icons.play_circle_outline, AppColors.success),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
          child: Column(children: rows.map((row) {
            return Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(children: [
                  CircleAvatar(
                    backgroundColor: AppColors.doctor.withValues(alpha: 0.12),
                    child: AppText(row.student.initials, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.doctor)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    AppText(userName(row.student), style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 5),
                    LinearProgressIndicator(value: (row.average / 100).clamp(0, 1), minHeight: 6, borderRadius: BorderRadius.circular(6)),
                    const SizedBox(height: 6),
                    AppText(
                      'المتوسط ${row.average.toStringAsFixed(0)}% · حلول: ${row.solved} · استماع فعلي: ${_duration(row.actualSeconds)} · محاضرات مكتملة: ${row.completedLectures}',
                      style: const TextStyle(fontSize: 10, color: AppColors.muted),
                    ),
                  ])),
                ]),
              ),
            );
          }).toList()),
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  Widget _stat(String label, String value, IconData icon, Color color) => Expanded(
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(children: [
              Icon(icon, color: color, size: 20),
              const SizedBox(height: 6),
              AppText(value, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: color)),
              AppText(label, style: const TextStyle(fontSize: 9.5, color: AppColors.muted)),
            ]),
          ),
        ),
      );

  String _duration(int seconds) {
    final h = seconds ~/ 3600;
    final m = (seconds % 3600) ~/ 60;
    if (appLocale.value.languageCode == 'en') return h > 0 ? '${h}h ${m}m' : '${m}m';
    return h > 0 ? '$hس $mد' : '$mد';
  }
}
