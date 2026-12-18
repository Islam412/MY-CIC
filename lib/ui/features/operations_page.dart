import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config.dart';
import '../../core/enums.dart';
import '../../core/theme.dart';
import '../../core/translations.dart';
import '../../data/models.dart';
import '../../state/app_controller.dart';
import '../common/finance_charts.dart';
import '../common/qr_code_widget.dart';
import '../common/widgets.dart';

class OperationsPage extends ConsumerWidget {
  const OperationsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(appProvider);
    final controller = ref.read(appProvider.notifier);
    final income = s.payments.where((p) => p.status == PaymentStatus.paid).fold<double>(0, (sum, p) => sum + p.amount);
    final expected = s.payments.fold<double>(0, (sum, p) => sum + p.amount);
    final outstanding = s.payments.where((p) => p.status != PaymentStatus.paid).fold<double>(0, (sum, p) => sum + p.amount);
    final expenses = s.expenses.fold<double>(0, (sum, e) => sum + e.amount);
    final net = income - expenses;
    final collectionRate = expected == 0 ? 0.0 : income / expected * 100;
    final profitMargin = income == 0 ? 0.0 : net / income * 100;

    final departments = <String, Map<String, int>>{};
    for (final a in s.assets) {
      final d = departments.putIfAbsent(a.category, () => {'gap': 0, 'maintenance': 0, 'missing': 0, 'ordered': 0, 'items': 0});
      d['items'] = d['items']! + 1;
      if (a.gap > 0) d['gap'] = d['gap']! + a.gap;
      if (a.status == AssetStatus.maintenance) d['maintenance'] = d['maintenance']! + 1;
      if (a.status == AssetStatus.needed || a.gap > 0) d['missing'] = d['missing']! + 1;
      if (a.status == AssetStatus.ordered) d['ordered'] = d['ordered']! + 1;
    }
    final sortedDepartments = departments.entries.toList()..sort((a, b) => b.value['gap']!.compareTo(a.value['gap']!));
    final accountingPayload = jsonEncode({
      'type': 'accounting_report',
      'income': income.round(),
      'expenses': expenses.round(),
      'net': net.round(),
      'outstanding': outstanding.round(),
      'collectionRate': collectionRate.round(),
      'profitMargin': profitMargin.round(),
      'departments': sortedDepartments.map((d) => {'name': d.key, 'gap': d.value['gap'], 'maintenance': d.value['maintenance']}).toList(),
    });

