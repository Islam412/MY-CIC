import 'package:flutter/material.dart';

import '../../core/enums.dart';
import '../../core/theme.dart';
import '../../core/translations.dart';
import '../../data/models.dart';
import 'widgets.dart';

class AttendanceSummary {
  final int total;
  final int present;
  final int late;
  final int absent;
  final int leave;
  final double hours;

  const AttendanceSummary({
    required this.total,
    required this.present,
    required this.late,
    required this.absent,
    required this.leave,
    required this.hours,
  });

  double get rate => total == 0 ? 0 : ((present + late) / total * 100).clamp(0, 100);
}

class AttendanceAnalytics {
  static AttendanceSummary summarize(List<DoctorAttendance> records) {
    return AttendanceSummary(
      total: records.length,
      present: records.where((r) => r.status == AttendanceStatus.present).length,
      late: records.where((r) => r.status == AttendanceStatus.late).length,
      absent: records.where((r) => r.status == AttendanceStatus.absent).length,
      leave: records.where((r) => r.status == AttendanceStatus.leave).length,
      hours: records.fold<double>(0, (sum, r) => sum + r.hours),
    );
  }

  static List<(String, int, int)> monthly(List<DoctorAttendance> records, {int months = 6}) {
    final now = DateTime.now();
    final result = <(String, int, int)>[];
    for (var i = months - 1; i >= 0; i--) {
      final month = DateTime(now.year, now.month - i);
      final inMonth = records.where((r) => r.date.year == month.year && r.date.month == month.month).toList();
      final attended = inMonth.where((r) => r.status == AttendanceStatus.present || r.status == AttendanceStatus.late).length;
      final missed = inMonth.where((r) => r.status == AttendanceStatus.absent || r.status == AttendanceStatus.leave).length;
      result.add(('${month.month}/${month.year % 100}', attended, missed));
    }
    return result;
  }
}

class AttendanceOverviewCharts extends StatelessWidget {
  final List<DoctorAttendance> records;

  const AttendanceOverviewCharts({super.key, required this.records});

  @override
  Widget build(BuildContext context) {
    final summary = AttendanceAnalytics.summarize(records);
    final slices = <(String, int, Color)>[
      (tx('حاضر'), summary.present, AppColors.success),
      (tx('متأخر'), summary.late, AppColors.gold),
      (tx('غائب'), summary.absent, AppColors.danger),
      (tx('إجازة'), summary.leave, AppColors.blue),
    ].where((s) => s.$2 > 0).toList();

    return Column(children: [
      Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(children: [
            const SectionTitle('توزيع حالات الحضور'),
            if (slices.isEmpty)
              const EmptyView(title: 'لا توجد سجلات حضور', icon: Icons.access_time_outlined)
            else
              SizedBox(
                height: 180,
                child: CustomPaint(painter: _AttendanceDonutPainter(slices)),
              ),
            const SizedBox(height: 10),
            Wrap(spacing: 12, runSpacing: 6, children: slices.map((s) => Row(mainAxisSize: MainAxisSize.min, children: [
                  Container(width: 9, height: 9, decoration: BoxDecoration(color: s.$3, borderRadius: BorderRadius.circular(3))),
                  const SizedBox(width: 5),
                  AppText('${tx(s.$1)} ${s.$2}', style: const TextStyle(fontSize: 10.5, color: AppColors.muted)),
                ])).toList()),
          ]),
        ),
      ),
      const SizedBox(height: 12),
      Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const SectionTitle('الحضور خلال آخر 6 أشهر'),
            ...AttendanceAnalytics.monthly(records).map((m) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Expanded(child: AppText(m.$1, style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800))),
                      AppText('${tx('حضور')} ${m.$2} · ${tx('غياب')} ${m.$3}', style: const TextStyle(fontSize: 10, color: AppColors.muted)),
                    ]),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: SizedBox(
                        height: 10,
                        child: Row(children: [
                          if (m.$2 > 0) Expanded(flex: m.$2, child: Container(color: AppColors.success)),
                          if (m.$3 > 0) Expanded(flex: m.$3, child: Container(color: AppColors.danger)),
                          if (m.$2 == 0 && m.$3 == 0) const Expanded(child: SizedBox()),
                        ]),
                      ),
                    ),
                  ]),
                )),
          ]),
        ),
      ),
    ]);
  }
}

class _AttendanceDonutPainter extends CustomPainter {
  final List<(String, int, Color)> slices;

  const _AttendanceDonutPainter(this.slices);

  @override
  void paint(Canvas canvas, Size size) {
    final total = slices.fold<int>(0, (sum, s) => sum + s.$2);
    if (total == 0) return;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width < size.height ? size.width / 2 - 8 : size.height / 2 - 8;
    var start = -3.141592653589793 / 2;
    for (final slice in slices) {
      final sweep = slice.$2 / total * 6.283185307179586;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        start,
        sweep,
        true,
        Paint()..color = slice.$3..style = PaintingStyle.stroke..strokeWidth = 26,
      );
      start += sweep;
    }
    final text = TextSpan(
      text: total.toString(),
      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: AppColors.text),
      children: [TextSpan(text: '\n${tx('سجل')}', style: const TextStyle(fontSize: 10, color: AppColors.muted))],
    );
    final textPainter = TextPainter(text: text, textAlign: TextAlign.center, textDirection: TextDirection.rtl)..layout();
    textPainter.paint(canvas, center - Offset(textPainter.width / 2, textPainter.height / 2));
  }

  @override
  bool shouldRepaint(covariant _AttendanceDonutPainter oldDelegate) => oldDelegate.slices != slices;
}
