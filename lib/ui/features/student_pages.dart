import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../../core/translations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/config.dart';
import '../../core/enums.dart';
import '../../core/permissions.dart';
import '../../core/theme.dart';
import '../../data/models.dart';
import '../../services/ai_service.dart';
import '../../services/media_store.dart';
import '../../services/pdf_export_service.dart';
import '../../state/app_controller.dart';
import '../common/widgets.dart';

const _days = ['السبت', 'الأحد', 'الإثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة'];

class SchedulePage extends ConsumerStatefulWidget {
  const SchedulePage({super.key});

  @override
  ConsumerState<SchedulePage> createState() => _SchedulePageState();
}

class _SchedulePageState extends ConsumerState<SchedulePage> {
  late int _day = (DateTime.now().weekday + 1) % 7;

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(appProvider);
    final user = s.currentUser!;
    final branch = user.branch;
    final canManage = Permissions.can(user, Permission.manageSchedule);
    final items = s.schedule.where((i) => i.weekday == _day && (i.branch == branch || i.branch == Branch.both)).toList()
      ..sort((a, b) => (a.start.hour * 60 + a.start.minute).compareTo(b.start.hour * 60 + b.start.minute));

    return ListView(
      padding: const EdgeInsets.only(bottom: 100),
      children: [
        PageHeader(
          title: 'الجدول الأسبوعي',
          subtitle: 'مواعيد المحاضرات حسب اليوم والفرع ونوع المحاضرة',
          actions: [
            if (canManage)
              IconButton(
                tooltip: tx('إضافة محاضرة'),
                icon: const Icon(Icons.add_circle_outline),
                onPressed: () => _showScheduleEditor(),
              ),
          ],
        ),
        SizedBox(
          height: 62,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            scrollDirection: Axis.horizontal,
            itemCount: 7,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final selected = index == _day;
              return ChoiceChip(
                label: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: AppText(
                    _days[index],
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: selected ? Colors.white : context.onSurfaceColor,
                    ),
                  ),
                ),
                selected: selected,
                selectedColor: context.primary,
                backgroundColor: context.surfaceColor,
                showCheckmark: false,
                side: BorderSide(color: context.borderColor),
                onSelected: (_) => setState(() => _day = index),
              );
            },
          ),
        ),
        const SizedBox(height: 8),
        if (items.isEmpty)
          const EmptyView(title: 'لا توجد محاضرات هذا اليوم', message: 'اختر يوماً آخر من الشريط أعلاه', icon: Icons.event_busy_outlined)
        else
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
            child: Column(
              children: items.map((item) {
                final course = s.courses.firstWhere((c) => c.id == item.courseId, orElse: () => s.courses.first);
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        Container(
                          width: 5,
                          height: 62,
                          decoration: BoxDecoration(color: _courseColor(course.color), borderRadius: BorderRadius.circular(4)),
                        ),
                        const SizedBox(width: 14),
                         Expanded(
                           child: Column(
                             crossAxisAlignment: CrossAxisAlignment.start,
                             children: [
                               AppText(course.name, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
                               const SizedBox(height: 6),
                               Wrap(spacing: 6, runSpacing: 6, children: [
                                 StatusChip(course.code, AppColors.blue),
                                 StatusChip('المكان: ${item.room}', AppColors.teal),
                                 StatusChip(item.type.label, _typeColor(item.type)),
                                 StatusChip(item.branch.label, AppColors.teal),
                               ]),
                               const SizedBox(height: 8),
                               Wrap(crossAxisAlignment: WrapCrossAlignment.center, spacing: 12, runSpacing: 6, children: [
                                 Row(mainAxisSize: MainAxisSize.min, children: [
                                   const Icon(Icons.access_time, size: 14, color: AppColors.blue),
                                   const SizedBox(width: 6),
                                   Flexible(
                                     child: AppText(
                                       '${item.start.format(context)} - ${item.end.format(context)}',
                                       maxLines: 1,
                                       overflow: TextOverflow.ellipsis,
                                       style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.blue),
                                     ),
                                   ),
                                 ]),
                               ]),
                             ],
                           ),
                         ),
                         if (canManage)
                           Column(children: [
                             IconButton(
                               tooltip: tx('تعديل'),
                               icon: const Icon(Icons.edit_outlined, size: 18),
                               onPressed: () => _showScheduleEditor(item: item),
                             ),
                             IconButton(
                               tooltip: tx('حذف'),
                               icon: const Icon(Icons.delete_outline, size: 18, color: AppColors.danger),
                               onPressed: () => _deleteScheduleItem(item),
                             ),
                           ]),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
      ],
    );
  }

  Color _typeColor(LectureType type) => switch (type) {
        LectureType.lecture => AppColors.blue,
        LectureType.lab => AppColors.doctor,
        LectureType.tutorial => AppColors.warning,
      };

  Future<void> _showScheduleEditor({ScheduleItem? item}) async {
    final courses = ref.read(appProvider).courses;
    final result = await showDialog<ScheduleItem>(
      context: context,
      builder: (_) => _ScheduleEditorDialog(item: item, courses: courses, initialDay: _day),
    );
    if (result == null || !mounted) return;
    final controller = ref.read(appProvider.notifier);
    if (item == null) {
      controller.addScheduleItem(result);
    } else {
      controller.updateScheduleItem(result);
    }
    setState(() => _day = result.weekday);
  }

  void _deleteScheduleItem(ScheduleItem item) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: AppText('حذف المحاضرة'),
        content: AppText('هل تريد حذف هذه المحاضرة من الجدول؟'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: AppText('إلغاء')),
          FilledButton(
            onPressed: () {
              ref.read(appProvider.notifier).deleteScheduleItem(item.id);
              Navigator.pop(context);
            },
            child: AppText('حذف'),
          ),
        ],
      ),
    );
  }
}

class _ScheduleEditorDialog extends StatefulWidget {
  final ScheduleItem? item;
  final List<Course> courses;
  final int initialDay;

