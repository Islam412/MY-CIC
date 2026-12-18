import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config.dart';
import '../../core/enums.dart';
import '../../core/theme.dart';
import '../../core/translations.dart';
import '../../data/models.dart';
import '../../state/app_controller.dart';
import '../common/widgets.dart';

class GroupsPage extends ConsumerStatefulWidget {
  const GroupsPage({super.key});

  @override
  ConsumerState<GroupsPage> createState() => _GroupsPageState();
}

class _GroupsPageState extends ConsumerState<GroupsPage> {
  String? _courseId;

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(appProvider);
    final me = s.currentUser!;
    final isStudent = me.role == AppRole.student;
    final isManager = me.role == AppRole.doctor || me.role == AppRole.admin;
    final courses = isManager && me.role == AppRole.doctor
        ? s.courses.where((c) => c.doctorId == me.id).toList()
        : s.courses;
    final groups = s.projectGroups.where((g) {
      if (_courseId != null && g.courseId != _courseId) return false;
      if (isStudent) return g.memberIds.contains(me.id);
      if (me.role == AppRole.doctor) return g.doctorId == me.id;
      return true;
    }).toList();
    final memberCount = groups.expand((g) => g.memberIds).toSet().length;
    final avgProgress = groups.isEmpty
        ? 0.0
        : groups.fold<double>(0, (sum, g) => sum + g.progress(s.milestones)) / groups.length;

