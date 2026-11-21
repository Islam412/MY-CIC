import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/enums.dart';
import '../../core/theme.dart';
import '../../core/translations.dart';
import '../../data/models.dart';
import '../../services/document_import_service.dart';
import '../../state/app_controller.dart';
import '../common/widgets.dart';

class ImportPage extends ConsumerStatefulWidget {
  const ImportPage({super.key});

  @override
  ConsumerState<ImportPage> createState() => _ImportPageState();
}

class _ImportPageState extends ConsumerState<ImportPage> {
  List<ImportedStudentDraft> _drafts = const [];
  List<List<String>> _table = const [];
  String _fileName = '';
  bool _busy = false;
  bool _showRaw = false;
  List<(AppUser, String)>? _created;

  Future<void> _pickFiles() async {
    setState(() => _busy = true);
    try {
      final files = await DocumentImportService.pickFiles();
      if (files.isEmpty) return;
      final drafts = <ImportedStudentDraft>[];
      final table = <List<String>>[];
      final names = <String>[];
      for (final file in files) {
        final result = await DocumentImportService.readFile(file);
        drafts.addAll(result.students);
        if (table.isEmpty) table.addAll(result.table);
        names.add(result.fileName);
      }
      setState(() {
        _drafts = drafts;
        _table = table;
        _fileName = names.join('، ');
        _created = null;
      });
      if (!mounted) return;
      showMessage(context, drafts.isEmpty ? 'لم يتم العثور على طلاب في الملف' : 'تم استخراج ${drafts.length} طالب من الملف');
    } catch (e) {
      if (mounted) showMessage(context, 'تعذر قراءة الملف: $e', error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _edit(int index) {
    final draft = _drafts[index];
    final name = TextEditingController(text: draft.name);
    final email = TextEditingController(text: draft.email);
    final phone = TextEditingController(text: draft.phone);
    final code = TextEditingController(text: draft.studentCode);
    final department = TextEditingController(text: draft.department);
    var branch = draft.branch;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(builder: (context, setState) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const AppText('تعديل بيانات الطالب'),
        content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
          AppTextField(label: tx('الاسم'), controller: name),
          const SizedBox(height: 10),
          AppTextField(label: tx('البريد الإلكتروني'), controller: email, keyboard: TextInputType.emailAddress),
          const SizedBox(height: 10),
          AppTextField(label: tx('الهاتف'), controller: phone, keyboard: TextInputType.phone),
          const SizedBox(height: 10),
          AppTextField(label: 'الرقم التعريفي', controller: code),
          const SizedBox(height: 10),
          AppTextField(label: tx('القسم'), controller: department),
          const SizedBox(height: 10),
          DropdownButtonFormField<Branch>(
            initialValue: branch,
            decoration: InputDecoration(labelText: tx('الفرع')),
            items: Branch.values.map((b) => DropdownMenuItem(value: b, child: AppText(b.label))).toList(),
            onChanged: (v) => setState(() => branch = v ?? branch),
          ),
        ])),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const AppText('إلغاء')),
          FilledButton(onPressed: () {
            if (name.text.trim().isEmpty) return;
            _drafts[index] = draft.copyWith(
              name: name.text.trim(),
              email: email.text.trim(),
              phone: phone.text.trim(),
              studentCode: code.text.trim(),
              department: department.text.trim(),
              branch: branch,
            );
            Navigator.pop(context);
            setState(() {});
          }, child: const AppText('حفظ')),
        ],
      )),
    );
  }

  Future<void> _createAccounts() async {
    if (_drafts.isEmpty) return;
    final ok = await confirmAction(
      context,
      title: 'إنشاء الحسابات؟',
      message: 'سيتم إنشاء ${_drafts.length} حساب طالب برقم تعريفي وكلمة مرور تجريبية 123456.',
    );
    if (!ok || !mounted) return;

    final state = ref.read(appProvider);
    final existingCodes = state.users.map((u) => u.studentCode ?? '').where((c) => c.isNotEmpty).toSet();
    final existingEmails = state.users.map((u) => u.email.toLowerCase()).toSet();
    final newUsers = <AppUser>[];
    final credentials = <(AppUser, String)>[];

    for (var i = 0; i < _drafts.length; i++) {
      final draft = _drafts[i];
      if (existingEmails.contains(draft.email.toLowerCase())) continue;
      final code = draft.studentCode.isNotEmpty
          ? draft.studentCode
          : DocumentImportService.nextStudentCode(existingCodes, i);
      existingCodes.add(code);
      existingEmails.add(draft.email.toLowerCase());
      final user = DocumentImportService.toUser(draft, newId(), code);
      newUsers.add(user);
      credentials.add((user, '123456'));
    }

    if (newUsers.isEmpty) {
      if (mounted) showMessage(context, 'كل الطلاب موجودون بالفعل', error: true);
      return;
    }
    ref.read(appProvider.notifier).addUsers(newUsers);
    setState(() => _created = credentials);
    if (mounted) showMessage(context, 'تم إنشاء ${newUsers.length} حساب جديد');
  }

  Future<void> _exportCredentials() async {
    final created = _created;
    if (created == null || created.isEmpty) return;
    final bytes = utf8.encode(DocumentImportService.credentialsCsv(created));
    await FilePicker.platform.saveFile(
      dialogTitle: 'حفظ بيانات الحسابات',
      fileName: 'student_accounts.csv',
      bytes: bytes,
      type: FileType.custom,
      allowedExtensions: ['csv'],
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.only(bottom: 110),
      children: [
        PageHeader(
          title: 'استيراد الطلاب من الملفات',
          subtitle: 'اقرأ بيانات PDF أو Word أو Excel وأنشئ حساباً ورقماً تعريفياً لكل طالب',
          actions: [
            IconButton(
              tooltip: tx('رفع ملزمة'),
              onPressed: _busy ? null : _pickFiles,
              icon: _busy
                  ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.file_upload_outlined),
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(color: AppColors.doctor.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(14)),
                    child: const Icon(Icons.description_outlined, color: AppColors.doctor),
                  ),
                  const SizedBox(width: 14),
                  const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    AppText('ملف واحد أو أكثر', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
                    SizedBox(height: 4),
                    AppText('PDF · DOCX · XLSX · CSV · TXT', style: TextStyle(fontSize: 11, color: AppColors.muted)),
                  ])),
                ]),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _busy ? null : _pickFiles,
                    icon: const Icon(Icons.upload_file, size: 18),
                    label: AppText(_busy ? 'جارٍ القراءة...' : 'اختر الملفات'),
                  ),
                ),
                const SizedBox(height: 12),
                const AppText(
                  'يتعرف التطبيق على أعمدة الاسم والبريد والهاتف والفرع تلقائياً، ويمكنك تعديل أي بيانات قبل إنشاء الحسابات.',
                  style: TextStyle(fontSize: 11, color: AppColors.muted, height: 1.5),
                ),
              ]),
            ),
          ),
        ),
        if (_fileName.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
            child: Row(children: [
              const Icon(Icons.check_circle, color: AppColors.success, size: 17),
              const SizedBox(width: 8),
              Expanded(child: AppText(_fileName, style: const TextStyle(fontSize: 11.5, color: AppColors.muted), maxLines: 1, overflow: TextOverflow.ellipsis)),
              AppText('${_drafts.length} طالب', style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: AppColors.blue)),
            ]),
          ),
        if (_drafts.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 6),
            child: Row(children: [
              const AppText('الطلاب المستخرجون', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
              const Spacer(),
              TextButton.icon(
                onPressed: () => setState(() => _showRaw = !_showRaw),
                icon: Icon(_showRaw ? Icons.visibility_off_outlined : Icons.table_rows_outlined, size: 16),
                label: AppText(_showRaw ? 'إخفاء الخام' : 'البيانات الخام'),
              ),
            ]),
          ),
          if (_showRaw)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Card(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Table(
                    border: TableBorder.all(color: AppColors.border),
                    children: _table.take(30).map((row) => TableRow(children: row.map((cell) => Padding(padding: const EdgeInsets.all(8), child: AppText(cell, style: const TextStyle(fontSize: 10)))).toList())).toList(),
                  ),
                ),
              ),
            )
          else
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: _drafts.asMap().entries.map((entry) {
                  final i = entry.key;
                  final d = entry.value;
                  return Card(
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: AppColors.blue.withValues(alpha: 0.12),
                        child: const Icon(Icons.person_outline, color: AppColors.blue, size: 18),
                      ),
                      title: AppText(d.name, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
                      subtitle: AppText(
                        '${d.email} · ${d.branch.label} · ${d.studentCode.isEmpty ? 'رقم تلقائي' : d.studentCode}',
                        style: const TextStyle(fontSize: 10.5, color: AppColors.muted),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      trailing: IconButton(onPressed: () => _edit(i), icon: const Icon(Icons.edit_outlined, size: 17)),
                    ),
                  );
                }).toList(),
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _createAccounts,
                icon: const Icon(Icons.person_add_alt_1, size: 18),
                label: AppText('إنشاء ${_drafts.length} حساب طالب'),
              ),
            ),
          ),
        ],
        if (_created != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: Card(
              color: AppColors.success.withValues(alpha: 0.06),
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    const Icon(Icons.check_circle, color: AppColors.success),
                    const SizedBox(width: 10),
                    AppText('تم إنشاء ${_created!.length} حساب', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.success)),
                  ]),
                  const SizedBox(height: 10),
                  AppText('كلمة المرور لجميع الحسابات: 123456', style: const TextStyle(fontSize: 11.5, color: AppColors.muted)),
                  const SizedBox(height: 14),
                  ..._created!.take(8).map((entry) => Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: AppText('${entry.$1.studentCode} · ${userName(entry.$1)} · ${entry.$1.email}', style: const TextStyle(fontSize: 10.5)),
                      )),
                  if (_created!.length > 8)
                    AppText('و${_created!.length - 8} حساب آخر...', style: const TextStyle(fontSize: 10.5, color: AppColors.muted)),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: _exportCredentials,
                    icon: const Icon(Icons.download_outlined, size: 16),
                    label: const AppText('تصدير بيانات الحسابات CSV'),
                  ),
                ]),
              ),
            ),
          ),
        const SizedBox(height: 20),
      ],
    );
  }
}