  const _ScheduleEditorDialog({required this.item, required this.courses, required this.initialDay});

  @override
  State<_ScheduleEditorDialog> createState() => _ScheduleEditorDialogState();
}

class _ScheduleEditorDialogState extends State<_ScheduleEditorDialog> {
  late String _courseId;
  late int _day;
  late TimeOfDay _start;
  late TimeOfDay _end;
  late String _room;
  late Branch _branch;
  late LectureType _type;
  final _roomController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final item = widget.item;
    _courseId = item?.courseId ?? (widget.courses.isEmpty ? '' : widget.courses.first.id);
    _day = item?.weekday ?? widget.initialDay;
    _start = item?.start ?? const TimeOfDay(hour: 9, minute: 0);
    _end = item?.end ?? const TimeOfDay(hour: 11, minute: 0);
    _room = item?.room ?? '';
    _branch = item?.branch ?? Branch.zayed;
    _type = item?.type ?? LectureType.lecture;
    _roomController.text = _room;
  }

  @override
  void dispose() {
    _roomController.dispose();
    super.dispose();
  }

  Future<void> _pickTime({required bool start}) async {
    final picked = await showTimePicker(context: context, initialTime: start ? _start : _end);
    if (picked == null) return;
    setState(() {
      if (start) {
        _start = picked;
      } else {
        _end = picked;
      }
    });
  }

  void _save() {
    final room = _roomController.text.trim();
    if (_courseId.isEmpty || room.isEmpty) return;
    final startMinutes = _start.hour * 60 + _start.minute;
    final endMinutes = _end.hour * 60 + _end.minute;
    if (endMinutes <= startMinutes) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: AppText('وقت النهاية يجب أن يكون بعد وقت البداية')));
      return;
    }
    Navigator.pop(
      context,
      ScheduleItem(
        id: widget.item?.id ?? newId(),
        courseId: _courseId,
        weekday: _day,
        start: _start,
        end: _end,
        room: room,
        branch: _branch,
        type: _type,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: AppText(widget.item == null ? 'إضافة محاضرة' : 'تعديل المحاضرة'),
      content: SingleChildScrollView(
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          DropdownButtonFormField<String>(
            initialValue: _courseId,
            decoration: InputDecoration(labelText: tx('المادة'), prefixIcon: Icon(Icons.book_outlined)),
            items: [for (final course in widget.courses) DropdownMenuItem(value: course.id, child: AppText('${course.code} · ${course.name}'))],
            onChanged: (value) => setState(() => _courseId = value ?? ''),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<int>(
            initialValue: _day,
            decoration: InputDecoration(labelText: tx('اليوم'), prefixIcon: Icon(Icons.calendar_month_outlined)),
            items: [for (var i = 0; i < _days.length; i++) DropdownMenuItem(value: i, child: AppText(_days[i]))],
            onChanged: (value) => setState(() => _day = value ?? 0),
          ),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _pickTime(start: true),
                icon: const Icon(Icons.access_time),
                label: AppText('البداية: ${_start.format(context)}'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _pickTime(start: false),
                icon: const Icon(Icons.access_time_filled_outlined),
                label: AppText('النهاية: ${_end.format(context)}'),
              ),
            ),
          ]),
          const SizedBox(height: 12),
          TextField(
            controller: _roomController,
            decoration: InputDecoration(labelText: tx('المكان / القاعة'), prefixIcon: Icon(Icons.room_outlined)),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<LectureType>(
            initialValue: _type,
            decoration: InputDecoration(labelText: tx('نوع المحاضرة'), prefixIcon: Icon(Icons.category_outlined)),
            items: [for (final type in LectureType.values) DropdownMenuItem(value: type, child: AppText(type.label))],
            onChanged: (value) => setState(() => _type = value ?? LectureType.lecture),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<Branch>(
            initialValue: _branch,
            decoration: InputDecoration(labelText: tx('الفرع'), prefixIcon: Icon(Icons.account_tree_outlined)),
            items: [for (final branch in Branch.values) DropdownMenuItem(value: branch, child: AppText(branch.label))],
            onChanged: (value) => setState(() => _branch = value ?? Branch.zayed),
          ),
        ]),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: AppText('إلغاء')),
        FilledButton(onPressed: _save, child: AppText('حفظ')),
      ],
    );
  }
}

Color _courseColor(ColorSeed seed) => switch (seed) {
      ColorSeed.blue => AppColors.blue,
      ColorSeed.purple => AppColors.doctor,
      ColorSeed.teal => AppColors.teal,
      ColorSeed.orange => AppColors.warning,
      ColorSeed.green => AppColors.success,
      ColorSeed.red => AppColors.danger,
    };

class GradesPage extends ConsumerWidget {
  const GradesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(appProvider);
    final uid = s.currentUser!.id;
    final grades = s.grades.where((g) => g.studentId == uid).toList();
    final avg = grades.isEmpty ? 0.0 : grades.map((g) => g.percent).reduce((a, b) => a + b) / grades.length;