    return ListView(
      padding: const EdgeInsets.only(bottom: 110),
      children: [
        PageHeader(
          title: isStudent ? 'مجموعات ومشاريعي' : 'مجموعات المشاريع',
          subtitle: isStudent
              ? 'تابع تقدم مجموعتك وتواصل مع الدكتور والفريق'
              : 'وزّع الطلاب على مجموعات وتابع مراحل تنفيذ المشاريع',
          actions: [
            if (isManager) ...[
              IconButton(
                tooltip: tx('توزيع تلقائي'),
                icon: const Icon(Icons.auto_mode_outlined),
                onPressed: () => _showDistributeDialog(context, ref, s, courses),
              ),
              IconButton(
                tooltip: tx('مجموعة جديدة'),
                icon: const Icon(Icons.add),
                onPressed: () => _showCreateGroup(context, ref, s, courses),
              ),
            ],
          ],
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
          child: Row(children: [
            _stat('المجموعات', '${groups.length}', Icons.groups_outlined, AppColors.blue),
            const SizedBox(width: 8),
            _stat('الطلاب', '$memberCount', Icons.people_outline, AppColors.doctor),
            const SizedBox(width: 8),
            _stat('متوسط التقدم', '${avgProgress.toStringAsFixed(0)}%', Icons.trending_up_outlined, AppColors.success),
          ]),
        ),
        SizedBox(
          height: 54,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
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
        if (groups.isEmpty)
          EmptyView(
            title: isStudent ? 'لست في أي مجموعة بعد' : 'لا توجد مجموعات بعد',
            message: isStudent ? 'سيضيفك الدكتور إلى مجموعة المشروع قريباً' : 'أنشئ مجموعة أو وزّع الطلاب تلقائياً',
            icon: Icons.groups_2_outlined,
            action: isManager
                ? FilledButton.icon(
                    onPressed: () => _showDistributeDialog(context, ref, s, courses),
                    icon: const Icon(Icons.auto_mode_outlined, size: 16),
                    label: const AppText('توزيع تلقائي للطلاب'),
                  )
                : null,
          )
        else
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
            child: Column(
              children: groups.map((g) {
                final course = s.courses.firstWhere((c) => c.id == g.courseId, orElse: () => s.courses.first);
                final progress = g.progress(s.milestones);
                final milestones = s.milestones.where((m) => m.groupId == g.id).toList();
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Row(children: [
                        CircleAvatar(
                          backgroundColor: AppColors.doctor.withValues(alpha: 0.12),
                          child: const Icon(Icons.groups_2_outlined, color: AppColors.doctor, size: 19),
                        ),
                        const SizedBox(width: 10),
                        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          AppText(g.name, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
                          AppText('${course.code} · ${tx(g.projectTitle.isEmpty ? course.name : g.projectTitle)}', style: const TextStyle(fontSize: 10.5, color: AppColors.muted), maxLines: 1, overflow: TextOverflow.ellipsis),
                        ])),
                        StatusChip(g.status.label, _groupStatusColor(g.status)),
                      ]),
                      const SizedBox(height: 14),
                      Row(children: [
                        Expanded(
                          child: LinearProgressIndicator(
                            value: (progress / 100).clamp(0, 1),
                            minHeight: 7,
                            backgroundColor: AppColors.border,
                            color: AppColors.success,
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        const SizedBox(width: 10),
                        AppText('${progress.toStringAsFixed(0)}%', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.success)),
                      ]),
                      const SizedBox(height: 10),
                      Row(children: [
                        Expanded(
                          child: Wrap(
                            spacing: 14,
                            runSpacing: 4,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Row(mainAxisSize: MainAxisSize.min, children: [
                                const Icon(Icons.flag_outlined, size: 14, color: AppColors.muted),
                                const SizedBox(width: 5),
                                AppText('${milestones.length} مرحلة', style: const TextStyle(fontSize: 10.5, color: AppColors.muted)),
                              ]),
                              Row(mainAxisSize: MainAxisSize.min, children: [
                                const Icon(Icons.chat_bubble_outline, size: 14, color: AppColors.muted),
                                const SizedBox(width: 5),
                                AppText('${s.groupMessages.where((m) => m.groupId == g.id).length} رسالة', style: const TextStyle(fontSize: 10.5, color: AppColors.muted)),
                              ]),
                            ],
                          ),
                        ),
                        if (isManager)
                          PopupMenuButton<String>(
                            icon: const Icon(Icons.more_horiz, size: 18),
                            onSelected: (v) async {
                              if (v == 'members') {
                                _showMembersDialog(context, ref, s, g);
                              } else if (v == 'delete') {
                                final ok = await confirmAction(context, title: 'حذف المجموعة؟', message: 'سيتم حذف مراحل المشروع ومحادثة المجموعة أيضاً.');
                                if (ok) ref.read(appProvider.notifier).deleteProjectGroup(g.id);
                              }
                            },
                            itemBuilder: (context) => const [
                              PopupMenuItem(value: 'members', child: AppText('توزيع الطلاب')),
                              PopupMenuItem(value: 'delete', child: AppText('حذف المجموعة')),
                            ],
                          ),
                      ]),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: g.memberIds.map((id) {
                          final student = s.users.firstWhere((u) => u.id == id, orElse: () => s.users.first);
                          return Chip(
                            visualDensity: VisualDensity.compact,
                            avatar: CircleAvatar(child: AppText(student.initials, style: const TextStyle(fontSize: 9))),
                            label: AppText(userName(student), style: const TextStyle(fontSize: 10)),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.tonal(
                          onPressed: () => _openGroup(context, g.id),
                          child: const AppText('فتح المجموعة ومتابعة المشروع'),
                        ),
                      ),
                    ]),
                  ),
                );
              }).toList(),
            ),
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
              Icon(icon, color: color, size: 19),
              const SizedBox(height: 5),
              AppText(value, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: color)),
              AppText(label, style: const TextStyle(fontSize: 9.5, color: AppColors.muted)),
            ]),
          ),
        ),
      );

  Color _groupStatusColor(ProjectStatus status) => switch (status) {
        ProjectStatus.planning => AppColors.muted,
        ProjectStatus.active => AppColors.blue,
        ProjectStatus.review => AppColors.warning,
        ProjectStatus.done => AppColors.success,
      };

  void _openGroup(BuildContext context, String groupId) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
        child: SizedBox(
          height: MediaQuery.sizeOf(context).height * 0.92,
          child: GroupDetailSheet(groupId: groupId),
        ),
      ),
    );
  }

  void _showCreateGroup(BuildContext context, WidgetRef ref, AppState s, List<Course> courses) {
    if (courses.isEmpty) {
      showMessage(context, 'لا توجد مواد متاحة لإنشاء مجموعة', error: true);
      return;
    }
    final name = TextEditingController();
    final title = TextEditingController();
    final description = TextEditingController();
    String courseId = courses.first.id;
    String doctorId = courses.first.doctorId;
    Branch branch = courses.first.branch;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(builder: (context, setState) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const AppText('مجموعة مشروع جديدة'),
        content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
          AppTextField(label: 'اسم المجموعة', controller: name),
          DropdownButtonFormField<String>(
            initialValue: courseId,
            decoration: InputDecoration(labelText: tx('المادة')),
            items: courses.map((c) => DropdownMenuItem(value: c.id, child: AppText(c.name))).toList(),
            onChanged: (v) {
              final course = courses.firstWhere((c) => c.id == v);
              setState(() {
                courseId = course.id;
                doctorId = course.doctorId;
                branch = course.branch;
              });
            },
          ),
          const SizedBox(height: 14),
          AppTextField(label: 'عنوان المشروع', controller: title),
          AppTextField(label: tx('الوصف'), controller: description, maxLines: 2),
        ])),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const AppText('إلغاء')),
          FilledButton(onPressed: () {
            if (name.text.trim().isEmpty) return;
            final group = ProjectGroup(
              id: newId(),
              name: name.text.trim(),
              courseId: courseId,
              doctorId: doctorId,
              branch: branch,
              projectTitle: title.text.trim(),
              description: description.text.trim(),
              createdAt: DateTime.now(),
            );
            ref.read(appProvider.notifier).addProjectGroup(group);
            Navigator.pop(context);
            _showMembersDialog(context, ref, s, group);
          }, child: const AppText('إنشاء')),
        ],
      )),
    );
  }

  void _showDistributeDialog(BuildContext context, WidgetRef ref, AppState s, List<Course> courses) {
    if (courses.isEmpty) {
      showMessage(context, 'لا توجد مواد متاحة للتوزيع', error: true);
      return;
    }
    String courseId = courses.first.id;
    int count = 2;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(builder: (context, setState) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const AppText('توزيع الطلاب تلقائياً'),
        content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
          DropdownButtonFormField<String>(
            initialValue: courseId,
            decoration: InputDecoration(labelText: tx('المادة')),
            items: courses.map((c) => DropdownMenuItem(value: c.id, child: AppText(c.name))).toList(),
            onChanged: (v) => setState(() => courseId = v!),
          ),
          const SizedBox(height: 16),
          Row(children: [
            const Expanded(child: AppText('عدد المجموعات', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700))),
            IconButton(onPressed: () => setState(() => count = count > 1 ? count - 1 : 1), icon: const Icon(Icons.remove_circle_outline)),
            AppText('$count', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
            IconButton(onPressed: () => setState(() => count = count < 10 ? count + 1 : 10), icon: const Icon(Icons.add_circle_outline)),
          ]),
          const SizedBox(height: 6),
          const AppText('سيتم توزيع طلاب الفرع بالتناوب على المجموعات، ويمكنك تعديل الأعضاء بعد ذلك يدوياً.', style: TextStyle(fontSize: 11, color: AppColors.muted, height: 1.5)),
        ])),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const AppText('إلغاء')),
          FilledButton(onPressed: () async {
            final course = courses.firstWhere((c) => c.id == courseId);
            final students = s.users.where((u) => u.role == AppRole.student && (course.branch == Branch.both || u.branch == course.branch || u.branch == Branch.both)).toList();
            if (students.isEmpty) {
              showMessage(context, 'لا يوجد طلاب في هذا الفرع', error: true);
              return;
            }
            final ok = await confirmAction(context, title: 'تنفيذ التوزيع؟', message: 'سيتم إنشاء $count مجموعة وتوزيع ${students.length} طالب عليها.');
            if (!ok || !context.mounted) return;
            final controller = ref.read(appProvider.notifier);
            for (var i = 0; i < count; i++) {
              final members = <String>[];
              for (var j = i; j < students.length; j += count) {
                members.add(students[j].id);
              }
              controller.addProjectGroup(ProjectGroup(
                id: newId(),
                name: 'المجموعة ${i + 1}',
                courseId: course.id,
                doctorId: course.doctorId,
                branch: course.branch == Branch.both ? Branch.zayed : course.branch,
                projectTitle: '${course.name} - مشروع الفريق',
                memberIds: members,
                status: ProjectStatus.active,
                createdAt: DateTime.now(),
              ));
            }
            Navigator.pop(context);
            showMessage(context, 'تم إنشاء $count مجموعات وتوزيع الطلاب');
          }, child: const AppText('توزيع')),
        ],
      )),
    );
  }

  void _showMembersDialog(BuildContext context, WidgetRef ref, AppState s, ProjectGroup group) {
    final selected = group.memberIds.toSet();
    final students = s.users.where((u) => u.role == AppRole.student && (group.branch == Branch.both || u.branch == group.branch || u.branch == Branch.both)).toList();
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(builder: (context, setState) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const AppText('توزيع طلاب المجموعة'),
        content: SizedBox(
          width: double.maxFinite,
          child: students.isEmpty
              ? const AppText('لا يوجد طلاب متاحون لهذا الفرع', style: TextStyle(fontSize: 12.5))
              : ListView.builder(
                  shrinkWrap: true,
                  itemCount: students.length,
                  itemBuilder: (context, index) {
                    final student = students[index];
                    return CheckboxListTile(
                      value: selected.contains(student.id),
                      title: AppText(userName(student), style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700)),
                      subtitle: AppText('${student.branch.label} · ${student.studentCode ?? ''}', style: const TextStyle(fontSize: 10.5, color: AppColors.muted)),
                      onChanged: (v) => setState(() => v == true ? selected.add(student.id) : selected.remove(student.id)),
                    );
                  },
                ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const AppText('إلغاء')),
          FilledButton(onPressed: () {
            ref.read(appProvider.notifier).updateProjectGroup(group.copyWith(memberIds: selected.toList(), status: selected.isEmpty ? ProjectStatus.planning : ProjectStatus.active));
            Navigator.pop(context);
            showMessage(context, 'تم تحديث أعضاء المجموعة');
          }, child: const AppText('حفظ')),
        ],
      )),
    );
  }
}

