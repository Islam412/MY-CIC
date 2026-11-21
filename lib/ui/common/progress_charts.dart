import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../core/translations.dart';
import '../../services/progress_analytics_service.dart';
import 'widgets.dart';

class ProgressLineChart extends StatelessWidget {
  final List<ProgressPoint> points;

  const ProgressLineChart({super.key, required this.points});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          const SectionTitle('منحنى التطور'),
          const SizedBox(height: 4),
          if (points.isEmpty)
            const EmptyView(
              title: 'لا توجد نقاط بيانات بعد',
              message: 'ستظهر النقاط بعد إدخال درجات أو كويزات أو مشاهدة محاضرات',
              icon: Icons.show_chart,
            )
          else ...[
            SizedBox(
              height: 190,
              child: CustomPaint(painter: _ProgressLinePainter(points)),
            ),
            const SizedBox(height: 6),
            Row(children: [
              AppText('${points.length} نقطة', style: const TextStyle(fontSize: 10.5, color: AppColors.muted)),
              const Spacer(),
              AppText('آخر تقييم: ${points.last.overall.toStringAsFixed(0)}%', style: const TextStyle(fontSize: 10.5, color: AppColors.navy, fontWeight: FontWeight.w800)),
            ]),
          ],
          const SizedBox(height: 8),
          Wrap(spacing: 14, runSpacing: 6, children: const [
            _Legend(color: AppColors.blue, label: 'الامتحانات'),
            _Legend(color: AppColors.gold, label: 'الكويدز'),
            _Legend(color: AppColors.teal, label: 'المحاضرات'),
            _Legend(color: AppColors.navy, label: 'الإجمالي'),
          ]),
        ]),
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  final Color color;
  final String label;

  const _Legend({required this.color, required this.label});

  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [
        Container(width: 9, height: 9, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(3))),
        const SizedBox(width: 5),
        AppText(label, style: const TextStyle(fontSize: 10.5, color: AppColors.muted)),
      ]);
}

class ProgressMetricBars extends StatelessWidget {
  final CourseProgress progress;

  const ProgressMetricBars({super.key, required this.progress});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const SectionTitle('مؤشرات الإنجاز'),
          _bar('الامتحانات', progress.examScore, AppColors.blue, '${progress.examCount} امتحان'),
          _bar('الكويدز', progress.quizScore, AppColors.gold, '${progress.quizCount} كويز'),
          _bar('سماع المحاضرات', progress.lectureScore, AppColors.teal, '${progress.lecturesLabel} محاضرة'),
          _bar('التقييم الكلي', progress.overall, AppColors.navy, progress.achievement),
        ]),
      ),
    );
  }

  Widget _bar(String label, double value, Color color, String hint) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(child: AppText(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800))),
            AppText('${value.toStringAsFixed(0)}%', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: color)),
          ]),
          const SizedBox(height: 5),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(value: (value / 100).clamp(0, 1), minHeight: 9, backgroundColor: AppColors.border, color: color),
          ),
          const SizedBox(height: 3),
          AppText(hint, style: const TextStyle(fontSize: 10, color: AppColors.muted)),
        ]),
      );
}

class _ProgressLinePainter extends CustomPainter {
  final List<ProgressPoint> points;

  const _ProgressLinePainter(this.points);

  @override
  void paint(Canvas canvas, Size size) {
    const left = 34.0;
    const right = 12.0;
    const top = 12.0;
    const bottom = 26.0;
    final chartW = size.width - left - right;
    final chartH = size.height - top - bottom;
    if (chartW <= 0 || chartH <= 0) return;

    final gridPaint = Paint()..color = AppColors.border;
    final labelPaint = Paint()..color = AppColors.muted;
    for (var i = 0; i <= 4; i++) {
      final y = top + chartH * i / 4;
      canvas.drawLine(Offset(left, y), Offset(size.width - right, y), gridPaint..strokeWidth = 0.7);
    }

    final textStyle = TextStyle(fontSize: 9, color: labelPaint.color);
    for (var i = 0; i <= 4; i++) {
      final value = 100 - i * 25;
      final y = top + chartH * i / 4 - 6;
      _text(canvas, '$value', Offset(2, y), textStyle);
    }

    if (points.isEmpty) return;
    double xFor(int index) => points.length == 1 ? left + chartW / 2 : left + chartW * index / (points.length - 1);
    double yFor(double value) => top + chartH * (1 - (value.clamp(0, 100) / 100));

    final step = points.length <= 6 ? 1 : (points.length / 5).ceil();
    for (var i = 0; i < points.length; i += step) {
      _text(canvas, points[i].label, Offset(xFor(i) - 13, size.height - 18), textStyle);
    }

    final area = Path();
    for (var i = 0; i < points.length; i++) {
      final offset = Offset(xFor(i), yFor(points[i].overall));
      if (i == 0) {
        area.moveTo(offset.dx, offset.dy);
      } else {
        area.lineTo(offset.dx, offset.dy);
      }
    }
    area.lineTo(xFor(points.length - 1), top + chartH);
    area.lineTo(xFor(0), top + chartH);
    area.close();
    canvas.drawPath(
      area,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.navy.withValues(alpha: 0.18), AppColors.navy.withValues(alpha: 0)],
        ).createShader(Rect.fromLTWH(left, top, chartW, chartH)),
    );

    _line(canvas, points, xFor, yFor, (p) => p.exam, AppColors.blue, 2);
    _line(canvas, points, xFor, yFor, (p) => p.quiz, AppColors.gold, 2);
    _line(canvas, points, xFor, yFor, (p) => p.lecture, AppColors.teal, 2);
    _line(canvas, points, xFor, yFor, (p) => p.overall, AppColors.navy, 3);
  }

  void _line(
    Canvas canvas,
    List<ProgressPoint> points,
    double Function(int) xFor,
    double Function(double) yFor,
    double Function(ProgressPoint) valueFor,
    Color color,
    double stroke,
  ) {
    final path = Path();
    for (var i = 0; i < points.length; i++) {
      final offset = Offset(xFor(i), yFor(valueFor(points[i])));
      if (i == 0) {
        path.moveTo(offset.dx, offset.dy);
      } else {
        path.lineTo(offset.dx, offset.dy);
      }
    }
    canvas.drawPath(path, Paint()..color = color..strokeWidth = stroke..style = PaintingStyle.stroke..strokeCap = StrokeCap.round..strokeJoin = StrokeJoin.round);
    for (var i = 0; i < points.length; i++) {
      canvas.drawCircle(Offset(xFor(i), yFor(valueFor(points[i]))), stroke + 0.6, Paint()..color = color);
    }
  }

  void _text(Canvas canvas, String text, Offset offset, TextStyle style) {
    final span = TextSpan(text: text, style: style);
    final painter = TextPainter(text: span, textDirection: TextDirection.ltr)..layout();
    painter.paint(canvas, offset);
  }

  @override
  bool shouldRepaint(covariant _ProgressLinePainter oldDelegate) => oldDelegate.points != points;
}
