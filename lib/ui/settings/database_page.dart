import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme.dart';
import '../../core/translations.dart';
import '../../services/local_store.dart';
import '../../state/app_controller.dart';
import '../common/widgets.dart';

class DatabasePage extends ConsumerWidget {
  const DatabasePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(appProvider);

    Future<void> exportBackup() async {
      final data = LocalStore.snapshot();
      final bytes = utf8.encode(jsonEncode({'app': 'My CIC', 'version': 1, 'data': data}));
      await FilePicker.platform.saveFile(
        dialogTitle: 'حفظ نسخة احتياطية',
        fileName: 'my_cic_backup.json',
        bytes: bytes,
        type: FileType.custom,
        allowedExtensions: ['json'],
      );
    }

    Future<void> importBackup() async {
      final result = await FilePicker.platform.pickFiles(type: FileType.custom, allowedExtensions: ['json'], withData: true);
      final file = result?.files.firstOrNull;
      if (file == null) return;
      try {
        final decoded = jsonDecode(utf8.decode(file.bytes!)) as Map<String, dynamic>;
        final data = decoded['data'] as Map<String, dynamic>;
        await LocalStore.restore(data);
        ref.invalidate(appProvider);
        if (context.mounted) showMessage(context, 'تم استعادة البيانات بنجاح');
      } catch (e) {
        if (context.mounted) showMessage(context, 'تعذرت قراءة النسخة الاحتياطية: $e', error: true);
      }
    }

    Widget count(String label, int value, IconData icon) => Card(
          child: Padding(padding: const EdgeInsets.all(12), child: Row(children: [
            Icon(icon, color: AppColors.blue, size: 20),
            const SizedBox(width: 10),
            Expanded(child: AppText(label, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700))),
            AppText('$value', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: AppColors.blue)),
          ])),
        );

    return ListView(
      padding: const EdgeInsets.only(bottom: 110),
      children: [
        const PageHeader(title: 'قاعدة البيانات', subtitle: 'نسخ احتياطي واستعادة لكل بيانات التطبيق على هذا الجهاز'),
        Padding(padding: const EdgeInsets.fromLTRB(20, 12, 20, 0), child: Column(children: [
          count('المستخدمون', s.users.length, Icons.people_outlined),
          count('الملازم', s.materials.length, Icons.menu_book_outlined),
          count('الامتحانات', s.exams.length, Icons.assignment_outlined),
          count('الحلول', s.submissions.length, Icons.rule_folder_outlined),
          count('المدفوعات', s.payments.length, Icons.payments_outlined),
          count('المصروفات', s.expenses.length, Icons.receipt_long_outlined),
          count('المتطلبات', s.assets.length, Icons.inventory_2_outlined),
          count('خطط التوسع', s.expansionPlans.length, Icons.expand_more_outlined),
          count('سكن الطلاب', s.housing.length, Icons.bed_outlined),
        ])),
        Padding(padding: const EdgeInsets.fromLTRB(20, 16, 20, 0), child: Card(child: Padding(padding: const EdgeInsets.all(18), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const AppText('النسخ الاحتياطي', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          const AppText('يتم حفظ كل البيانات محلياً على الجهاز. يمكنك تصدير نسخة JSON واستعادتها في أي وقت.', style: TextStyle(fontSize: 11.5, color: AppColors.muted, height: 1.5)),
          const SizedBox(height: 16),
          SizedBox(width: double.infinity, child: FilledButton.icon(onPressed: exportBackup, icon: const Icon(Icons.download_outlined, size: 18), label: const AppText('تصدير نسخة احتياطية'))),
          const SizedBox(height: 10),
          SizedBox(width: double.infinity, child: OutlinedButton.icon(onPressed: importBackup, icon: const Icon(Icons.restore_outlined, size: 18), label: const AppText('استعادة من نسخة'))),
        ])))),
        const Padding(padding: EdgeInsets.fromLTRB(22, 14, 22, 0), child: AppText('النسخة الاحتياطية تشمل الإعدادات والمظهر وشخصية المساعد.', style: TextStyle(fontSize: 10.5, color: AppColors.muted))),
      ],
    );
  }
}