class GroupDetailSheet extends ConsumerStatefulWidget {
  final String groupId;
  const GroupDetailSheet({super.key, required this.groupId});

  @override
  ConsumerState<GroupDetailSheet> createState() => _GroupDetailSheetState();
}

class _GroupDetailSheetState extends ConsumerState<GroupDetailSheet> {
  final _message = TextEditingController();

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(appProvider);
    final me = s.currentUser!;
    final controller = ref.read(appProvider.notifier);
    final group = s.projectGroups.where((g) => g.id == widget.groupId).cast<ProjectGroup?>().firstOrNull;
    if (group == null) return const Center(child: AppText('تم حذف هذه المجموعة'));
    final isManager = me.role == AppRole.doctor || me.role == AppRole.admin;
    final milestones = s.milestones.where((m) => m.groupId == group.id).toList()
      ..sort((a, b) => a.dueDate.compareTo(b.dueDate));
    final messages = s.groupMessages.where((m) => m.groupId == group.id).toList()
      ..sort((a, b) => a.at.compareTo(b.at));
    final progress = group.progress(s.milestones);

    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(children: [
        Center(child: Container(width: 42, height: 4, margin: const EdgeInsets.only(top: 12), decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(4)))),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 12),
          child: Row(children: [
            CircleAvatar(backgroundColor: AppColors.doctor.withValues(alpha: 0.12), child: const Icon(Icons.groups_2_outlined, color: AppColors.doctor, size: 19)),
            const SizedBox(width: 10),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              AppText(group.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
              AppText(group.projectTitle.isEmpty ? 'بدون عنوان مشروع' : group.projectTitle, style: const TextStyle(fontSize: 11, color: AppColors.muted)),
            ])),
            if (isManager)
              DropdownButton<ProjectStatus>(
                value: group.status,
                items: ProjectStatus.values.map((v) => DropdownMenuItem(value: v, child: AppText(v.label, style: const TextStyle(fontSize: 10)))).toList(),
                onChanged: (v) {
                  if (v != null) controller.updateProjectGroup(group.copyWith(status: v));
                },
              ),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
          child: Row(children: [
            Expanded(child: LinearProgressIndicator(value: (progress / 100).clamp(0, 1), minHeight: 7, backgroundColor: AppColors.border, color: AppColors.success, borderRadius: BorderRadius.circular(8))),
            const SizedBox(width: 10),
            AppText('تقدم المشروع ${progress.toStringAsFixed(0)}%', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: AppColors.success)),
          ]),
        ),
        DefaultTabController(
          length: 2,
          child: Expanded(
            child: Column(children: [
              TabBar(tabs: [
                Tab(icon: Icon(Icons.flag_outlined, size: 18), text: tx('مراحل المشروع')),
                Tab(icon: Icon(Icons.chat_bubble_outline, size: 18), text: tx('جروب المجموعة')),
              ]),
              Expanded(
                child: TabBarView(children: [
                ListView(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                  children: [
                    if (isManager)
                      Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: FilledButton.tonal(
                          onPressed: () => _showAddMilestone(context, ref, group),
                          child: const Row(mainAxisSize: MainAxisSize.min, children: [
                            Icon(Icons.add, size: 16),
                            SizedBox(width: 6),
                            AppText('مرحلة جديدة'),
                          ]),
                        ),
                      ),
                    if (milestones.isEmpty)
                      const EmptyView(title: 'لا توجد مراحل بعد', message: 'أضف مراحل المشروع لمتابعة التقدم', icon: Icons.flag_outlined)
                    else
                      ...milestones.map((m) => Card(
                            margin: const EdgeInsets.only(bottom: 10),
                            child: Padding(
                              padding: const EdgeInsets.all(14),
                              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                Row(children: [
                                  Expanded(child: AppText(m.title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800))),
                                  StatusChip(m.status.label, _milestoneColor(m.status)),
                                ]),
                                if (m.description.isNotEmpty) ...[
                                  const SizedBox(height: 6),
                                  AppText(m.description, style: const TextStyle(fontSize: 11, color: AppColors.muted)),
                                ],
                                const SizedBox(height: 10),
                                Row(children: [
                                  Expanded(child: LinearProgressIndicator(value: (m.progress / 100).clamp(0, 1), minHeight: 6, backgroundColor: AppColors.border, color: _milestoneColor(m.status), borderRadius: BorderRadius.circular(8))),
                                  const SizedBox(width: 8),
                                  AppText('${m.progress.toStringAsFixed(0)}%', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800)),
                                ]),
                                const SizedBox(height: 6),
                                Row(children: [
                                  const Icon(Icons.event_outlined, size: 13, color: AppColors.muted),
                                  const SizedBox(width: 4),
                                  AppText('الاستحقاق: ${AppConfig.date(m.dueDate)}', style: const TextStyle(fontSize: 10, color: AppColors.muted)),
                                ]),
                                if (m.feedback.isNotEmpty) ...[
                                  const SizedBox(height: 10),
                                  Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(color: AppColors.gold.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10)),
                                    child: AppText('ملاحظة الدكتور: ${m.feedback}', style: const TextStyle(fontSize: 11, color: AppColors.navy)),
                                  ),
                                ],
                                if (isManager) ...[
                                  const SizedBox(height: 8),
                                  Slider(
                                    value: m.progress.clamp(0, 100).toDouble(),
                                    max: 100,
                                    divisions: 10,
                                    label: '${m.progress.round()}%',
                                    onChanged: (v) => controller.updateMilestone(m.copyWith(progress: v, status: v >= 100 ? MilestoneStatus.submitted : MilestoneStatus.inProgress, updatedBy: me.id)),
                                  ),
                                  Row(children: [
                                    Expanded(child: OutlinedButton.icon(
                                      onPressed: () => _showReviewDialog(context, ref, m, group),
                                      icon: const Icon(Icons.rate_review_outlined, size: 15),
                                      label: const AppText('مراجعة وتغذية راجعة'),
                                    )),
                                    IconButton(
                                      tooltip: tx('حذف المرحلة'),
                                      onPressed: () => controller.deleteMilestone(m.id),
                                      icon: const Icon(Icons.delete_outline, size: 17, color: AppColors.danger),
                                    ),
                                  ]),
                                ] else if (m.status != MilestoneStatus.submitted && m.status != MilestoneStatus.reviewed) ...[
                                  const SizedBox(height: 10),
                                  SizedBox(
                                    width: double.infinity,
                                    child: FilledButton.icon(
                                      onPressed: () {
                                        controller.updateMilestone(m.copyWith(progress: 100, status: MilestoneStatus.submitted, updatedBy: me.id));
                                        controller.notify('تسليم مرحلة مشروع', '${group.name} · ${m.title}', AppNotificationType.academic, targetUserId: group.doctorId);
                                        showMessage(context, 'تم تسليم المرحلة للدكتور');
                                      },
                                      icon: const Icon(Icons.send_outlined, size: 16),
                                      label: const AppText('تسليم هذه المرحلة'),
                                    ),
                                  ),
                                ],
                              ]),
                            ),
                          )),
                  ],
                ),
                Column(children: [
                  Expanded(
                    child: messages.isEmpty
                        ? const EmptyView(title: 'لا توجد رسائل بعد', message: 'ابدأ محادثة المجموعة هنا', icon: Icons.chat_bubble_outline)
                        : ListView.builder(
                            padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
                            itemCount: messages.length,
                            itemBuilder: (context, index) {
                              final msg = messages[index];
                              final sender = s.users.firstWhere((u) => u.id == msg.senderId, orElse: () => s.users.first);
                              final mine = msg.senderId == me.id;
                              return Align(
                                alignment: mine ? Alignment.centerLeft : Alignment.centerRight,
                                child: Container(
                                  margin: const EdgeInsets.only(bottom: 10),
                                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                  constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.76),
                                  decoration: BoxDecoration(
                                    color: mine ? AppColors.blue.withValues(alpha: 0.12) : AppColors.border.withValues(alpha: 0.25),
                                    borderRadius: BorderRadius.only(
                                      topLeft: const Radius.circular(14),
                                      topRight: const Radius.circular(14),
                                      bottomLeft: Radius.circular(mine ? 0 : 14),
                                      bottomRight: Radius.circular(mine ? 14 : 0),
                                    ),
                                  ),
                                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                    AppText(userName(sender), style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: AppColors.doctor)),
                                    const SizedBox(height: 5),
                                    AppText(msg.text, style: const TextStyle(fontSize: 12.5)),
                                    const SizedBox(height: 4),
                                    AppText(AppConfig.date(msg.at), style: const TextStyle(fontSize: 9, color: AppColors.muted)),
                                  ]),
                                ),
                              );
                            },
                          ),
                  ),
                  SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                      child: Row(children: [
                        Expanded(child: TextField(controller: _message, decoration: InputDecoration(hintText: tx('اكتب رسالتك للمجموعة...'), prefixIcon: const Icon(Icons.message_outlined)))),
                        const SizedBox(width: 8),
                        IconButton.filled(
                          onPressed: () {
                            final text = _message.text.trim();
                            if (text.isEmpty) return;
                            controller.addGroupMessage(GroupMessage(id: newId(), groupId: group.id, senderId: me.id, text: text, at: DateTime.now()));
                            _message.clear();
                          },
                          icon: const Icon(Icons.send),
                        ),
                      ]),
                    ),
                  ),
                ]),
                ]),
              ),
            ]),
          ),
        ),
      ]),
    );
  }

  Color _milestoneColor(MilestoneStatus status) => switch (status) {
        MilestoneStatus.pending => AppColors.muted,
        MilestoneStatus.inProgress => AppColors.blue,
        MilestoneStatus.submitted => AppColors.warning,
        MilestoneStatus.reviewed => AppColors.success,
      };

  void _showAddMilestone(BuildContext context, WidgetRef ref, ProjectGroup group) {
    final title = TextEditingController();
    final description = TextEditingController();
    var due = DateTime.now().add(const Duration(days: 7));
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(builder: (context, setState) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const AppText('مرحلة مشروع جديدة'),
        content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
          AppTextField(label: 'عنوان المرحلة', controller: title),
          AppTextField(label: tx('الوصف'), controller: description, maxLines: 2),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: AppText('الموعد: ${AppConfig.date(due)}'),
            trailing: const Icon(Icons.calendar_month_outlined),
            onTap: () async {
              final picked = await showDatePicker(context: context, firstDate: DateTime.now(), lastDate: DateTime.now().add(const Duration(days: 365)), initialDate: due);
              if (picked != null) setState(() => due = picked);
            },
          ),
        ])),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const AppText('إلغاء')),
          FilledButton(onPressed: () {
            if (title.text.trim().isEmpty) return;
            ref.read(appProvider.notifier).addMilestone(ProjectMilestone(
              id: newId(),
              groupId: group.id,
              title: title.text.trim(),
              description: description.text.trim(),
              dueDate: due,
              updatedAt: DateTime.now(),
              updatedBy: ref.read(appProvider).currentUser!.id,
            ));
            Navigator.pop(context);
            showMessage(context, 'تمت إضافة المرحلة');
          }, child: const AppText('إضافة')),
        ],
      )),
    );
  }

  void _showReviewDialog(BuildContext context, WidgetRef ref, ProjectMilestone milestone, ProjectGroup group) {
    final feedback = TextEditingController(text: milestone.feedback);
    var status = MilestoneStatus.reviewed;
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(builder: (context, setState) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const AppText('مراجعة مرحلة المشروع'),
        content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
          AppText(milestone.title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
          const SizedBox(height: 12),
          AppTextField(label: 'ملاحظات للطلاب', controller: feedback, maxLines: 3),
          DropdownButtonFormField<MilestoneStatus>(
            initialValue: status,
            decoration: InputDecoration(labelText: tx('حالة المرحلة')),
            items: MilestoneStatus.values.map((v) => DropdownMenuItem(value: v, child: AppText(v.label))).toList(),
            onChanged: (v) => setState(() => status = v ?? status),
          ),
        ])),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const AppText('إلغاء')),
          FilledButton(onPressed: () {
            final controller = ref.read(appProvider.notifier);
            controller.updateMilestone(milestone.copyWith(feedback: feedback.text.trim(), status: status, updatedBy: ref.read(appProvider).currentUser!.id));
            for (final id in group.memberIds) {
              controller.notify('مراجعة مشروعك', '${group.name} · ${milestone.title}: ${status.label}', AppNotificationType.academic, targetUserId: id);
            }
            Navigator.pop(context);
            showMessage(context, 'تم حفظ المراجعة وإرسال الملاحظات');
          }, child: const AppText('حفظ')),
        ],
      )),
    );
  }
}
