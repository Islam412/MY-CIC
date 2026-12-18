import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config.dart';
import '../../core/enums.dart';
import '../../core/theme.dart';
import '../../core/translations.dart';
import '../../data/models.dart';
import '../../state/app_controller.dart';
import '../common/attendance_charts.dart';
import '../common/widgets.dart';

class AttendancePage extends ConsumerStatefulWidget {
  const AttendancePage({super.key});

  @override
  ConsumerState<AttendancePage> createState() => _AttendancePageState();
}

class _AttendancePageState extends ConsumerState<AttendancePage> {
  String? _doctorId;

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(appProvider);
    final me = s.currentUser!;
    final isManager = me.role == AppRole.admin || me.role == AppRole.finance;
    final doctors = s.users.where((u) => u.role == AppRole.doctor).toList();
    final doctorId = isManager ? (_doctorId ?? doctors.firstOrNull?.id) : me.id;
    final records = s.doctorAttendance
        .where((r) => r.doctorId == doctorId)
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    final summary = AttendanceAnalytics.summarize(records);
    final doctor = doctors.where((u) => u.id == doctorId).cast<AppUser?>().firstOrNull;

    return ListView(
      padding: const EdgeInsets.only(bottom: 110),
      children: [
        PageHeader(
          title: isManager ? 'حضور الدكاترة' : 'سجل حضوري',
          subtitle: isManager ? 'متابعة الحضور والغياب وساعات العمل للدكاترة' : 'مراجعة سجل حضورك ومواعيدك',
          actions: [
            if (isManager)
              IconButton(
                tooltip: tx('إضافة سجل حضور'),
                icon: const Icon(Icons.add),
                onPressed: () => _showRecordDialog(context, ref, doctorId),
              ),
          ],
        ),
        if (isManager && doctors.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
            child: DropdownButtonFormField<String>(
              initialValue: doctorId,
              decoration: InputDecoration(labelText: tx('الدكتور'), prefixIcon: const Icon(Icons.person_outline)),
              items: doctors.map((d) => DropdownMenuItem(value: d.id, child: AppText(userName(d)))).toList(),
              onChanged: (v) => setState(() => _doctorId = v),
            ),
          ),
        ],
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
          child: Row(children: [
            Expanded(child: StatCard(label: 'نسبة الحضور', value: '${summary.rate.toStringAsFixed(0)}%', icon: Icons.check_circle_outline, color: AppColors.success)),
            const SizedBox(width: 8),
            Expanded(child: StatCard(label: 'ساعات العمل', value: summary.hours.toStringAsFixed(1), icon: Icons.access_time, color: AppColors.blue, hint: 'ساعة')),
            const SizedBox(width: 8),
            Expanded(child: StatCard(label: 'مرات الغياب', value: summary.absent.toString(), icon: Icons.event_busy_outlined, color: AppColors.danger)),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: AttendanceOverviewCharts(records: records),
        ),
        const SizedBox(height: 12),
        SectionTitle(
          '${tx('سجلات')} ${doctor == null ? '' : userName(doctor)}',
          trailing: isManager ? TextButton.icon(onPressed: () => _showRecordDialog(context, ref, doctorId), icon: const Icon(Icons.add, size: 16), label: const AppText('سجل جديد')) : null,
        ),
        if (records.isEmpty)
          const EmptyView(title: 'لا توجد سجلات', message: 'لم يتم تسجيل حضور لهذا الدكتور بعد', icon: Icons.access_time_outlined)
        else
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
            child: Column(children: records.map((r) {
              final course = s.courses.where((c) => c.id == r.courseId).cast<Course?>().firstOrNull;
              return Card(
                child: ListTile(
                  leading: CircleAvatar(backgroundColor: _statusColor(r.status).withValues(alpha: 0.12), child: Icon(_statusIcon(r.status), color: _statusColor(r.status), size: 18)),
                  title: AppText('${AppConfig.date(r.date)} · ${course?.code ?? 'عام'}', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
                  subtitle: AppText('${_time(r.checkIn)} ← ${_time(r.checkOut)} · ${r.hours.toStringAsFixed(1)} ${tx('ساعة')}${r.note.isEmpty ? '' : ' · ${r.note}'}', style: const TextStyle(fontSize: 10.5, color: AppColors.muted)),
                  trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                    StatusChip(r.status.label, _statusColor(r.status)),
                    if (isManager) ...[
                      IconButton(tooltip: tx('تعديل'), icon: const Icon(Icons.edit_outlined, size: 17), onPressed: () => _showRecordDialog(context, ref, doctorId, existing: r)),
                      IconButton(tooltip: tx('حذف'), icon: const Icon(Icons.delete_outline, size: 17, color: AppColors.danger), onPressed: () async {
                        final ok = await confirmAction(context, title: 'حذف السجل؟', message: 'سيتم حذف سجل الحضور نهائياً.');
                        if (ok) ref.read(appProvider.notifier).deleteDoctorAttendance(r.id);
                      }),
                    ],
                  ]),
                ),
              );
            }).toList()),
          ),
      ],
    );
  }

  String _time(DateTime? value) => value == null ? '—' : '${value.hour.toString().padLeft(2, '0')}:${value.minute.toString().padLeft(2, '0')}';

  Color _statusColor(AttendanceStatus status) => switch (status) {
        AttendanceStatus.present => AppColors.success,
        AttendanceStatus.late => AppColors.gold,
        AttendanceStatus.absent => AppColors.danger,
        AttendanceStatus.leave => AppColors.blue,
      };

  IconData _statusIcon(AttendanceStatus status) => switch (status) {
        AttendanceStatus.present => Icons.check_circle_outline,
        AttendanceStatus.late => Icons.access_time,
        AttendanceStatus.absent => Icons.event_busy_outlined,
        AttendanceStatus.leave => Icons.beach_access_outlined,
      };

  void _showRecordDialog(BuildContext context, WidgetRef ref, String? doctorId, {DoctorAttendance? existing}) {
    if (doctorId == null) return;
    final s = ref.read(appProvider);
    final doctors = s.users.where((u) => u.role == AppRole.doctor).toList();
    final note = TextEditingController(text: existing?.note ?? '');
    var selectedDoctor = existing?.doctorId ?? doctorId;
    String? courseId = existing?.courseId;
    var date = existing?.date ?? DateTime.now();
    var status = existing?.status ?? AttendanceStatus.present;
    TimeOfDay? checkIn = existing?.checkIn == null ? null : TimeOfDay.fromDateTime(existing!.checkIn!);
    TimeOfDay? checkOut = existing?.checkOut == null ? null : TimeOfDay.fromDateTime(existing!.checkOut!);

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(builder: (context, setState) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: AppText(existing == null ? 'إضافة سجل حضور' : 'تعديل سجل الحضور'),
        content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
          DropdownButtonFormField<String>(
            initialValue: selectedDoctor,
            decoration: InputDecoration(labelText: tx('الدكتور')),
            items: doctors.map((d) => DropdownMenuItem(value: d.id, child: AppText(userName(d)))).toList(),
            onChanged: (v) => setState(() {
              selectedDoctor = v!;
              courseId = null;
            }),
          ),
          const SizedBox(height: 10),
          DropdownButtonFormField<String?>(
            initialValue: courseId,
            decoration: InputDecoration(labelText: tx('المادة')),
            items: [
              const DropdownMenuItem<String?>(value: null, child: AppText('عام')),
              ...s.courses.where((c) => c.doctorId == selectedDoctor).map((c) => DropdownMenuItem<String?>(value: c.id, child: AppText('${c.code} · ${c.name}'))),
            ],
            onChanged: (v) => setState(() => courseId = v),
          ),
          const SizedBox(height: 10),
          ListTile(contentPadding: EdgeInsets.zero, title: AppText('التاريخ: ${AppConfig.date(date)}'), trailing: const Icon(Icons.calendar_month_outlined), onTap: () async {
            final picked = await showDatePicker(context: context, firstDate: DateTime.now().subtract(const Duration(days: 365)), lastDate: DateTime.now().add(const Duration(days: 30)), initialDate: date);
            if (picked != null) setState(() => date = picked);
          }),
          Row(children: [
            Expanded(child: OutlinedButton.icon(onPressed: () async {
              final picked = await showTimePicker(context: context, initialTime: checkIn ?? const TimeOfDay(hour: 9, minute: 0));
              if (picked != null) setState(() => checkIn = picked);
            }, icon: const Icon(Icons.login, size: 15), label: AppText(_time(checkIn == null ? null : DateTime(2024, 1, 1, checkIn!.hour, checkIn!.minute))))),
            const SizedBox(width: 8),
            Expanded(child: OutlinedButton.icon(onPressed: () async {
              final picked = await showTimePicker(context: context, initialTime: checkOut ?? const TimeOfDay(hour: 11, minute: 0));
              if (picked != null) setState(() => checkOut = picked);
            }, icon: const Icon(Icons.logout, size: 15), label: AppText(_time(checkOut == null ? null : DateTime(2024, 1, 1, checkOut!.hour, checkOut!.minute))))),
          ]),
          const SizedBox(height: 10),
          DropdownButtonFormField<AttendanceStatus>(
            initialValue: status,
            decoration: InputDecoration(labelText: tx('الحالة')),
            items: AttendanceStatus.values.map((v) => DropdownMenuItem(value: v, child: AppText(v.label))).toList(),
            onChanged: (v) => setState(() => status = v ?? status),
          ),
          const SizedBox(height: 10),
          AppTextField(label: 'ملاحظة', controller: note, maxLines: 2),
        ])),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const AppText('إلغاء')),
          FilledButton(onPressed: () {
            DateTime? combine(TimeOfDay? time) => time == null ? null : DateTime(date.year, date.month, date.day, time.hour, time.minute);
            final record = DoctorAttendance(
              id: existing?.id ?? newId(),
              doctorId: selectedDoctor,
              courseId: courseId ?? '',
              date: date,
              checkIn: combine(checkIn),
              checkOut: combine(checkOut),
              status: status,
              note: note.text.trim(),
            );
            if (existing == null) {
              ref.read(appProvider.notifier).addDoctorAttendance(record);
            } else {
              ref.read(appProvider.notifier).updateDoctorAttendance(record);
            }
            Navigator.pop(context);
          }, child: const AppText('حفظ')),
        ],
      )),
    );
  }
}
