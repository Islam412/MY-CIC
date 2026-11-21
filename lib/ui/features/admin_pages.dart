import 'package:flutter/material.dart';

import '../../core/translations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/enums.dart';
import '../../core/permissions.dart';
import '../../core/theme.dart';
import '../../data/models.dart';
import '../../state/app_controller.dart';
import '../common/widgets.dart';

class PeoplePage extends ConsumerStatefulWidget {
  const PeoplePage({super.key});

  @override
  ConsumerState<PeoplePage> createState() => _PeoplePageState();
}

class _PeoplePageState extends ConsumerState<PeoplePage> {
  String _query = '';
  AppRole? _role;
  Branch? _branch;

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(appProvider);
    final me = s.currentUser!;
    final canManage = Permissions.can(me, Permission.manageUsers);
    final canChangeRole = Permissions.can(me, Permission.changeRoles);
    final users = s.users.where((u) {
      final q = u.name.toLowerCase().contains(_query.toLowerCase()) ||
          u.nameEn.toLowerCase().contains(_query.toLowerCase()) ||
          u.email.toLowerCase().contains(_query.toLowerCase()) ||
          (u.academicNumber ?? '').toLowerCase().contains(_query.toLowerCase());
      return q && (_role == null || u.role == _role) && (_branch == null || u.branch == _branch);
    }).toList();

