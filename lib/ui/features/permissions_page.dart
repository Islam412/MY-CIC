import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/enums.dart';
import '../../core/permissions.dart';
import '../../core/system_tables.dart';
import '../../core/theme.dart';
import '../../core/translations.dart';
import '../../data/models.dart';
import '../../state/app_controller.dart';
import '../common/table_selector.dart';
import '../common/widgets.dart';

class PermissionsPage extends ConsumerStatefulWidget {
  const PermissionsPage({super.key});

  @override
  ConsumerState<PermissionsPage> createState() => _PermissionsPageState();
}

class _PermissionsPageState extends ConsumerState<PermissionsPage> {
  int _tab = 0;
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(appProvider);
    final me = s.currentUser!;
    if (!Permissions.can(me, Permission.managePermissions)) {
      return ListView(
        padding: const EdgeInsets.only(bottom: 100),
        children: const [
          PageHeader(title: 'الأدوار والصلاحيات', subtitle: 'إدارة مجموعات الصلاحيات والمستخدمين'),
          EmptyView(
            title: 'لا تملك صلاحية إدارة الصلاحيات',
            message: 'تواصل مع مسؤول النظام لمنحك صلاحية «إدارة الصلاحيات والمجموعات».',
            icon: Icons.lock_outline,
          ),
        ],
      );
    }

