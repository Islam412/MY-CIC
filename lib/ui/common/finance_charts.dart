import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/enums.dart';
import '../../core/theme.dart';
import '../../core/translations.dart';
import '../../data/models.dart';

class FinanceMonth {
  final String label;
  final double income;
  final double expense;

  const FinanceMonth(this.label, this.income, this.expense);

  double get net => income - expense;
}

class FinanceCategory {
  final String label;
  final double value;
  final Color color;

  const FinanceCategory(this.label, this.value, this.color);
}

class FinanceAnalytics {
  static List<FinanceMonth> monthly(List<Payment> payments, List<Expense> expenses, {int months = 6}) {
    final now = DateTime.now();
    final result = <FinanceMonth>[];
    for (var i = months - 1; i >= 0; i--) {
      final month = DateTime(now.year, now.month - i);
      final income = payments
          .where((p) => p.status == PaymentStatus.paid && p.paidDate != null && p.paidDate!.year == month.year && p.paidDate!.month == month.month)
          .fold<double>(0, (sum, p) => sum + p.amount);
      final expense = expenses
          .where((e) => e.date.year == month.year && e.date.month == month.month)
          .fold<double>(0, (sum, e) => sum + e.amount);
      result.add(FinanceMonth('${month.month}/${month.year % 100}', income, expense));
    }
    return result;
  }

  static List<FinanceCategory> expenseCategories(List<Expense> expenses) {
    final palette = [AppColors.danger, AppColors.warning, AppColors.blue, AppColors.doctor, AppColors.teal, AppColors.gold, AppColors.success];
    final totals = <String, double>{};
    for (final e in expenses) {
      final key = e.category.trim().isEmpty ? 'مصروفات' : e.category.trim();
      totals[key] = (totals[key] ?? 0) + e.amount;
    }
    final sorted = totals.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    return sorted.asMap().entries.map((entry) => FinanceCategory(entry.value.key, entry.value.value, palette[entry.key % palette.length])).toList();
  }

  static double maxValue(List<FinanceMonth> months) {
    var max = 1.0;
    for (final m in months) {
      max = math.max(max, math.max(m.income, m.expense));
    }
    return max;
  }
}

class MonthlyBarsChart extends StatelessWidget {
  final List<FinanceMonth> months;

  const MonthlyBarsChart({super.key, required this.months});

  @override
  Widget build(BuildContext context) {
    if (months.isEmpty) return const SizedBox(height: 150);
    final max = FinanceAnalytics.maxValue(months);
    return Column(children: [
      SizedBox(
        height: 160,
        child: CustomPaint(painter: _BarsPainter(months, max), child: const SizedBox.expand()),
      ),
      const SizedBox(height: 6),
      Row(children: months.map((m) => Expanded(child: AppText(m.label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 9.5, color: AppColors.muted)))).toList()),
      const SizedBox(height: 8),
      const Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 18,
        runSpacing: 6,
        children: [
          _LegendDot(color: AppColors.success, label: 'الإيرادات'),
          _LegendDot(color: AppColors.danger, label: 'المصروفات'),
        ],
      ),
    ]);
  }
}

class ProfitLineChart extends StatelessWidget {
  final List<FinanceMonth> months;

  const ProfitLineChart({super.key, required this.months});

  @override
  Widget build(BuildContext context) {
    var running = 0.0;
    final values = months.map((m) {
      running += m.net;
      return running;
    }).toList();
    final max = values.isEmpty ? 1.0 : math.max(1.0, values.map((v) => v.abs()).reduce(math.max));
    return SizedBox(
      height: 150,
      child: CustomPaint(painter: _LinePainter(values, max), child: const SizedBox.expand()),
    );
  }
}

class ExpenseDonutChart extends StatelessWidget {
  final List<FinanceCategory> categories;

  const ExpenseDonutChart({super.key, required this.categories});

  @override
  Widget build(BuildContext context) {
    final total = categories.fold<double>(0, (sum, c) => sum + c.value);
    if (categories.isEmpty || total <= 0) {
      return const SizedBox(height: 150, child: Center(child: AppText('لا توجد مصروفات لعرضها', style: TextStyle(fontSize: 11, color: AppColors.muted))));
    }
    return Column(children: [
      SizedBox(
        height: 150,
        child: Stack(alignment: Alignment.center, children: [
          CustomPaint(painter: _DonutPainter(categories, total), child: const SizedBox.expand()),
          Column(mainAxisSize: MainAxisSize.min, children: [
            AppText('الإجمالي', style: const TextStyle(fontSize: 9.5, color: AppColors.muted)),
            AppText(total.toStringAsFixed(0), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: AppColors.text)),
          ]),
        ]),
      ),
      const SizedBox(height: 8),
      Wrap(
        spacing: 10,
        runSpacing: 6,
        alignment: WrapAlignment.center,
        children: categories.take(6).map((c) => Row(mainAxisSize: MainAxisSize.min, children: [
              Container(width: 8, height: 8, decoration: BoxDecoration(color: c.color, borderRadius: BorderRadius.circular(3))),
              const SizedBox(width: 5),
              AppText('${tx(c.label)} ${(c.value / total * 100).toStringAsFixed(0)}%', style: const TextStyle(fontSize: 9.5, color: AppColors.muted)),
            ])).toList(),
      ),
    ]);
  }
}