    return ListView(
      padding: const EdgeInsets.only(bottom: 100),
      children: [
        PageHeader(title: 'الدرجات', subtitle: 'متابعة تحصيلك الدراسي عبر المواد'),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: const LinearGradient(colors: [AppColors.blue, AppColors.teal]),
            ),
            child: Row(children: [
              const Icon(Icons.stacked_line_chart, color: Colors.white, size: 40),
              const SizedBox(width: 16),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const AppText('المعدل العام', style: TextStyle(color: Colors.white70, fontSize: 12)),
                  AppText('${avg.toStringAsFixed(1)}%', style: const TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w900), maxLines: 1, overflow: TextOverflow.ellipsis),
                ]),
              ),
              const SizedBox(width: 8),
              AppText('${grades.length} مادة', style: const TextStyle(color: Colors.white, fontSize: 12)),
            ]),
          ),
        ),
        const SectionTitle('تفاصيل الدرجات'),
        if (grades.isEmpty)
          const EmptyView(title: 'لا توجد درجات بعد', icon: Icons.grading_outlined)
        else
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              children: grades.map((g) {
                final course = s.courses.firstWhere((c) => c.id == g.courseId, orElse: () => s.courses.first);
                final pct = g.percent;
                final color = pct >= 85 ? AppColors.success : pct >= 65 ? AppColors.blue : AppColors.warning;
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        Row(children: [
                          Expanded(child: AppText(course.name, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800))),
                          AppText('${g.value.toStringAsFixed(0)}/${g.max.toStringAsFixed(0)}', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: color)),
                        ]),
                        const SizedBox(height: 6),
                        Row(children: [
                          AppText(course.code, style: const TextStyle(fontSize: 11, color: AppColors.muted)),
                          const Spacer(),
                          AppText(g.term, style: const TextStyle(fontSize: 11, color: AppColors.muted)),
                        ]),
                        const SizedBox(height: 12),
                        LinearProgressIndicator(
                          value: (pct / 100).clamp(0, 1),
                          minHeight: 7,
                          backgroundColor: context.borderColor,
                          color: color,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        if (g.remark.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Align(alignment: Alignment.centerRight, child: AppText(g.remark, style: const TextStyle(fontSize: 11, color: AppColors.muted))),
                        ],
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
      ],
    );
  }
}

class MaterialsPage extends ConsumerStatefulWidget {
  const MaterialsPage({super.key});

  @override
  ConsumerState<MaterialsPage> createState() => _MaterialsPageState();
}

class _MaterialsPageState extends ConsumerState<MaterialsPage> {
  String _query = '';
  String? _courseId;
  StudyMaterialType? _type;

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(appProvider);
    final user = s.currentUser!;
    final isManager = user.role == AppRole.doctor || user.role == AppRole.admin;
    final courses = user.role == AppRole.doctor ? s.courses.where((c) => c.doctorId == user.id).toList() : s.courses;
    final items = s.materials.where((m) {
      final matchesCourse = _courseId == null || m.courseId == _courseId;
      final matchesType = _type == null || m.type == _type;
      final matchesQuery = m.title.toLowerCase().contains(_query.toLowerCase()) || m.description.toLowerCase().contains(_query.toLowerCase());
      return matchesCourse && matchesType && matchesQuery;
    }).toList();