    return ListView(
      padding: const EdgeInsets.only(bottom: 110),
      children: [
        PageHeader(
          title: 'الأدوار والصلاحيات',
          subtitle: 'أنشئ مجموعات صلاحيات وأسندها للمستخدمين وتحكم في كل صلاحية مباشرة',
          actions: [
            IconButton(
              tooltip: tx('مجموعة صلاحيات جديدة'),
              onPressed: () => _showGroupEditor(context, ref),
              icon: const Icon(Icons.group_add_outlined),
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth >= 700 ? 4 : 2;
              return GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: columns,
                childAspectRatio: 1.2,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                children: [
                  StatCard(label: 'مجموعات الصلاحيات', value: '${s.permissionGroups.length}', icon: Icons.folder_shared_outlined, color: AppColors.blue),
                  StatCard(label: 'المستخدمون', value: '${s.users.length}', icon: Icons.people_outline, color: AppColors.teal),
                  StatCard(label: 'الصلاحيات', value: '${Permission.values.length}', icon: Icons.verified_user_outlined, color: AppColors.doctor),
                  StatCard(label: 'الجداول والوحدات', value: '${SystemTable.values.length}', icon: Icons.table_chart_outlined, color: AppColors.gold),
                  StatCard(label: 'الأحداث', value: '${s.auditLog.length}', icon: Icons.history, color: AppColors.finance),
                ],
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: SegmentedButton<int>(
            segments: const [
              ButtonSegment(value: 0, label: AppText('المجموعات'), icon: Icon(Icons.folder_shared_outlined, size: 16)),
              ButtonSegment(value: 1, label: AppText('المستخدمون'), icon: Icon(Icons.people_outline, size: 16)),
              ButtonSegment(value: 2, label: AppText('سجل النشاط'), icon: Icon(Icons.history, size: 16)),
            ],
            selected: {_tab},
            onSelectionChanged: (v) => setState(() => _tab = v.first),
          ),
        ),
        if (_tab == 0) ..._groupsTab(context, s) else if (_tab == 1) ..._usersTab(context, s) else ..._auditTab(context, s),
      ],
    );
  }

  List<Widget> _groupsTab(BuildContext context, AppState s) {
    if (s.permissionGroups.isEmpty) {
      return [
        EmptyView(
          title: 'لا توجد مجموعات صلاحيات',
          message: 'ابدأ بإنشاء مجموعة وأضف إليها الصلاحيات التي تريد منحها لمجموعة من المستخدمين.',
          icon: Icons.folder_off_outlined,
          action: FilledButton.icon(
            onPressed: () => _showGroupEditor(context, ref),
            icon: const Icon(Icons.add),
            label: const AppText('مجموعة جديدة'),
          ),
        ),
      ];
    }
    return [
      SectionTitle(
        'مجموعات الصلاحيات (${s.permissionGroups.length})',
        trailing: FilledButton.icon(
          onPressed: () => _showGroupEditor(context, ref),
          icon: const Icon(Icons.add, size: 16),
          label: const AppText('مجموعة جديدة'),
        ),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
        child: Column(
          children: s.permissionGroups.map((group) {
            final members = s.users.where((u) => u.permissionGroupIds.contains(group.id)).length;
            final permissions = group.permissions.map(PermissionX.parse).whereType<Permission>().toList();
            return Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      CircleAvatar(
                        backgroundColor: AppColors.doctor.withValues(alpha: 0.12),
                        child: const Icon(Icons.folder_shared_outlined, color: AppColors.doctor, size: 19),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            AppText(group.name, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
                            if (group.description.isNotEmpty)
                              AppText(group.description, style: const TextStyle(fontSize: 11, color: AppColors.muted)),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: tx('تعديل المجموعة'),
                        visualDensity: VisualDensity.compact,
                        icon: const Icon(Icons.edit_outlined, size: 18),
                        onPressed: () => _showGroupEditor(context, ref, group: group),
                      ),
                      IconButton(
                        tooltip: tx('حذف المجموعة'),
                        visualDensity: VisualDensity.compact,
                        icon: const Icon(Icons.delete_outline, size: 18, color: AppColors.danger),
                        onPressed: () => _deleteGroup(context, group),
                      ),
                    ]),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        StatusChip('${permissions.length} صلاحية', AppColors.blue),
                        StatusChip('$members مستخدم', AppColors.teal),
                        StatusChip('${group.tableIds.length} جدول/وحدة', AppColors.gold),
                      ],
                    ),
                    if (permissions.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: permissions
                            .map((p) => StatusChip(p.label, _categoryColor(p.category)))
                            .toList(),
                      ),
                    ],
                    if (group.tableIds.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      const AppText('الجداول والوحدات المفتوحة:', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800, color: AppColors.muted)),
                      const SizedBox(height: 6),
                      SystemTableChips(tableIds: group.tableIds, color: AppColors.gold, maxVisible: 5),
                    ],
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ),
    ];
  }

  List<Widget> _usersTab(BuildContext context, AppState s) {
    final query = _query.trim().toLowerCase();
    final users = s.users.where((u) {
      if (query.isEmpty) return true;
      return u.name.toLowerCase().contains(query) ||
          u.nameEn.toLowerCase().contains(query) ||
          u.email.toLowerCase().contains(query) ||
          (u.academicNumber ?? '').toLowerCase().contains(query);
    }).toList();
    return [
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
        child: TextField(
          onChanged: (v) => setState(() => _query = v),
          decoration: InputDecoration(hintText: tx('ابحث عن مستخدم بالاسم أو البريد...'), prefixIcon: Icon(Icons.search)),
        ),
      ),
      const SectionTitle('صلاحيات المستخدمين'),
      if (users.isEmpty)
        const EmptyView(title: 'لا يوجد مستخدمون مطابقون', icon: Icons.person_search_outlined)
      else
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
          child: Column(
            children: users.map((u) {
              final color = AppColors.roleColor(u.role);
              final isAdmin = u.role == AppRole.admin;
              final effective = Permissions.effective(u);
              final groupNames = s.permissionGroups.where((g) => u.permissionGroupIds.contains(g.id)).map((g) => g.name).toList();
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  leading: CircleAvatar(
                    backgroundColor: color.withValues(alpha: 0.13),
                    child: AppText(u.initials, style: TextStyle(color: color, fontWeight: FontWeight.w800, fontSize: 12)),
                  ),
                  title: AppText(userName(u), style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800)),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        AppText('${u.email} · ${u.role.label}', style: const TextStyle(fontSize: 10.5, color: AppColors.muted)),
                        if (isAdmin)
                          const StatusChip('كل الصلاحيات', AppColors.admin)
                        else
                          StatusChip('${effective.length} صلاحية', color),
                        if (isAdmin)
                          const StatusChip('كل الجداول', AppColors.gold)
                        else
                          StatusChip('${u.tables.length} جدول', AppColors.gold),
                        if (u.directPermissions.isNotEmpty)
                          StatusChip('${u.directPermissions.length} مباشرة', AppColors.gold),
                        if (u.deniedPermissions.isNotEmpty)
                          StatusChip('${u.deniedPermissions.length} ممنوعة', AppColors.danger),
                        ...groupNames.map((name) => StatusChip(name, AppColors.doctor)),
                      ],
                    ),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        tooltip: tx('إعادة تعيين كلمة المرور'),
                        icon: const Icon(Icons.password_outlined, size: 18),
                        onPressed: () => _showResetPassword(context, ref, u),
                      ),
                      FilledButton.tonalIcon(
                        onPressed: () => _showUserPermissions(context, ref, u),
                        icon: const Icon(Icons.tune, size: 16),
                        label: const AppText('تخصيص'),
                      ),
                    ],
                  ),
                  onTap: () => _showUserPermissions(context, ref, u),
                ),
              );
            }).toList(),
          ),
        ),
    ];
  }

  List<Widget> _auditTab(BuildContext context, AppState s) {
    final entries = s.auditLog;
    return [
      const SectionTitle('سجل النشاط'),
      if (entries.isEmpty)
        const EmptyView(title: 'لا توجد أحداث مسجلة', message: 'ستظهر هنا عمليات إضافة المستخدمين وتعديل الصلاحيات.', icon: Icons.history)
      else
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
          child: Column(
            children: entries.map((entry) {
              final actor = s.users.where((u) => u.id == entry.actorId).cast<AppUser?>().firstOrNull;
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: AppColors.blue.withValues(alpha: 0.1),
                    child: const Icon(Icons.history, color: AppColors.blue, size: 18),
                  ),
                  title: AppText(entry.action, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
                  subtitle: AppText(
                    '${entry.details.isEmpty ? '' : '${entry.details}\n'}${actor == null ? 'النظام' : userName(actor)} · ${_dateTime(entry.at)}',
                    style: const TextStyle(fontSize: 10.5, color: AppColors.muted, height: 1.5),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
    ];
  }

  Color _categoryColor(PermissionCategory category) => switch (category) {
        PermissionCategory.administration => AppColors.admin,
        PermissionCategory.academic => AppColors.blue,
        PermissionCategory.analytics => AppColors.doctor,
        PermissionCategory.finance => AppColors.finance,
        PermissionCategory.support => AppColors.technical,
        PermissionCategory.content => AppColors.gold,
      };

  String _dateTime(DateTime d) =>
      '${d.year}/${d.month.toString().padLeft(2, '0')}/${d.day.toString().padLeft(2, '0')} ${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

  Future<void> _deleteGroup(BuildContext context, PermissionGroup group) async {
    final ok = await confirmAction(
      context,
      title: 'حذف مجموعة «${group.name}»؟',
      message: 'سيتم إزالة كل الصلاحيات التي يمنحها هذه المجموعة من المستخدمين المعينين فيها.',
      danger: true,
    );
    if (!ok || !context.mounted) return;
    ref.read(appProvider.notifier).deletePermissionGroup(group.id);
    showMessage(context, 'تم حذف مجموعة الصلاحيات');
  }

  void _showGroupEditor(BuildContext context, WidgetRef ref, {PermissionGroup? group}) {
    final name = TextEditingController(text: group?.name ?? '');
    final description = TextEditingController(text: group?.description ?? '');
    final selected = <String>{...?group?.permissions};
    final selectedTables = <String>{...?group?.tableIds};
    final maxWidth = MediaQuery.sizeOf(context).width;

    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(builder: (dialogContext, setState) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: AppText(group == null ? 'مجموعة صلاحيات جديدة' : 'تعديل مجموعة الصلاحيات', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
          content: SizedBox(
            width: maxWidth > 640 ? 560 : maxWidth * 0.82,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppTextField(label: 'اسم المجموعة', controller: name, hint: 'مثال: مشرف أكاديمي'),
                  const SizedBox(height: 10),
                  AppTextField(label: 'وصف مختصر (اختياري)', controller: description, maxLines: 2),
                  const SizedBox(height: 16),
                  Row(children: [
                    Expanded(child: AppText('الصلاحيات (${selected.length})', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800))),
                    TextButton(
                      onPressed: () => setState(() {
                        if (selected.length == Permission.values.length) {
                          selected.clear();
                        } else {
                          selected
                            ..clear()
                            ..addAll(Permission.values.map((p) => p.name));
                        }
                      }),
                      child: AppText(selected.length == Permission.values.length ? 'إلغاء الكل' : 'تحديد الكل'),
                    ),
                  ]),
                  ...PermissionCategory.values.map((category) => _groupPermissionCategory(category, selected, setState)),
                  const Divider(height: 28),
                  Row(children: [
                    Expanded(
                      child: AppText('الجداول والوحدات المسموحة (${selectedTables.length})', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
                    ),
                  ]),
                  const SizedBox(height: 4),
                  SystemTableSelector(
                    selected: selectedTables,
                    onChanged: (next) => setState(() {
                      selectedTables
                        ..clear()
                        ..addAll(next);
                    }),
                    emptyHint: 'بدون تحديد: المجموعة تمنح الصلاحيات فقط دون تغيير جداول المستخدمين. اختر أي جدول أو وحدة نظام تريد فتحها لأعضاء المجموعة.',
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialogContext), child: const AppText('إلغاء')),
            FilledButton(
              onPressed: () {
                if (name.text.trim().isEmpty) {
                  showMessage(dialogContext, 'أدخل اسم المجموعة', error: true);
                  return;
                }
                final now = DateTime.now();
                final saved = ref.read(appProvider.notifier).savePermissionGroup(PermissionGroup(
                      id: group?.id ?? newId(),
                      name: name.text.trim(),
                      description: description.text.trim(),
                      permissions: selected.toList(),
                      tableIds: selectedTables.toList(),
                      createdAt: group?.createdAt ?? now,
                      updatedAt: now,
                    ));
                if (!saved) {
                  showMessage(dialogContext, 'لا تملك صلاحية حفظ المجموعات', error: true);
                  return;
                }
                Navigator.pop(dialogContext);
                showMessage(context, group == null ? 'تم إنشاء مجموعة الصلاحيات' : 'تم تحديث مجموعة الصلاحيات');
              },
              child: const AppText('حفظ'),
            ),
          ],
        );
      }),
    );
  }

  Widget _groupPermissionCategory(PermissionCategory category, Set<String> selected, StateSetter setState) {
    final items = Permissions.grouped(category);
    if (items.isEmpty) return const SizedBox.shrink();
    final allSelected = items.every((p) => selected.contains(p.name));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 12, bottom: 2),
          child: Row(children: [
            Icon(category.icon, size: 16, color: _categoryColor(category)),
            const SizedBox(width: 6),
            Expanded(child: AppText(category.label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: _categoryColor(category)))),
            InkWell(
              onTap: () => setState(() {
                if (allSelected) {
                  for (final p in items) {
                    selected.remove(p.name);
                  }
                } else {
                  for (final p in items) {
                    selected.add(p.name);
                  }
                }
              }),
              child: AppText(allSelected ? 'إلغاء' : 'الكل', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: _categoryColor(category))),
            ),
          ]),
        ),
        ...items.map((p) => CheckboxListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              value: selected.contains(p.name),
              title: AppText(p.label, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700)),
              subtitle: AppText(p.description, style: const TextStyle(fontSize: 10, color: AppColors.muted)),
              onChanged: (v) => setState(() {
                if (v == true) {
                  selected.add(p.name);
                } else {
                  selected.remove(p.name);
                }
              }),
            )),
      ],
    );
  }

  void _showUserPermissions(BuildContext context, WidgetRef ref, AppUser user) {
    final groups = ref.read(appProvider).permissionGroups;
    final selectedGroups = <String>{...user.permissionGroupIds};
    final direct = <String>{...user.directPermissions};
    final denied = <String>{...user.deniedPermissions};
    final selectedTables = <String>{...user.tableIds};

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => StatefulBuilder(builder: (sheetContext, setState) {
        final isAdmin = user.role == AppRole.admin;
        final inherited = <String>{
          ...Permissions.defaultsForRole(user.role).map((p) => p.name),
          ...Permissions.fromGroups(groups.where((g) => selectedGroups.contains(g.id))).map((p) => p.name),
        };
        final groupTables = Tables.normalizeIds(
          groups.where((g) => selectedGroups.contains(g.id)).expand((g) => g.tableIds),
        );
        final tableEmptyHint = groupTables.isNotEmpty
            ? 'المجموعات المختارة تفتح ${groupTables.length} جدول/وحدة. أضف تحديداً هنا لمنح الحساب وحدات إضافية، أو اتركه فارغاً للاكتفاء بجداول المجموعات.'
            : 'اترك التحديد فارغاً ليحصل الحساب على جداول دوره الافتراضية (${Tables.defaultIdsForRole(user.role).length} وحدة). أي تحديد هنا يستبدل الافتراضي ويحدد ما يمكن للحساب فتحه.';
        return Container(
          constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(sheetContext).height * 0.92),
          decoration: BoxDecoration(
            color: Theme.of(sheetContext).colorScheme.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              const SizedBox(height: 10),
              Container(width: 42, height: 4, decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(4))),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 12, 8),
                child: Row(children: [
                  CircleAvatar(
                    backgroundColor: AppColors.roleColor(user.role).withValues(alpha: 0.13),
                    child: AppText(user.initials, style: TextStyle(color: AppColors.roleColor(user.role), fontWeight: FontWeight.w800, fontSize: 12)),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      AppText('صلاحيات ${userName(user)}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                      AppText('${user.email} · ${user.role.label}', style: const TextStyle(fontSize: 11, color: AppColors.muted)),
                    ]),
                  ),
                  IconButton(tooltip: tx('إغلاق'), onPressed: () => Navigator.pop(sheetContext), icon: const Icon(Icons.close)),
                ]),
              ),
              const Divider(height: 1),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.fromLTRB(20, 12, 20, 20),
                  children: [
                    if (isAdmin)
                      Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(color: AppColors.admin.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(14)),
                        child: const Row(children: [
                          Icon(Icons.verified_user, color: AppColors.admin, size: 18),
                          SizedBox(width: 8),
                          Expanded(child: AppText('حساب الإدارة يملك جميع الصلاحيات وجميع الجداول والوحدات دائماً ولا يمكن منعه منها.', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600))),
                        ]),
                      ),
                    AppText('مجموعات الصلاحيات', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: Theme.of(sheetContext).colorScheme.primary)),
                    const SizedBox(height: 6),
                    if (groups.isEmpty)
                      const AppText('لا توجد مجموعات بعد. أنشئ مجموعة من تبويب المجموعات.', style: TextStyle(fontSize: 11, color: AppColors.muted))
                    else
                      ...groups.map((g) {
                        final count = g.permissions.length;
                        return CheckboxListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          controlAffinity: ListTileControlAffinity.leading,
                          value: selectedGroups.contains(g.id),
                          title: AppText('${g.name} · $count صلاحية', style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700)),
                          subtitle: g.description.isEmpty ? null : AppText(g.description, style: const TextStyle(fontSize: 10, color: AppColors.muted)),
                          onChanged: (v) => setState(() {
                            if (v == true) {
                              selectedGroups.add(g.id);
                            } else {
                              selectedGroups.remove(g.id);
                            }
                          }),
                        );
                      }),
                    if (!isAdmin) ...[
                      const Divider(height: 28),
                      AppText('الجداول والوحدات المخصصة للحساب', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: Theme.of(sheetContext).colorScheme.primary)),
                      const SizedBox(height: 4),
                      if (groupTables.isNotEmpty) ...[
                        const AppText('وحدات مفتوحة من المجموعات المختارة:', style: TextStyle(fontSize: 10.5, color: AppColors.muted, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 6),
                        SystemTableChips(tableIds: groupTables, color: AppColors.doctor, maxVisible: 6),
                        const SizedBox(height: 8),
                      ],
                      SystemTableSelector(
                        selected: selectedTables,
                        onChanged: (next) => setState(() {
                          selectedTables
                            ..clear()
                            ..addAll(next);
                        }),
                        emptyHint: tableEmptyHint,
                      ),
                      const Divider(height: 28),
                      AppText('صلاحيات مباشرة (تجاوز المجموعات)', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: Theme.of(sheetContext).colorScheme.primary)),
                      const SizedBox(height: 2),
                      const AppText('✔ = منح مباشر · 🚫 = منع صريح حتى لو منحها الدور أو المجموعة.', style: TextStyle(fontSize: 10.5, color: AppColors.muted)),
                      const SizedBox(height: 6),
                      ...PermissionCategory.values.map((category) {
                        final items = Permissions.grouped(category);
                        if (items.isEmpty) return const SizedBox.shrink();
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(top: 12, bottom: 2),
                              child: Row(children: [
                                Icon(category.icon, size: 16, color: _categoryColor(category)),
                                const SizedBox(width: 6),
                                AppText(category.label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: _categoryColor(category))),
                              ]),
                            ),
                            ...items.map((p) {
                              final allowed = direct.contains(p.name);
                              final blocked = denied.contains(p.name);
                              final inheritedAllowed = inherited.contains(p.name);
                              return ListTile(
                                dense: true,
                                contentPadding: EdgeInsets.zero,
                                leading: Checkbox(
                                  value: allowed,
                                  onChanged: (v) => setState(() {
                                    if (v == true) {
                                      direct.add(p.name);
                                      denied.remove(p.name);
                                    } else {
                                      direct.remove(p.name);
                                    }
                                  }),
                                ),
                                title: Row(children: [
                                  Flexible(child: AppText(p.label, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700))),
                                  if (inheritedAllowed && !blocked) ...[
                                    const SizedBox(width: 6),
                                    const StatusChip('موروثة', AppColors.muted),
                                  ],
                                  if (blocked) ...[
                                    const SizedBox(width: 6),
                                    const StatusChip('ممنوعة', AppColors.danger),
                                  ],
                                ]),
                                trailing: IconButton(
                                  tooltip: blocked ? 'إلغاء المنع' : 'منع هذه الصلاحية',
                                  icon: Icon(blocked ? Icons.block : Icons.block_outlined, size: 18, color: blocked ? AppColors.danger : AppColors.muted),
                                  onPressed: () => setState(() {
                                    if (blocked) {
                                      denied.remove(p.name);
                                    } else {
                                      denied.add(p.name);
                                      direct.remove(p.name);
                                    }
                                  }),
                                ),
                                onTap: () => setState(() {
                                  if (allowed) {
                                    direct.remove(p.name);
                                  } else {
                                    direct.add(p.name);
                                    denied.remove(p.name);
                                  }
                                }),
                              );
                            }),
                          ],
                        );
                      }),
                    ],
                  ],
                ),
              ),
              SafeArea(
                top: false,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(20, 8, 20, 12),
                  child: Row(children: [
                    Expanded(child: OutlinedButton(onPressed: () => Navigator.pop(sheetContext), child: const AppText('إلغاء'))),
                    const SizedBox(width: 10),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () {
                          final ok = ref.read(appProvider.notifier).setUserPermissions(
                                user.id,
                                groupIds: selectedGroups.toList(),
                                directPermissions: direct.toList(),
                                deniedPermissions: denied.toList(),
                                tableIds: selectedTables.toList(),
                              );
                          Navigator.pop(sheetContext);
                          showMessage(context, ok ? 'تم حفظ صلاحيات ${userName(user)}' : 'تعذر حفظ الصلاحيات', error: !ok);
                        },
                        icon: const Icon(Icons.save_outlined, size: 17),
                        label: const AppText('حفظ الصلاحيات'),
                      ),
                    ),
                  ]),
                ),
              ),
            ],
          ),
        );
      }),
    );
  }

  void _showResetPassword(BuildContext context, WidgetRef ref, AppUser user) {
    final password = TextEditingController();
    final maxWidth = MediaQuery.sizeOf(context).width;
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: AppText('إعادة تعيين كلمة مرور ${user.name}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
        content: SizedBox(
          width: maxWidth > 520 ? 420 : maxWidth * 0.82,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const AppText('ستُطلب من المستخدم عند أول دخول. لا تشارك كلمة المرور عبر قنوات غير آمنة.', style: TextStyle(fontSize: 11, color: AppColors.muted)),
              const SizedBox(height: 12),
              AppTextField(label: 'كلمة المرور الجديدة', controller: password, obscure: true),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const AppText('إلغاء')),
          FilledButton(
            onPressed: () {
              final error = ref.read(appProvider.notifier).resetPassword(user.id, password.text);
              if (error != null) {
                showMessage(dialogContext, error, error: true);
                return;
              }
              Navigator.pop(dialogContext);
              showMessage(context, 'تم تعيين كلمة مرور جديدة لـ ${userName(user)}');
            },
            child: const AppText('تعيين'),
          ),
        ],
      ),
    );
  }
}