class FinanceOverviewCharts extends StatelessWidget {
  final List<Payment> payments;
  final List<Expense> expenses;

  const FinanceOverviewCharts({super.key, required this.payments, required this.expenses});

  @override
  Widget build(BuildContext context) {
    final months = FinanceAnalytics.monthly(payments, expenses);
    final categories = FinanceAnalytics.expenseCategories(expenses);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const AppText('الإيرادات مقابل المصروفات', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800)),
            const SizedBox(height: 4),
            const AppText('آخر 6 أشهر · بالجنيه المصري', style: TextStyle(fontSize: 10.5, color: AppColors.muted)),
            const SizedBox(height: 12),
            MonthlyBarsChart(months: months),
          ]),
        ),
      ),
      const SizedBox(height: 10),
      Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const AppText('تراكم صافي الربح', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800)),
            const SizedBox(height: 10),
            ProfitLineChart(months: months),
          ]),
        ),
      ),
      const SizedBox(height: 10),
      Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const AppText('توزيع المصروفات', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800)),
            const SizedBox(height: 10),
            ExpenseDonutChart(categories: categories),
          ]),
        ),
      ),
    ]);
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;
  const _LegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [
        Container(width: 9, height: 9, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(3))),
        const SizedBox(width: 5),
        AppText(label, style: const TextStyle(fontSize: 10.5, color: AppColors.muted)),
      ]);
}

class _BarsPainter extends CustomPainter {
  final List<FinanceMonth> months;
  final double max;

  const _BarsPainter(this.months, this.max);

  @override
  void paint(Canvas canvas, Size size) {
    final baseline = size.height - 4;
    final usable = baseline - 10;
    final axis = Paint()..color = AppColors.border;
    canvas.drawLine(Offset(0, baseline), Offset(size.width, baseline), axis);

    final groupWidth = size.width / months.length;
    final barWidth = math.min(18.0, groupWidth * 0.3);
    final incomePaint = Paint()..color = AppColors.success;
    final expensePaint = Paint()..color = AppColors.danger;

    for (var i = 0; i < months.length; i++) {
      final center = i * groupWidth + groupWidth / 2;
      final incomeHeight = (months[i].income / max) * usable;
      final expenseHeight = (months[i].expense / max) * usable;
      final radius = Radius.circular(4);
      if (incomeHeight > 0) {
        canvas.drawRRect(
          RRect.fromRectAndCorners(Rect.fromLTWH(center - barWidth - 2, baseline - incomeHeight, barWidth, incomeHeight), topLeft: radius, topRight: radius),
          incomePaint,
        );
      }
      if (expenseHeight > 0) {
        canvas.drawRRect(
          RRect.fromRectAndCorners(Rect.fromLTWH(center + 2, baseline - expenseHeight, barWidth, expenseHeight), topLeft: radius, topRight: radius),
          expensePaint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _BarsPainter oldDelegate) => oldDelegate.months != months || oldDelegate.max != max;
}

class _LinePainter extends CustomPainter {
  final List<double> values;
  final double max;

  const _LinePainter(this.values, this.max);

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;
    const padding = 8.0;
    final usableH = size.height - padding * 2;
    final usableW = size.width - padding * 2;
    final points = <Offset>[];
    for (var i = 0; i < values.length; i++) {
      final x = padding + (values.length == 1 ? usableW / 2 : i * usableW / (values.length - 1));
      final y = padding + usableH - ((values[i] + max) / (2 * max)) * usableH;
      points.add(Offset(x, y));
    }

    final area = Path()
      ..moveTo(points.first.dx, size.height - padding)
      ..lineTo(points.first.dx, points.first.dy);
    for (final p in points.skip(1)) {
      area.lineTo(p.dx, p.dy);
    }
    area
      ..lineTo(points.last.dx, size.height - padding)
      ..close();
    canvas.drawPath(area, Paint()..shader = const LinearGradient(colors: [Color(0x334F8EDB), Color(0x05FFFFFF)], begin: Alignment.topCenter, end: Alignment.bottomCenter).createShader(Rect.fromLTWH(0, 0, size.width, size.height)));

    final line = Paint()
      ..color = AppColors.blue
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (final p in points.skip(1)) {
      path.lineTo(p.dx, p.dy);
    }
    canvas.drawPath(path, line);
    for (final p in points) {
      canvas.drawCircle(p, 4, Paint()..color = AppColors.blue);
      canvas.drawCircle(p, 2, Paint()..color = Colors.white);
    }
  }

  @override
  bool shouldRepaint(covariant _LinePainter oldDelegate) => oldDelegate.values != values || oldDelegate.max != max;
}

class _DonutPainter extends CustomPainter {
  final List<FinanceCategory> categories;
  final double total;

  const _DonutPainter(this.categories, this.total);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2 - 10;
    var start = -math.pi / 2;
    for (final category in categories) {
      final sweep = (category.value / total) * math.pi * 2;
      if (sweep <= 0) continue;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        start + 0.015,
        math.max(0.01, sweep - 0.03),
        false,
        Paint()
          ..color = category.color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 18
          ..strokeCap = StrokeCap.round,
      );
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutPainter oldDelegate) => oldDelegate.categories != categories || oldDelegate.total != total;
}