    Widget money(String label, double value, Color color) => Card(
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Icon(value >= 0 ? Icons.trending_up : Icons.trending_down, color: color, size: 20),
              const SizedBox(height: 6),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: AppText('${value.toStringAsFixed(0)} ${tx('ج.م')}', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: color)),
              ),
              AppText(label, style: const TextStyle(fontSize: 10, color: AppColors.muted), maxLines: 1, overflow: TextOverflow.ellipsis),
            ]),
          ),
        );

    Widget input(TextEditingController c, String label, {TextInputType type = TextInputType.text}) =>
        Padding(padding: const EdgeInsets.only(bottom: 10), child: AppTextField(label: label, controller: c, keyboard: type));

    void expenseDialog() {
      final title = TextEditingController();
      final category = TextEditingController(text: 'مصروفات');
      final amount = TextEditingController();
      final note = TextEditingController();
      showDialog(context: context, builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const AppText('إضافة مصروف'),
        content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
          input(title, 'البيان'), input(category, 'الفئة'), input(amount, 'المبلغ', type: TextInputType.number), input(note, 'ملاحظة'),
        ])),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const AppText('إلغاء')),
          FilledButton(onPressed: () {
            final value = double.tryParse(amount.text) ?? 0;
            if (title.text.trim().isEmpty || value <= 0) return;
            controller.addExpense(Expense(id: newId(), title: title.text.trim(), category: category.text.trim(), amount: value, date: DateTime.now(), note: note.text.trim()));
            Navigator.pop(context);
          }, child: const AppText('حفظ')),
        ],
      ));
    }

    void assetDialog() {
      final name = TextEditingController();
      final category = TextEditingController(text: 'أجهزة');
      final quantity = TextEditingController(text: '0');
      final required = TextEditingController(text: '0');
      final unit = TextEditingController(text: 'وحدة');
      var status = AssetStatus.needed;
      DateTime? nextMaintenance;
      showDialog(context: context, builder: (context) => StatefulBuilder(builder: (context, setState) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const AppText('إضافة متطلب'),
        content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
          input(name, 'اسم المتطلب'), input(category, 'الفئة'), input(quantity, 'المتوفر', type: TextInputType.number), input(required, 'المطلوب', type: TextInputType.number), input(unit, 'الوحدة'),
          ListTile(contentPadding: EdgeInsets.zero, title: AppText(nextMaintenance == null ? 'موعد الصيانة (اختياري)' : 'الصيانة: ${AppConfig.date(nextMaintenance!)}'), trailing: const Icon(Icons.calendar_month_outlined), onTap: () async {
            final picked = await showDatePicker(context: context, firstDate: DateTime.now(), lastDate: DateTime.now().add(const Duration(days: 730)), initialDate: DateTime.now().add(const Duration(days: 30)));
            if (picked != null) setState(() => nextMaintenance = picked);
          }),
          DropdownButtonFormField<AssetStatus>(initialValue: status, decoration: InputDecoration(labelText: tx('الحالة')), items: AssetStatus.values.map((v) => DropdownMenuItem(value: v, child: AppText(v.label))).toList(), onChanged: (v) => setState(() => status = v ?? status)),
        ])),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const AppText('إلغاء')),
          FilledButton(onPressed: () {
            if (name.text.trim().isEmpty) return;
            controller.addAsset(InstituteAsset(id: newId(), name: name.text.trim(), category: category.text.trim(), quantity: int.tryParse(quantity.text) ?? 0, requiredQuantity: int.tryParse(required.text) ?? 0, unit: unit.text.trim(), status: status, nextMaintenance: nextMaintenance));
            Navigator.pop(context);
          }, child: const AppText('حفظ')),
        ],
      )));
    }

    void planDialog() {
      final title = TextEditingController();
      final target = TextEditingController();
      final budget = TextEditingController();
      final note = TextEditingController();
      var due = DateTime.now().add(const Duration(days: 90));
      showDialog(context: context, builder: (context) => StatefulBuilder(builder: (context, setState) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const AppText('خطة توسع جديدة'),
        content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
          input(title, 'عنوان الخطة'), input(target, 'الهدف'), input(budget, 'الميزانية', type: TextInputType.number), input(note, 'ملاحظة'),
          ListTile(contentPadding: EdgeInsets.zero, title: AppText('الموعد: ${AppConfig.date(due)}'), trailing: const Icon(Icons.calendar_month_outlined), onTap: () async {
            final picked = await showDatePicker(context: context, firstDate: DateTime.now(), lastDate: DateTime.now().add(const Duration(days: 1200)), initialDate: due);
            if (picked != null) setState(() => due = picked);
          }),
        ])),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const AppText('إلغاء')),
          FilledButton(onPressed: () {
            if (title.text.trim().isEmpty) return;
            controller.addPlan(ExpansionPlan(id: newId(), title: title.text.trim(), target: target.text.trim(), budget: double.tryParse(budget.text) ?? 0, dueDate: due, note: note.text.trim()));
            Navigator.pop(context);
          }, child: const AppText('حفظ')),
        ],
      )));
    }

    void housingDialog() {
      final students = s.users.where((u) => u.role == AppRole.student).toList();
      String? studentId = students.isEmpty ? null : students.first.id;
      final university = TextEditingController();
      final residence = TextEditingController();
      final room = TextEditingController();
      final cost = TextEditingController();
      var status = HousingStatus.pending;
      showDialog(context: context, builder: (context) => StatefulBuilder(builder: (context, setState) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const AppText('بيانات سكن جامعي'),
        content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
          DropdownButtonFormField<String>(initialValue: studentId, decoration: InputDecoration(labelText: tx('الطالب')), items: students.map((u) => DropdownMenuItem(value: u.id, child: AppText(userName(u)))).toList(), onChanged: (v) => setState(() => studentId = v)),
          const SizedBox(height: 10),
          input(university, 'الجامعة'), input(residence, 'السكن'), input(room, 'الغرفة'), input(cost, 'التكلفة الشهرية', type: TextInputType.number),
          DropdownButtonFormField<HousingStatus>(initialValue: status, decoration: InputDecoration(labelText: tx('الحالة')), items: HousingStatus.values.map((v) => DropdownMenuItem(value: v, child: AppText(v.label))).toList(), onChanged: (v) => setState(() => status = v ?? status)),
        ])),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const AppText('إلغاء')),
          FilledButton(onPressed: () {
            if (studentId == null || university.text.trim().isEmpty) return;
            controller.addHousing(HousingRecord(id: newId(), studentId: studentId!, university: university.text.trim(), residence: residence.text.trim(), room: room.text.trim(), status: status, monthlyCost: double.tryParse(cost.text) ?? 0));
            Navigator.pop(context);
          }, child: const AppText('حفظ')),
        ],
      )));
    }

    return DefaultTabController(
      length: 4,
      child: ListView(
        padding: const EdgeInsets.only(bottom: 110),
        children: [
          const PageHeader(title: 'إدارة المعهد', subtitle: 'الربح والخسارة، المتطلبات، خطط التوسع، وأحوال الطلاب والسكن'),
          TabBar(isScrollable: true, tabs: [
            Tab(icon: Icon(Icons.account_balance_wallet_outlined, size: 18), text: tx('مالي')),
            Tab(icon: Icon(Icons.inventory_2_outlined, size: 18), text: tx('متطلبات')),
            Tab(icon: Icon(Icons.expand_more_outlined, size: 18), text: tx('توسع')),
            Tab(icon: Icon(Icons.bed_outlined, size: 18), text: tx('سكن وطلاب')),
          ]),
          SizedBox(height: 640, child: TabBarView(children: [
            Padding(padding: const EdgeInsets.fromLTRB(20, 14, 20, 0), child: ListView(children: [
              Row(children: [
                Expanded(child: money('إيرادات محصلة', income, AppColors.success)),
                const SizedBox(width: 8),
                Expanded(child: money('مصروفات', expenses, AppColors.danger)),
                const SizedBox(width: 8),
                Expanded(child: money('الصافي', net, net >= 0 ? AppColors.blue : AppColors.danger)),
              ]),
              const SizedBox(height: 12),
              FinanceOverviewCharts(payments: s.payments, expenses: s.expenses),
              const SizedBox(height: 12),
              LayoutBuilder(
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
                      StatCard(label: 'نسبة التحصيل', value: '${collectionRate.toStringAsFixed(0)}%', icon: Icons.payments_outlined, color: AppColors.success),
                      StatCard(label: 'هامش الربح', value: '${profitMargin.toStringAsFixed(0)}%', icon: Icons.trending_up_outlined, color: net >= 0 ? AppColors.blue : AppColors.danger),
                      StatCard(label: 'متأخرات', value: outstanding.toStringAsFixed(0), icon: Icons.schedule_outlined, color: AppColors.warning, hint: 'ج.م'),
                    ],
                  );
                },
              ),
              const SizedBox(height: 12),
              QrCodeCard(
                title: 'كود QR للتقرير المحاسبي',
                data: accountingPayload,
                caption: 'امسح الكود لعرض ملخص الربح والخسارة وحالة الأقسام',
              ),
              const SizedBox(height: 12),
              const SectionTitle('سجل المصروفات'),
              Align(alignment: AlignmentDirectional.centerEnd, child: FilledButton.icon(onPressed: expenseDialog, icon: const Icon(Icons.add, size: 16), label: const AppText('مصروف جديد'))),
              const SizedBox(height: 8),
              ...s.expenses.reversed.map((e) => Card(child: ListTile(
                leading: const CircleAvatar(child: Icon(Icons.receipt_long_outlined, size: 17)),
                title: AppText(e.title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
                subtitle: AppText('${e.category} · ${AppConfig.date(e.date)} · ${e.note}', style: const TextStyle(fontSize: 10, color: AppColors.muted)),
                trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                  AppText('${e.amount.toStringAsFixed(0)} ${tx('ج.م')}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.danger)),
                  IconButton(onPressed: () => controller.deleteExpense(e.id), icon: const Icon(Icons.delete_outline, size: 16, color: AppColors.danger)),
                ]),
              ))),
              const SizedBox(height: 12),
            ])),
            Padding(padding: const EdgeInsets.fromLTRB(20, 14, 20, 0), child: ListView(children: [
              Align(alignment: AlignmentDirectional.centerEnd, child: FilledButton.icon(onPressed: assetDialog, icon: const Icon(Icons.add, size: 16), label: const AppText('متطلب جديد'))),
              const SizedBox(height: 12),
              const SectionTitle('الأقسام المحتاجة تطوير'),
              ...sortedDepartments.where((d) => d.value['gap']! > 0 || d.value['maintenance']! > 0).map((d) => Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Row(children: [
                          CircleAvatar(backgroundColor: AppColors.warning.withValues(alpha: 0.13), child: const Icon(Icons.domain_outlined, color: AppColors.warning, size: 17)),
                          const SizedBox(width: 10),
                          Expanded(child: AppText(d.key, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800))),
                          StatusChip(d.value['gap']! > 0 ? 'يحتاج تطوير' : 'صيانة', d.value['gap']! > 0 ? AppColors.danger : AppColors.warning),
                        ]),
                        const SizedBox(height: 8),
                        Wrap(spacing: 14, runSpacing: 4, children: [
                          AppText('ناقص ${d.value['gap']}', style: const TextStyle(fontSize: 10.5, color: AppColors.muted)),
                          AppText('تحت الصيانة ${d.value['maintenance']}', style: const TextStyle(fontSize: 10.5, color: AppColors.muted)),
                          AppText('تم الطلب ${d.value['ordered']}', style: const TextStyle(fontSize: 10.5, color: AppColors.muted)),
                          AppText('أصناف ${d.value['items']}', style: const TextStyle(fontSize: 10.5, color: AppColors.muted)),
                        ]),
                      ]),
                    ),
                  )),
              const SizedBox(height: 12),
              const SectionTitle('الأجهزة والمتطلبات'),
              ...s.assets.map((a) {
                final color = a.status == AssetStatus.maintenance ? AppColors.warning : (a.gap > 0 ? AppColors.danger : AppColors.success);
                return Card(child: ListTile(
                  leading: CircleAvatar(backgroundColor: color.withValues(alpha: 0.12), child: Icon(a.status == AssetStatus.maintenance ? Icons.build_outlined : Icons.inventory_2_outlined, color: color, size: 17)),
                  title: AppText(a.name, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
                  subtitle: AppText('${a.category} · متوفر ${a.quantity} / مطلوب ${a.requiredQuantity} ${a.unit} · ${a.status.label}${a.nextMaintenance == null ? '' : ' · صيانة ${AppConfig.date(a.nextMaintenance!)}'}', style: TextStyle(fontSize: 10, color: color)),
                  trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                    if (a.gap > 0) AppText('ناقص ${a.gap}', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800, color: color)),
                    IconButton(tooltip: tx('تعديل الكمية'), onPressed: () {
                      final q = TextEditingController(text: '${a.quantity}');
                      showDialog(context: context, builder: (context) => AlertDialog(title: AppText('تحديث ${a.name}'), content: AppTextField(label: 'الكمية المتوفرة', controller: q, keyboard: TextInputType.number), actions: [
                        TextButton(onPressed: () => Navigator.pop(context), child: const AppText('إلغاء')),
                        FilledButton(onPressed: () { controller.updateAsset(a.copyWithQuantity(int.tryParse(q.text) ?? a.quantity)); Navigator.pop(context); }, child: const AppText('حفظ')),
                      ]));
                    }, icon: const Icon(Icons.edit_outlined, size: 16)),
                    IconButton(tooltip: tx('حذف'), onPressed: () => controller.deleteAsset(a.id), icon: const Icon(Icons.delete_outline, size: 16, color: AppColors.danger)),
                  ]),
                ));
              }),
              const SizedBox(height: 12),
            ])),
            Padding(padding: const EdgeInsets.fromLTRB(20, 14, 20, 0), child: Column(children: [
              Align(alignment: AlignmentDirectional.centerEnd, child: FilledButton.icon(onPressed: planDialog, icon: const Icon(Icons.add, size: 16), label: const AppText('خطة جديدة'))),
              const SizedBox(height: 8),
              Expanded(child: ListView(children: s.expansionPlans.map((p) => Card(child: ListTile(
                leading: CircleAvatar(backgroundColor: AppColors.gold.withValues(alpha: 0.15), child: const Icon(Icons.expand_more, color: AppColors.gold, size: 18)),
                title: AppText(p.title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
                subtitle: AppText('${p.target} · ${p.budget.toStringAsFixed(0)} ${tx('ج.م')} · ${AppConfig.date(p.dueDate)} · ${p.note}', style: const TextStyle(fontSize: 10, color: AppColors.muted)),
                trailing: DropdownButton<PlanStatus>(value: p.status, items: PlanStatus.values.map((v) => DropdownMenuItem(value: v, child: AppText(v.label, style: const TextStyle(fontSize: 10)))).toList(), onChanged: (v) { if (v != null) controller.updatePlan(p.copyWithStatus(v)); }),
              ))).toList())),
            ])),
            Padding(padding: const EdgeInsets.fromLTRB(20, 14, 20, 0), child: Column(children: [
              Align(alignment: AlignmentDirectional.centerEnd, child: FilledButton.icon(onPressed: housingDialog, icon: const Icon(Icons.add, size: 16), label: const AppText('سكن جديد'))),
              const SizedBox(height: 8),
              Expanded(child: ListView(children: [
                ...s.housing.map((h) {
                  final student = s.users.firstWhere((u) => u.id == h.studentId, orElse: () => s.users.first);
                  return Card(child: ListTile(
                    leading: CircleAvatar(child: AppText(student.initials, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800))),
                    title: AppText(userName(student), style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
                    subtitle: AppText('${h.university} · ${h.residence} · ${tx('غرفة')} ${h.room} · ${h.monthlyCost.toStringAsFixed(0)} ${tx('ج.م')}/${tx('شهر')}', style: const TextStyle(fontSize: 10, color: AppColors.muted)),
                    trailing: DropdownButton<HousingStatus>(value: h.status, items: HousingStatus.values.map((v) => DropdownMenuItem(value: v, child: AppText(v.label, style: const TextStyle(fontSize: 9)))).toList(), onChanged: (v) { if (v != null) controller.updateHousing(h.copyWithStatus(v)); }),
                  ));
                }),
                const Padding(padding: EdgeInsets.fromLTRB(8, 14, 8, 6), child: AppText('مراجعة أحوال الطلاب', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800))),
                ...s.users.where((u) => u.role == AppRole.student).map((student) {
                  final grades = s.grades.where((g) => g.studentId == student.id).toList();
                  final avg = grades.isEmpty ? 0.0 : grades.fold<double>(0, (sum, g) => sum + (g.max > 0 ? g.value / g.max * 100 : 0)) / grades.length;
                  return Card(child: ListTile(
                    leading: CircleAvatar(child: AppText(student.initials, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800))),
                    title: AppText(userName(student), style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700)),
                    subtitle: AppText('المتوسط ${avg.toStringAsFixed(0)}% · حلول ${s.submissions.where((sub) => sub.studentId == student.id).length} · ${student.active ? "نشط" : "متوقف"}', style: const TextStyle(fontSize: 10, color: AppColors.muted)),
                  ));
                }),
              ])),
            ])),
          ])),
        ],
      ),
    );
  }
}