    return ListView(
      padding: const EdgeInsets.only(bottom: 100),
      children: [
        PageHeader(
          title: 'الكتب والملازم والملخصات',
          subtitle: isManager ? 'ارفع الكتب الجامعية والملازم وملخصات الدكاترة للطلاب' : 'نزّل كتبك الجامعية وملازمك وملخصات الدكاترة في مكان واحد',
          actions: [
            if (isManager)
              IconButton(
                tooltip: tx('رفع ملزمة'),
                icon: const Icon(Icons.add),
                onPressed: () => _showUploadDialog(context, ref, courses),
              ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
            child: TextField(
            onChanged: (v) => setState(() => _query = v),
            decoration: InputDecoration(
              hintText: tx('ابحث عن كتاب أو ملزمة أو ملخص...'),
              prefixIcon: Icon(Icons.search),
            ),
          ),
        ),
        SizedBox(
          height: 54,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
            scrollDirection: Axis.horizontal,
            children: [
              ChoiceChip(label: const AppText('كل المواد'), selected: _courseId == null, onSelected: (_) => setState(() => _courseId = null)),
              const SizedBox(width: 8),
              ...courses.map((c) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: AppText(c.code),
                      selected: _courseId == c.id,
                      onSelected: (_) => setState(() => _courseId = c.id),
                    ),
                  )),
            ],
          ),
        ),
        SizedBox(
          height: 52,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
            scrollDirection: Axis.horizontal,
            children: [
              ChoiceChip(label: const AppText('كل الأنواع'), selected: _type == null, onSelected: (_) => setState(() => _type = null)),
              const SizedBox(width: 8),
              ...StudyMaterialType.values.map((t) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: AppText(t.label),
                      selected: _type == t,
                      onSelected: (_) => setState(() => _type = t),
                    ),
                  )),
            ],
          ),
        ),
        if (items.isEmpty)
          const EmptyView(title: 'لا توجد مواد', message: 'جرّب تغيير البحث أو المادة أو نوع الملف', icon: Icons.menu_book_outlined)
        else
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
            child: Column(
              children: items.map((m) {
                final course = s.courses.firstWhere((c) => c.id == m.courseId, orElse: () => s.courses.first);
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(14),
                    leading: CircleAvatar(
                      backgroundColor: AppColors.blue.withValues(alpha: 0.1),
                      child: Icon(m.type.icon, color: AppColors.blue),
                    ),
                    title: AppText(m.title, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800)),
                    subtitle: AppText('${course.code} · ${m.type.label} · ${tx(m.size)} · ${AppConfig.date(m.uploadedAt)}${m.hasFile ? ' · ${tx(m.fileName ?? '')}' : ''}'),
                    trailing: isManager
                        ? IconButton(
                            icon: const Icon(Icons.delete_outline, color: AppColors.danger, size: 19),
                            onPressed: () async {
                              final ok = await confirmAction(context, title: 'حذف المادة؟', message: 'سيتم حذف "${m.title}" نهائياً.');
                              if (ok) ref.read(appProvider.notifier).deleteMaterial(m.id);
                            },
                          )
                        : const Icon(Icons.download_outlined, size: 18, color: AppColors.blue),
                    onTap: () => _showMaterial(context, m, course),
                  ),
                );
              }).toList(),
            ),
          ),
      ],
    );
  }

  void _showMaterial(BuildContext context, StudyMaterial m, Course course) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
      builder: (context) => Padding(
        padding: const EdgeInsets.fromLTRB(22, 20, 22, 30),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(4)))),
            const SizedBox(height: 20),
            Row(children: [
              Icon(m.type.icon, color: AppColors.blue, size: 28),
              const SizedBox(width: 10),
              Expanded(child: AppText(m.title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800))),
            ]),
            const SizedBox(height: 14),
            AppText(m.description, style: const TextStyle(fontSize: 13, color: AppColors.muted)),
            const SizedBox(height: 16),
            InfoRow(icon: Icons.book, label: 'المادة', value: course.name),
            InfoRow(icon: Icons.category_outlined, label: 'النوع', value: m.type.label),
            InfoRow(icon: Icons.storage_outlined, label: 'الحجم', value: m.size),
            if (m.hasFile) InfoRow(icon: Icons.insert_drive_file_outlined, label: 'الملف', value: m.fileName ?? ''),
            InfoRow(icon: Icons.calendar_today_outlined, label: 'تاريخ الرفع', value: AppConfig.date(m.uploadedAt)),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () async {
                  Navigator.pop(context);
                  try {
                    await PdfExportService.download(m);
                  } catch (e) {
                    if (context.mounted) showMessage(context, 'تعذر تنزيل الملف: $e', error: true);
                  }
                },
                icon: const Icon(Icons.download_outlined),
                label: AppText(m.hasFile ? 'تنزيل الملف الأصلي' : 'تحميل ملف PDF'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showUploadDialog(BuildContext context, WidgetRef ref, List<Course> courses) {
    if (courses.isEmpty) {
      showMessage(context, 'لا توجد مواد متاحة للرفع', error: true);
      return;
    }
    final title = TextEditingController();
    final desc = TextEditingController();
    final size = TextEditingController(text: '1.2 MB');
    String courseId = courses.first.id;
    StudyMaterialType type = StudyMaterialType.book;
    PlatformFile? picked;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(builder: (context, setState) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const AppText('رفع كتاب أو ملزمة أو ملخص'),
          content: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              DropdownButtonFormField<String>(
                initialValue: courseId,
                decoration: InputDecoration(labelText: tx('المادة')),
                items: courses.map((c) => DropdownMenuItem(value: c.id, child: AppText(c.name))).toList(),
                onChanged: (v) => setState(() => courseId = v!),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<StudyMaterialType>(
                initialValue: type,
                decoration: InputDecoration(labelText: tx('النوع')),
                items: StudyMaterialType.values.map((t) => DropdownMenuItem(value: t, child: AppText(t.label))).toList(),
                onChanged: (v) => setState(() => type = v!),
              ),
              const SizedBox(height: 12),
              AppTextField(label: 'العنوان', controller: title),
              AppTextField(label: 'وصف مختصر', controller: desc, maxLines: 2),
              const SizedBox(height: 4),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: AppColors.blue.withValues(alpha: 0.06), borderRadius: BorderRadius.circular(12)),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    const Icon(Icons.attach_file, size: 17, color: AppColors.blue),
                    const SizedBox(width: 6),
                    Expanded(child: AppText(picked?.name ?? 'لم يتم اختيار ملف', style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700))),
                  ]),
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    onPressed: () async {
                      final result = await FilePicker.platform.pickFiles(
                        type: FileType.custom,
                        allowedExtensions: ['pdf', 'doc', 'docx', 'txt'],
                        withData: true,
                      );
                      final file = result?.files.firstOrNull;
                      if (file == null) return;
                      setState(() {
                        picked = file;
                        final mb = file.size / (1024 * 1024);
                        size.text = mb >= 1 ? '${mb.toStringAsFixed(1)} MB' : '${(file.size / 1024).round()} KB';
                        if (title.text.trim().isEmpty) title.text = file.name.replaceAll(RegExp(r'\.[^.]+$'), '');
                      });
                    },
                    icon: const Icon(Icons.upload_file, size: 16),
                    label: const AppText('اختر ملفاً (PDF / Word)'),
                  ),
                ]),
              ),
            ]),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const AppText('إلغاء')),
            FilledButton(
              onPressed: () async {
                if (title.text.trim().isEmpty) return;
                String? attachment;
                String? fileName;
                final bytes = picked?.bytes;
                if (picked != null && bytes != null) {
                  if (bytes.lengthInBytes > 10 * 1024 * 1024) {
                    if (context.mounted) showMessage(context, 'الملف أكبر من 10MB، سيتم حفظ البيانات بدون مرفق', error: true);
                  } else {
                    attachment = await MediaStore.save('material_${newId()}_${picked!.name}', bytes);
                    fileName = picked!.name;
                  }
                }
                if (!context.mounted) return;
                ref.read(appProvider.notifier).addMaterial(StudyMaterial(
                      id: newId(),
                      courseId: courseId,
                      title: title.text.trim(),
                      description: desc.text.trim(),
                      type: type,
                      uploadedBy: ref.read(appProvider).currentUser!.id,
                      uploadedAt: DateTime.now(),
                      size: size.text.trim(),
                      fileName: fileName,
                      fileBase64: attachment,
                    ));
                Navigator.pop(context);
                showMessage(context, 'تم نشر المادة للطلاب');
              },
              child: const AppText('نشر')),
          ],
        );
      }),
    );
  }
}

class ExamsPage extends ConsumerStatefulWidget {
  const ExamsPage({super.key});

  @override
  ConsumerState<ExamsPage> createState() => _ExamsPageState();
}