    return ListView(
      padding: const EdgeInsets.only(bottom: 100),
      children: [
        PageHeader(
          title: 'إدارة المستخدمين',
          subtitle: 'الطلاب والدكاترة والإدارة والفرق في الفرعين',
          actions: [
            if (canManage)
              IconButton(tooltip: tx('إضافة مستخدم'), onPressed: () => _showAddUser(context, ref), icon: const Icon(Icons.person_add_alt)),
          ],
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
          child: TextField(
            onChanged: (v) => setState(() => _query = v),
            decoration: InputDecoration(hintText: tx('ابحث بالاسم أو البريد...'), prefixIcon: Icon(Icons.search)),
          ),
        ),
        SizedBox(
          height: 60,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
            scrollDirection: Axis.horizontal,
            children: [
              ChoiceChip(label: const AppText('الكل'), selected: _role == null, onSelected: (_) => setState(() => _role = null)),
              const SizedBox(width: 8),
              ...AppRole.values.map((r) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: AppText(r.label),
                      selected: _role == r,
                      selectedColor: AppColors.roleColor(r),
                      onSelected: (_) => setState(() => _role = r),
                    ),
                  )),
              const SizedBox(width: 8),
              ...Branch.values.map((b) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(label: AppText(b.label), selected: _branch == b, onSelected: (_) => setState(() => _branch = b)),
                  )),
            ],
          ),
        ),
        if (users.isEmpty)
          const EmptyView(title: 'لا يوجد مستخدمون مطابقون', icon: Icons.people_outline)
        else
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
            child: Column(
              children: users.map((u) {
                final color = AppColors.roleColor(u.role);
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    leading: CircleAvatar(backgroundColor: color.withValues(alpha: 0.13), child: AppText(u.initials, style: TextStyle(color: color, fontWeight: FontWeight.w800, fontSize: 12))),
                    title: AppText(userName(u), style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800)),
                    subtitle: AppText('${u.email} · ${u.branch.label} · ${u.academicNumber ?? u.jobTitle ?? u.role.label}'),
                    trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                      StatusChip(u.active ? 'نشط' : 'موقوف', u.active ? AppColors.success : AppColors.danger),
                      if (canChangeRole)
                        PopupMenuButton<AppRole>(
                          tooltip: tx('تحديد نوع الحساب'),
                          icon: const Icon(Icons.manage_accounts_outlined, size: 18),
                          onSelected: (role) {
                            ref.read(appProvider.notifier).updateUser(u.copyWith(role: role));
                            showMessage(context, 'تم تحديد الحساب كـ ${role.label}');
                            setState(() {});
                          },
                          itemBuilder: (context) => AppRole.values
                              .map((r) => PopupMenuItem(value: r, child: AppText(r.label)))
                              .toList(),
                        ),
                      if (canManage)
                        PopupMenuButton<String>(
                          onSelected: (v) {
                            if (v == 'toggle') {
                              ref.read(appProvider.notifier).updateUser(u.copyWith(active: !u.active));
                              showMessage(context, u.active ? 'تم إيقاف الحساب' : 'تم تفعيل الحساب');
                              setState(() {});
                            } else if (v == 'academic') {
                              _showEditAcademicNumber(context, ref, u);
                            }
                          },
                          itemBuilder: (context) => [
                            const PopupMenuItem(value: 'academic', child: AppText('تعديل الرقم الأكاديمي')),
                            PopupMenuItem(value: 'toggle', child: AppText(u.active ? 'إيقاف الحساب' : 'تفعيل الحساب')),
                          ],
                        ),
                    ]),
                  ),
                );
              }).toList(),
            ),
          ),
      ],
    );
  }

  void _showEditAcademicNumber(BuildContext context, WidgetRef ref, AppUser user) {
    final controller = TextEditingController(text: user.academicNumber ?? '');
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const AppText('تعديل الرقم الأكاديمي'),
        content: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            AppText('${userName(user)} · ${user.role.label}', style: const TextStyle(fontSize: 12, color: AppColors.muted)),
            const SizedBox(height: 12),
            AppTextField(label: 'الرقم الأكاديمي', controller: controller, hint: 'مثال: CI-2024-0142'),
          ]),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const AppText('إلغاء')),
          FilledButton(onPressed: () {
            final number = controller.text.trim();
            ref.read(appProvider.notifier).updateUser(user.copyWith(
                  academicNumber: number.isEmpty ? null : number,
                  studentCode: user.role == AppRole.student ? (number.isEmpty ? null : number) : user.studentCode,
                ));
            Navigator.pop(context);
            showMessage(context, 'تم حفظ الرقم الأكاديمي');
            setState(() {});
          }, child: const AppText('حفظ')),
        ],
      ),
    );
  }

  void _showAddUser(BuildContext context, WidgetRef ref) {
    final name = TextEditingController();
    final nameEn = TextEditingController();
    final email = TextEditingController();
    final phone = TextEditingController();
    final dept = TextEditingController();
    final academic = TextEditingController();
    AppRole role = AppRole.student;
    Branch branch = Branch.zayed;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(builder: (context, setState) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const AppText('إضافة مستخدم'),
          content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
            AppTextField(label: 'الاسم بالعربية', controller: name),
            AppTextField(label: 'الاسم بالإنجليزية', controller: nameEn),
            AppTextField(label: 'البريد الإلكتروني', controller: email, keyboard: TextInputType.emailAddress),
            AppTextField(label: 'الهاتف', controller: phone, keyboard: TextInputType.phone),
            AppTextField(label: 'الرقم الأكاديمي', controller: academic, hint: 'اختياري · يُولّد تلقائياً'),
            AppTextField(label: 'القسم', controller: dept),
            DropdownButtonFormField<AppRole>(
              initialValue: role,
              decoration: InputDecoration(labelText: tx('الدور')),
              items: AppRole.values.map((r) => DropdownMenuItem(value: r, child: AppText(r.label))).toList(),
              onChanged: (v) => setState(() => role = v!),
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
              if (name.text.trim().isEmpty || email.text.trim().isEmpty) return;
              final generated = role == AppRole.student
                  ? 'CI-${DateTime.now().year}-${DateTime.now().millisecond.toString().padLeft(4, '0')}'
                  : 'CI-EMP-${DateTime.now().millisecond.toString().padLeft(3, '0')}';
              final number = academic.text.trim().isEmpty ? generated : academic.text.trim();
              ref.read(appProvider.notifier).addUser(AppUser(
                    id: newId(),
                    name: name.text.trim(),
                    nameEn: nameEn.text.trim().isEmpty ? name.text.trim() : nameEn.text.trim(),
                    email: email.text.trim(),
                    phone: phone.text.trim(),
                    role: role,
                    branch: branch,
                    department: dept.text.trim(),
                    studentCode: role == AppRole.student ? number : null,
                    academicNumber: number,
                    joinedAt: DateTime.now(),
                  ));
              Navigator.pop(context);
              showMessage(context, 'تمت إضافة المستخدم');
            }, child: const AppText('إضافة')),
          ],
        );
      }),
    );
  }
}