class _ExamsPageState extends ConsumerState<ExamsPage> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(appProvider);
    final user = s.currentUser!;
    final isDoctor = user.role == AppRole.doctor;
    final exams = s.exams.where((e) {
      if (isDoctor && e.createdBy != user.id) return false;
      if (_tab == 0) return e.status == ExamStatus.published;
      if (_tab == 1) return e.status == ExamStatus.closed;
      return e.status == ExamStatus.draft;
    }).toList();

    return ListView(
      padding: const EdgeInsets.only(bottom: 100),
      children: [
        PageHeader(
          title: 'الامتحانات',
          subtitle: isDoctor ? 'أنشئ الامتحانات وتابع حلول الطلاب' : 'امتحاناتك القادمة والسابقة',
          actions: [
            if (isDoctor)
              IconButton(tooltip: tx('امتحان جديد'), onPressed: () => _showCreateExam(context, ref), icon: const Icon(Icons.add)),
          ],
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: SegmentedButton<int>(
            segments: const [
              ButtonSegment(value: 0, label: AppText('قادمة'), icon: Icon(Icons.upcoming, size: 16)),
              ButtonSegment(value: 1, label: AppText('سابقة'), icon: Icon(Icons.history, size: 16)),
              ButtonSegment(value: 2, label: AppText('مسودات'), icon: Icon(Icons.edit_note, size: 16)),
            ],
            selected: {_tab},
            onSelectionChanged: (v) => setState(() => _tab = v.first),
          ),
        ),
        if (exams.isEmpty)
          const EmptyView(title: 'لا توجد امتحانات هنا', icon: Icons.assignment_outlined)
        else
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: Column(
              children: exams.map((e) {
                final course = s.courses.firstWhere((c) => c.id == e.courseId, orElse: () => s.courses.first);
                final submitted = s.submissions.any((x) => x.examId == e.id && x.studentId == user.id);
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(children: [
                          Expanded(child: AppText(e.title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800))),
                          StatusChip(e.status.label, examStatusColor(e.status)),
                        ]),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 14,
                          runSpacing: 6,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Row(mainAxisSize: MainAxisSize.min, children: [
                              Icon(Icons.book_outlined, size: 15, color: AppColors.muted),
                              const SizedBox(width: 6),
                              AppText(course.code, style: const TextStyle(fontSize: 11.5, color: AppColors.muted)),
                            ]),
                            Row(mainAxisSize: MainAxisSize.min, children: [
                              Icon(Icons.calendar_today_outlined, size: 15, color: AppColors.muted),
                              const SizedBox(width: 6),
                              AppText(AppConfig.date(e.date), style: const TextStyle(fontSize: 11.5, color: AppColors.muted)),
                            ]),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 14,
                          runSpacing: 6,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Row(mainAxisSize: MainAxisSize.min, children: [
                              Icon(Icons.timer_outlined, size: 15, color: AppColors.muted),
                              const SizedBox(width: 6),
                              AppText('${e.durationMinutes} دقيقة', style: const TextStyle(fontSize: 11.5, color: AppColors.muted)),
                            ]),
                            Row(mainAxisSize: MainAxisSize.min, children: [
                              Icon(Icons.score_outlined, size: 15, color: AppColors.muted),
                              const SizedBox(width: 6),
                              AppText('${e.totalMarks.toStringAsFixed(0)} درجة', style: const TextStyle(fontSize: 11.5, color: AppColors.muted)),
                            ]),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            if (isDoctor) ...[
                              OutlinedButton.icon(
                                onPressed: () {
                                  ref.read(appProvider.notifier).updateExam(e.copyWith(status: e.status == ExamStatus.published ? ExamStatus.closed : ExamStatus.published));
                                  showMessage(context, 'تم تحديث حالة الامتحان');
                                },
                                icon: Icon(e.status == ExamStatus.published ? Icons.lock_outline : Icons.publish),
                                label: AppText(e.status == ExamStatus.published ? 'إغلاق' : 'نشر'),
                              ),
                              OutlinedButton.icon(
                                onPressed: () => context.go('/submissions'),
                                icon: const Icon(Icons.rule_folder_outlined),
                                label: const AppText('الحلول'),
                              ),
                            ] else ...[
                              if (e.status == ExamStatus.published && !submitted)
                                FilledButton.icon(
                                  onPressed: () => _takeExam(context, ref, e),
                                  icon: const Icon(Icons.edit_outlined),
                                  label: const AppText('أدّ الامتحان'),
                                )
                              else
                                StatusChip(submitted ? 'تم التسليم' : 'غير متاح', submitted ? AppColors.success : AppColors.muted),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
      ],
    );
  }

  void _takeExam(BuildContext context, WidgetRef ref, Exam exam) {
    final answers = <String, String>{};
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: AppText(exam.title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
        content: SizedBox(
          width: double.maxFinite,
          child: StatefulBuilder(builder: (context, setState) {
            return SingleChildScrollView(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                if (exam.questions.isEmpty) const AppText('لا توجد أسئلة في هذا الامتحان بعد.', style: TextStyle(fontSize: 13)),
                ...exam.questions.map((q) => Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        AppText('${q.text} (${q.marks.toStringAsFixed(0)} درجة)', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 8),
                        if (q.type == 'text')
                          TextField(
                            maxLines: 2,
                            onChanged: (v) => answers[q.id] = v,
                            decoration: InputDecoration(hintText: tx('اكتب إجابتك...')),
                          )
                        else
                          RadioGroup<String>(
                            groupValue: answers[q.id],
                            onChanged: (v) {
                              if (v != null) setState(() => answers[q.id] = v);
                            },
                            child: Column(
                              children: q.options
                                  .map((o) => RadioListTile<String>(
                                        title: AppText(o, style: const TextStyle(fontSize: 12)),
                                        value: o,
                                        contentPadding: EdgeInsets.zero,
                                      ))
                                  .toList(),
                            ),
                          ),
                      ]),
                    )),
              ]),
            );
          }),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const AppText('إلغاء')),
          FilledButton(
            onPressed: () {
              if (answers.isEmpty) return;
              ref.read(appProvider.notifier).submitExam(exam.id, answers);
              Navigator.pop(context);
              showMessage(context, 'تم تسليم الامتحان بنجاح، بالتوفيق!');
            },
            child: const AppText('تسليم'),
          ),
        ],
      ),
    );
  }

  void _showCreateExam(BuildContext context, WidgetRef ref) {
    final title = TextEditingController();
    final duration = TextEditingController(text: '60');
    final marks = TextEditingController(text: '100');
    final courses = ref.read(appProvider).courses.where((c) => c.doctorId == ref.read(appProvider).currentUser!.id).toList();
    String courseId = courses.first.id;
    final questions = <ExamQuestion>[];
    bool generating = false;

    ExamQuestion blankQuestion() => ExamQuestion(
          id: newId(),
          text: '',
          type: 'mcq',
          options: const ['', '', '', ''],
          correctAnswer: '',
          marks: 10,
        );

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(builder: (context, setState) {
        final totalMarks = questions.fold<double>(0, (sum, q) => sum + q.marks);
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const AppText('بناء امتحان جديد'),
          content: SizedBox(
            width: double.maxFinite,
            child: SingleChildScrollView(
              child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                DropdownButtonFormField<String>(
                  initialValue: courseId,
                  decoration: InputDecoration(labelText: tx('المادة')),
                  items: courses.map((c) => DropdownMenuItem(value: c.id, child: AppText(c.name))).toList(),
                  onChanged: (v) => setState(() => courseId = v!),
                ),
                const SizedBox(height: 12),
                AppTextField(label: 'عنوان الامتحان', controller: title),
                Row(children: [
                  Expanded(child: AppTextField(label: 'المدة (دقيقة)', controller: duration, keyboard: TextInputType.number)),
                  const SizedBox(width: 10),
                  Expanded(child: AppTextField(label: 'الدرجة القصوى', controller: marks, keyboard: TextInputType.number)),
                ]),
                Row(children: [
                  AppText('الأسئلة (${questions.length}) · المجموع: ${totalMarks.toStringAsFixed(0)}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                  const Spacer(),
                  TextButton.icon(
                    onPressed: generating
                        ? null
                        : () async {
                            setState(() => generating = true);
                            final course = courses.firstWhere((c) => c.id == courseId);
                            final reply = await AiService.instance.ask(
                              'ولّد 3 أسئلة اختيار من متعدد في مادة ${course.name}. '
                              'صيغة كل سؤال: السؤال | الخيار1;الخيار2;الخيار3;الخيار4 | الإجابة الصحيحة. سطر لكل سؤال.',
                              AppRole.doctor,
                            );
                            final generated = <ExamQuestion>[];
                            for (final line in reply.text.split('\n')) {
                              final parts = line.split('|');
                              if (parts.length < 3) continue;
                              final options = parts[1].split(';').map((o) => o.trim()).where((o) => o.isNotEmpty).toList();
                              if (parts[0].trim().isEmpty || options.length < 2) continue;
                              generated.add(ExamQuestion(
                                id: newId(),
                                text: parts[0].trim().replaceFirst(RegExp(r'^\d+[\.\)-]\s*'), ''),
                                type: 'mcq',
                                options: options,
                                correctAnswer: parts[2].trim(),
                                marks: 10,
                              ));
                            }
                            if (generated.isEmpty) {
                              generated.add(ExamQuestion(id: newId(), text: reply.text, type: 'text', options: const [], correctAnswer: '', marks: 10));
                            }
                            if (context.mounted) setState(() => questions.addAll(generated));
                            if (context.mounted) setState(() => generating = false);
                          },
                    icon: generating
                        ? const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2))
                        : const Icon(Icons.auto_awesome, size: 16),
                    label: const AppText('توليد بالذكاء الاصطناعي'),
                  ),
                ]),
                const SizedBox(height: 6),
                ...questions.asMap().entries.map((entry) {
                  final i = entry.key;
                  final q = entry.value;
                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(children: [
                        Row(children: [
                          AppText('سؤال ${i + 1}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800)),
                          const Spacer(),
                          IconButton(
                            icon: const Icon(Icons.delete_outline, color: AppColors.danger, size: 18),
                            onPressed: () => setState(() => questions.removeAt(i)),
                          ),
                        ]),
                        DropdownButtonFormField<String>(
                          initialValue: q.type,
                          decoration: InputDecoration(labelText: tx('نوع السؤال')),
                          items: const [
                            DropdownMenuItem(value: 'mcq', child: AppText('اختيار من متعدد')),
                            DropdownMenuItem(value: 'trueFalse', child: AppText('صح / خطأ')),
                            DropdownMenuItem(value: 'text', child: AppText('مقالي')),
                          ],
                          onChanged: (v) => setState(() => questions[i] = ExamQuestion(
                                id: q.id,
                                text: q.text,
                                type: v!,
                                options: v == 'trueFalse' ? const ['صح', 'خطأ'] : v == 'mcq' ? q.options : const [],
                                correctAnswer: v == 'trueFalse' ? 'صح' : '',
                                marks: q.marks,
                              )),
                        ),
                        const SizedBox(height: 10),
                        TextField(
                          controller: TextEditingController(text: q.text),
                          maxLines: 2,
                          decoration: InputDecoration(labelText: tx('نص السؤال')),
                          onChanged: (v) => questions[i] = ExamQuestion(id: q.id, text: v, type: q.type, options: q.options, correctAnswer: q.correctAnswer, marks: q.marks),
                        ),
                        if (q.type == 'mcq') ...[
                          const SizedBox(height: 10),
                          TextField(
                            controller: TextEditingController(text: q.options.join(';')),
                            decoration: InputDecoration(labelText: tx('الخيارات مفصولة بـ ;')),
                            onChanged: (v) => questions[i] = ExamQuestion(id: q.id, text: q.text, type: q.type, options: v.split(';').map((o) => o.trim()).toList(), correctAnswer: q.correctAnswer, marks: q.marks),
                          ),
                        ],
                        if (q.type != 'text') ...[
                          const SizedBox(height: 10),
                          TextField(
                            controller: TextEditingController(text: q.correctAnswer),
                            decoration: InputDecoration(labelText: tx('الإجابة الصحيحة')),
                            onChanged: (v) => questions[i] = ExamQuestion(id: q.id, text: q.text, type: q.type, options: q.options, correctAnswer: v, marks: q.marks),
                          ),
                        ],
                        const SizedBox(height: 10),
                        TextField(
                          controller: TextEditingController(text: q.marks.toString()),
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(labelText: tx('الدرجة')),
                          onChanged: (v) => questions[i] = ExamQuestion(id: q.id, text: q.text, type: q.type, options: q.options, correctAnswer: q.correctAnswer, marks: double.tryParse(v) ?? 0),
                        ),
                      ]),
                    ),
                  );
                }),
                TextButton.icon(
                  onPressed: () => setState(() => questions.add(blankQuestion())),
                  icon: const Icon(Icons.add, size: 16),
                  label: const AppText('إضافة سؤال'),
                ),
              ]),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const AppText('إلغاء')),
            FilledButton(
              onPressed: () {
                if (title.text.trim().isEmpty || questions.isEmpty) return;
                final total = questions.fold<double>(0, (sum, q) => sum + q.marks);
                final validQuestions = questions.where((q) => q.text.trim().isNotEmpty).toList();
                if (validQuestions.isEmpty) return;
                ref.read(appProvider.notifier).addExam(Exam(
                      id: newId(),
                      courseId: courseId,
                      title: title.text.trim(),
                      date: DateTime.now().add(const Duration(days: 3)),
                      durationMinutes: int.tryParse(duration.text) ?? 60,
                      totalMarks: total > 0 ? total : double.tryParse(marks.text) ?? 100,
                      status: ExamStatus.draft,
                      questions: validQuestions,
                      createdBy: ref.read(appProvider).currentUser!.id,
                    ));
                Navigator.pop(context);
                showMessage(context, 'تم إنشاء الامتحان مع التصحيح الآلي للموضوعي');
              },
              child: const AppText('إنشاء'),
            ),
          ],
        );
      }),
    );
  }
}

class PaymentsPage extends ConsumerStatefulWidget {
  const PaymentsPage({super.key});

  @override
  ConsumerState<PaymentsPage> createState() => _PaymentsPageState();
}

class _PaymentsPageState extends ConsumerState<PaymentsPage> {
  int _filter = 0;

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(appProvider);
    final user = s.currentUser!;
    final isFinance = user.role == AppRole.finance || user.role == AppRole.admin;
    final all = isFinance ? s.payments : s.payments.where((p) => p.studentId == user.id).toList();
    final payments = all.where((p) => _filter == 0 || p.status == PaymentStatus.values[_filter - 1]).toList();
    final total = all.fold<double>(0, (sum, p) => sum + p.amount);
    final collected = all.where((p) => p.status == PaymentStatus.paid).fold<double>(0, (sum, p) => sum + p.amount);

    return ListView(
      padding: const EdgeInsets.only(bottom: 100),
      children: [
        PageHeader(
          title: 'المدفوعات والفواتير',
          subtitle: isFinance ? 'إدارة فواتير الطلاب ومتابعة التحصيل' : 'رسومك ومواعيد السداد',
          actions: [
            if (isFinance)
              IconButton(tooltip: tx('فاتورة جديدة'), onPressed: () => _showAddPayment(context, ref), icon: const Icon(Icons.add)),
          ],
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
          child: Row(children: [
            Expanded(child: _miniStat('الإجمالي', AppConfig.money(total), Icons.account_balance_wallet, AppColors.blue)),
            const SizedBox(width: 10),
            Expanded(child: _miniStat('المحصّل', AppConfig.money(collected), Icons.check_circle, AppColors.success)),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
          child: SegmentedButton<int>(
            segments: const [
              ButtonSegment(value: 0, label: AppText('الكل')),
              ButtonSegment(value: 1, label: AppText('مدفوع')),
              ButtonSegment(value: 2, label: AppText('مستحق')),
              ButtonSegment(value: 3, label: AppText('متأخر')),
            ],
            selected: {_filter},
            onSelectionChanged: (v) => setState(() => _filter = v.first),
          ),
        ),
        if (payments.isEmpty)
          const EmptyView(title: 'لا توجد فواتير', icon: Icons.receipt_long_outlined)
        else
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
            child: Column(
              children: payments.map((p) {
                final student = s.users.firstWhere((u) => u.id == p.studentId, orElse: () => s.users.first);
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Row(children: [
                        Expanded(child: AppText(p.description, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800))),
                        StatusChip(p.status.label, statusColor(p.status)),
                      ]),
                      const SizedBox(height: 8),
                      if (isFinance) AppText('${tx('الطالب')}: ${userName(student)} · ${student.studentCode ?? ''}', style: const TextStyle(fontSize: 11.5, color: AppColors.muted)),
                      AppText('رقم الفاتورة: ${p.invoiceNo}', style: const TextStyle(fontSize: 11.5, color: AppColors.muted)),
                      const SizedBox(height: 12),
                      Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        AppText(AppConfig.money(p.amount), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: AppColors.text)),
                        const SizedBox(width: 10),
                        Expanded(
                          child: AppText(
                            'الاستحقاق: ${AppConfig.date(p.dueDate)}',
                            textAlign: TextAlign.end,
                            style: const TextStyle(fontSize: 11, color: AppColors.muted),
                          ),
                        ),
                      ]),
                      if (isFinance && p.status != PaymentStatus.paid) ...[
                        const SizedBox(height: 12),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: FilledButton.tonal(
                            onPressed: () {
                              ref.read(appProvider.notifier).updatePayment(p.id, PaymentStatus.paid, method: 'تحويل بنكي');
                              showMessage(context, 'تم تسجيل الدفع وإصدار الإيصال');
                            },
                            style: FilledButton.styleFrom(backgroundColor: AppColors.success.withValues(alpha: 0.12)),
                            child: const AppText('تسجيل الدفع'),
                          ),
                        ),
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

  Widget _miniStat(String label, String value, IconData icon, Color color) => Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(width: 10),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                AppText(label, style: const TextStyle(fontSize: 10.5, color: AppColors.muted), maxLines: 1, overflow: TextOverflow.ellipsis),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: AppText(value, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
                ),
              ]),
            ),
          ]),
        ),
      );

  void _showAddPayment(BuildContext context, WidgetRef ref) {
    final students = ref.read(appProvider).users.where((u) => u.role == AppRole.student).toList();
    final desc = TextEditingController();
    final amount = TextEditingController();
    String studentId = students.first.id;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(builder: (context, setState) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const AppText('إضافة فاتورة'),
          content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
            DropdownButtonFormField<String>(
              initialValue: studentId,
              decoration: InputDecoration(labelText: tx('الطالب')),
              items: students.map((u) => DropdownMenuItem(value: u.id, child: AppText(userName(u)))).toList(),
              onChanged: (v) => setState(() => studentId = v!),
            ),
            const SizedBox(height: 12),
            AppTextField(label: 'الوصف', controller: desc),
            AppTextField(label: 'المبلغ (ج.م)', controller: amount, keyboard: TextInputType.number),
          ])),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const AppText('إلغاء')),
            FilledButton(onPressed: () {
              if (desc.text.trim().isEmpty || amount.text.trim().isEmpty) return;
              ref.read(appProvider.notifier).addPayment(Payment(
                    id: newId(),
                    studentId: studentId,
                    invoiceNo: 'INV-${DateTime.now().year}-${DateTime.now().millisecond.toString().padLeft(4, '0')}',
                    description: desc.text.trim(),
                    amount: double.tryParse(amount.text) ?? 0,
                    dueDate: DateTime.now().add(const Duration(days: 14)),
                    status: PaymentStatus.pending,
                    method: '—',
                  ));
              Navigator.pop(context);
              showMessage(context, 'تمت إضافة الفاتورة');
            }, child: const AppText('إضافة')),
          ],
        );
      }),
    );
  }
}

class NewsPage extends ConsumerStatefulWidget {
  const NewsPage({super.key});

  @override
  ConsumerState<NewsPage> createState() => _NewsPageState();
}

class _NewsPageState extends ConsumerState<NewsPage> {
  NewsCategory? _category;

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(appProvider);
    final user = s.currentUser!;
    final isAdmin = user.role == AppRole.admin;
    final items = s.news.where((n) => _category == null || n.category == _category).toList();

    return ListView(
      padding: const EdgeInsets.only(bottom: 100),
      children: [
        PageHeader(
          title: 'أخبار المعهد',
          subtitle: 'كل الإعلانات والفعاليات من الفرعين',
          actions: [
            if (isAdmin)
              IconButton(tooltip: tx('إعلان جديد'), onPressed: () => _showAddNews(context, ref), icon: const Icon(Icons.add)),
          ],
        ),
        SizedBox(
          height: 54,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
            scrollDirection: Axis.horizontal,
            children: [
              ChoiceChip(label: const AppText('الكل'), selected: _category == null, onSelected: (_) => setState(() => _category = null)),
              const SizedBox(width: 8),
              ...NewsCategory.values.map((c) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(label: AppText(c.label), selected: _category == c, onSelected: (_) => setState(() => _category = c)),
                  )),
            ],
          ),
        ),
        if (items.isEmpty)
          const EmptyView(title: 'لا توجد أخبار', icon: Icons.campaign_outlined)
        else
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
            child: Column(
              children: items.map((n) => Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Expanded(
                        child: Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            StatusChip(n.category.label, AppColors.blue),
                            if (n.pinned) const StatusChip('مثبّت', AppColors.gold),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      AppText(AppConfig.date(n.date), style: const TextStyle(fontSize: 10.5, color: AppColors.muted)),
                    ]),
                    const SizedBox(height: 10),
                    AppText(n.title, style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 6),
                    AppText(n.body, style: const TextStyle(fontSize: 12.5, color: AppColors.muted, height: 1.5)),
                    const SizedBox(height: 10),
                    Row(children: [
                      Icon(Icons.location_on_outlined, size: 13, color: AppColors.muted),
                      const SizedBox(width: 4),
                      AppText(n.branch?.label ?? 'عام', style: const TextStyle(fontSize: 10.5, color: AppColors.muted)),
                      const Spacer(),
                      if (isAdmin)
                        InkWell(
                          onTap: () => ref.read(appProvider.notifier).deleteNews(n.id),
                          child: const Icon(Icons.delete_outline, size: 17, color: AppColors.danger),
                        ),
                    ]),
                  ]),
                ),
              )).toList(),
            ),
          ),
      ],
    );
  }

  void _showAddNews(BuildContext context, WidgetRef ref) {
    final title = TextEditingController();
    final body = TextEditingController();
    NewsCategory category = NewsCategory.academic;
    Branch branch = Branch.both;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(builder: (context, setState) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const AppText('نشر إعلان جديد'),
          content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
            AppTextField(label: 'العنوان', controller: title),
            AppTextField(label: 'النص', controller: body, maxLines: 4),
            DropdownButtonFormField<NewsCategory>(
              initialValue: category,
              decoration: InputDecoration(labelText: tx('التصنيف')),
              items: NewsCategory.values.map((c) => DropdownMenuItem(value: c, child: AppText(c.label))).toList(),
              onChanged: (v) => setState(() => category = v!),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<Branch>(
              initialValue: branch,
              decoration: InputDecoration(labelText: tx('الفرع')),
              items: Branch.values.map((b) => DropdownMenuItem(value: b, child: AppText(b.label))).toList(),
              onChanged: (v) => setState(() => branch = v!),
            ),
          ])),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const AppText('إلغاء')),
            FilledButton(onPressed: () {
              if (title.text.trim().isEmpty || body.text.trim().isEmpty) return;
              ref.read(appProvider.notifier).addNews(NewsItem(
                    id: newId(),
                    title: title.text.trim(),
                    body: body.text.trim(),
                    category: category,
                    date: DateTime.now(),
                    authorId: ref.read(appProvider).currentUser!.id,
                    branch: branch,
                  ));
              Navigator.pop(context);
              showMessage(context, 'تم نشر الإعلان');
            }, child: const AppText('نشر')),
          ],
        );
      }),
    );
  }
}
