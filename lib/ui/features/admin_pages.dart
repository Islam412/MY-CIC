import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../core/translations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/enums.dart';
import '../../core/permissions.dart';
import '../../core/system_tables.dart';
import '../../core/theme.dart';
import '../../data/models.dart';
import '../../services/auth_service.dart';
import '../../state/app_controller.dart';
import '../common/table_selector.dart';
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
            if (Permissions.can(me, Permission.managePermissions))
              IconButton(
                tooltip: tx('الأدوار والصلاحيات'),
                onPressed: () => context.go('/permissions'),
                icon: const Icon(Icons.admin_panel_settings_outlined),
              ),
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
                final detail = (u.academicNumber ?? u.jobTitle ?? '').trim();
                final avatar = CircleAvatar(
                  radius: 22,
                  backgroundColor: color.withValues(alpha: 0.13),
                  child: AppText(u.initials, style: TextStyle(color: color, fontWeight: FontWeight.w800, fontSize: 13)),
                );
                final info = Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Expanded(
                        child: AppText(
                          userName(u),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800),
                        ),
                      ),
                      const SizedBox(width: 6),
                      StatusChip(u.active ? 'نشط' : 'موقوف', u.active ? AppColors.success : AppColors.danger),
                    ]),
                    const SizedBox(height: 3),
                    AppText(
                      u.email,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 11, color: AppColors.muted),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 5,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        StatusChip(u.role.label, color),
                        StatusChip(u.branch.label, AppColors.teal),
                        if (u.department.trim().isNotEmpty)
                          AppText(u.department.trim(), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.muted)),
                        if (detail.isNotEmpty)
                          AppText(detail, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.muted)),
                      ],
                    ),
                  ],
                );
                final actions = Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      tooltip: tx('نسخ الحساب الجامعي'),
                      visualDensity: VisualDensity.compact,
                      constraints: const BoxConstraints.tightFor(width: 38, height: 38),
                      padding: EdgeInsets.zero,
                      onPressed: () async {
                        await Clipboard.setData(ClipboardData(text: u.email));
                        if (context.mounted) showMessage(context, 'تم نسخ الحساب الجامعي');
                      },
                      icon: const Icon(Icons.alternate_email, size: 18, color: AppColors.muted),
                    ),
                    IconButton(
                      tooltip: tx('نسخ الرقم الأكاديمي'),
                      visualDensity: VisualDensity.compact,
                      constraints: const BoxConstraints.tightFor(width: 38, height: 38),
                      padding: EdgeInsets.zero,
                      onPressed: u.academicNumber == null
                          ? null
                          : () async {
                              await Clipboard.setData(ClipboardData(text: u.academicNumber!));
                              if (context.mounted) showMessage(context, 'تم نسخ الرقم الأكاديمي');
                            },
                      icon: const Icon(Icons.copy_outlined, size: 18, color: AppColors.muted),
                    ),
                    if (canChangeRole)
                      PopupMenuButton<AppRole>(
                        tooltip: tx('تحديد نوع الحساب'),
                        padding: EdgeInsets.zero,
                        icon: const Icon(Icons.manage_accounts_outlined, size: 19),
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
                        tooltip: tx('المزيد'),
                        padding: EdgeInsets.zero,
                        icon: const Icon(Icons.more_vert_rounded, size: 19),
                        onSelected: (v) {
                          if (v == 'toggle') {
                            ref.read(appProvider.notifier).updateUser(u.copyWith(active: !u.active));
                            showMessage(context, u.active ? 'تم إيقاف الحساب' : 'تم تفعيل الحساب');
                            setState(() {});
                          } else if (v == 'permissions') {
                            context.go('/permissions');
                          }
                        },
                        itemBuilder: (context) => [
                          PopupMenuItem(value: 'toggle', child: AppText(u.active ? 'إيقاف الحساب' : 'تفعيل الحساب')),
                          const PopupMenuItem(value: 'permissions', child: AppText('الصلاحيات وكلمة المرور')),
                        ],
                      ),
                  ],
                );
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  clipBehavior: Clip.antiAlias,
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final compact = constraints.maxWidth < 520;
                      if (compact) {
                        return Padding(
                          padding: const EdgeInsets.fromLTRB(12, 12, 8, 6),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                avatar,
                                const SizedBox(width: 11),
                                Expanded(child: info),
                              ]),
                              const SizedBox(height: 2),
                              Align(alignment: AlignmentDirectional.centerEnd, child: actions),
                            ],
                          ),
                        );
                      }
                      return Padding(
                        padding: const EdgeInsets.fromLTRB(14, 10, 8, 10),
                        child: Row(children: [
                          avatar,
                          const SizedBox(width: 12),
                          Expanded(child: info),
                          const SizedBox(width: 6),
                          actions,
                        ]),
                      );
                    },
                  ),
                );
              }).toList(),
            ),
          ),
      ],
    );
  }

  Future<void> _showAddUser(BuildContext context, WidgetRef ref) async {
    final message = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const _AddUserDialog(),
    );
    if (message != null && context.mounted) showMessage(context, message);
  }
}

class _AddUserDialog extends ConsumerStatefulWidget {
  const _AddUserDialog();

  @override
  ConsumerState<_AddUserDialog> createState() => _AddUserDialogState();
}

class _AddUserDialogState extends ConsumerState<_AddUserDialog> {
  final _name = TextEditingController();
  final _nameEn = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _department = TextEditingController();
  final _password = TextEditingController();
  AppRole _role = AppRole.student;
  Branch _branch = Branch.zayed;
  bool _showPassword = false;
  final Set<String> _groupIds = {};
  final Set<String> _tableIds = {};
  final Set<String> _permissionIds = {};

  @override
  void dispose() {
    for (final controller in [_name, _nameEn, _email, _phone, _department, _password]) {
      controller.dispose();
    }
    super.dispose();
  }

  String _generatePassword() {
    const letters = 'ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnopqrstuvwxyz';
    const digits = '23456789';
    final random = Random.secure();
    final chars = <String>[
      for (final source in [letters, letters, digits, '@#%'])
        source[random.nextInt(source.length)],
      for (var i = 0; i < 8; i++) '$letters$digits'[random.nextInt(letters.length + digits.length)],
    ]..shuffle(random);
    return chars.join();
  }

  void _submit() {
    final name = _name.text.trim();
    final email = _email.text.trim().toLowerCase();
    if (name.isEmpty) {
      showMessage(context, 'أدخل اسم المستخدم', error: true);
      return;
    }
    if (email.isEmpty || !email.contains('@') || !email.contains('.')) {
      showMessage(context, 'أدخل بريداً إلكترونياً صحيحاً', error: true);
      return;
    }
    final state = ref.read(appProvider);
    if (state.users.any((u) => u.email.toLowerCase() == email)) {
      showMessage(context, 'هذا البريد الإلكتروني مسجل بالفعل', error: true);
      return;
    }
    final password = _password.text;
    if (password.isNotEmpty) {
      final validation = AuthService.validatePassword(password);
      if (validation != null) {
        showMessage(context, validation, error: true);
        return;
      }
    }
    final tempPassword = password.isEmpty ? AuthService.defaultPasswordFor(_role) : password;
    var user = AppUser(
      id: newId(),
      name: name,
      nameEn: _nameEn.text.trim().isEmpty ? name : _nameEn.text.trim(),
      email: email,
      phone: _phone.text.trim(),
      role: _role,
      branch: _branch,
      department: _department.text.trim(),
      joinedAt: DateTime.now(),
      permissionGroupIds: _groupIds.toList(),
      directPermissions: _permissionIds.toList(),
      tableIds: _tableIds.toList(),
    );
    if (password.isNotEmpty) {
      user = AuthService.withPassword(user, password, mustChangePassword: false);
    }
    ref.read(appProvider.notifier).addUser(user);
    Navigator.pop(
      context,
      'تم إنشاء حساب ${user.name} · البريد: $email · كلمة المرور: $tempPassword',
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(appProvider);
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 20),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 660,
          maxHeight: MediaQuery.sizeOf(context).height * 0.92,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 10, 12),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(9),
                    decoration: BoxDecoration(
                      color: context.primary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: Icon(Icons.person_add_alt_1_rounded, color: context.primary, size: 20),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppText('إضافة مستخدم جديد', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
                        AppText('أنشئ الحساب وحدد كلمة المرور والمجموعات والصلاحيات والجداول', style: TextStyle(fontSize: 10.5, color: AppColors.muted)),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: tx('إغلاق'),
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded, size: 20),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppTextField(label: 'الاسم بالعربية', controller: _name, prefixIcon: const Icon(Icons.badge_outlined, size: 18)),
                    AppTextField(label: 'الاسم بالإنجليزية', controller: _nameEn, prefixIcon: const Icon(Icons.badge_outlined, size: 18)),
                    AppTextField(
                      label: 'البريد الإلكتروني',
                      controller: _email,
                      keyboard: TextInputType.emailAddress,
                      prefixIcon: const Icon(Icons.alternate_email, size: 18),
                    ),
                    AppTextField(
                      label: 'الهاتف',
                      controller: _phone,
                      keyboard: TextInputType.phone,
                      prefixIcon: const Icon(Icons.phone_outlined, size: 18),
                    ),
                    AppTextField(label: 'القسم', controller: _department, prefixIcon: const Icon(Icons.apartment_outlined, size: 18)),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final roleField = DropdownButtonFormField<AppRole>(
                          initialValue: _role,
                          decoration: InputDecoration(labelText: tx('الدور')),
                          items: AppRole.values.map((r) => DropdownMenuItem(value: r, child: AppText(r.label))).toList(),
                          onChanged: (v) {
                            if (v == null) return;
                            setState(() => _role = v);
                          },
                        );
                        final branchField = DropdownButtonFormField<Branch>(
                          initialValue: _branch,
                          decoration: InputDecoration(labelText: tx('الفرع')),
                          items: Branch.values.map((b) => DropdownMenuItem(value: b, child: AppText(b.label))).toList(),
                          onChanged: (v) {
                            if (v == null) return;
                            setState(() => _branch = v);
                          },
                        );
                        if (constraints.maxWidth < 420) {
                          return Column(children: [roleField, const SizedBox(height: 10), branchField]);
                        }
                        return Row(
                          children: [
                            Expanded(child: roleField),
                            const SizedBox(width: 10),
                            Expanded(child: branchField),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 4),
                    const AppText(
                      'الرقم الأكاديمي سيولّد تلقائياً ولا يمكن تعديله لاحقاً من الطالب.',
                      style: TextStyle(fontSize: 10.5, color: AppColors.muted),
                    ),
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: context.primary.withValues(alpha: 0.05),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: context.borderColor),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const AppText('كلمة المرور', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
                          const SizedBox(height: 8),
                          TextFormField(
                            controller: _password,
                            obscureText: !_showPassword,
                            decoration: InputDecoration(
                              hintText: tx('اتركها فارغة لتوليد كلمة مرور مؤقتة'),
                              prefixIcon: const Icon(Icons.lock_outline, size: 18),
                              suffixIcon: IconButton(
                                tooltip: _showPassword ? 'إخفاء كلمة المرور' : 'إظهار كلمة المرور',
                                icon: Icon(_showPassword ? Icons.visibility_off_outlined : Icons.visibility_outlined, size: 18),
                                onPressed: () => setState(() => _showPassword = !_showPassword),
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Expanded(
                                child: AppText(
                                  _role == AppRole.admin
                                      ? 'لحساب الإدارة تُمنح كل الصلاحيات والجداول تلقائياً.'
                                      : 'إن تركتها فارغة سيُنشأ الحساب بكلمة مرور مؤقتة (${AuthService.defaultPasswordFor(_role)}) ويُطلب تغييرها لاحقاً.',
                                  style: const TextStyle(fontSize: 10, color: AppColors.muted, height: 1.4),
                                ),
                              ),
                              TextButton.icon(
                                style: TextButton.styleFrom(visualDensity: VisualDensity.compact),
                                onPressed: () {
                                  final generated = _generatePassword();
                                  setState(() {
                                    _password.text = generated;
                                    _showPassword = true;
                                  });
                                },
                                icon: const Icon(Icons.auto_awesome_outlined, size: 15),
                                label: const AppText('توليد', style: TextStyle(fontSize: 11)),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 30),
                    AppText('مجموعات الصلاحيات (${_groupIds.length})', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: context.primary)),
                    const SizedBox(height: 8),
                    if (state.permissionGroups.isEmpty)
                      const AppText('لا توجد مجموعات صلاحيات بعد — يمكنك إنشاؤها من صفحة الأدوار والصلاحيات.', style: TextStyle(fontSize: 11, color: AppColors.muted))
                    else
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: state.permissionGroups.map((group) {
                          final selected = _groupIds.contains(group.id);
                          return Tooltip(
                            message: group.description.isEmpty ? group.name : group.description,
                            child: FilterChip(
                              selected: selected,
                              showCheckmark: true,
                              checkmarkColor: AppColors.doctor,
                              selectedColor: AppColors.doctor.withValues(alpha: 0.14),
                              visualDensity: VisualDensity.compact,
                              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              side: BorderSide(color: selected ? AppColors.doctor.withValues(alpha: 0.4) : context.borderColor),
                              avatar: const Icon(Icons.folder_shared_outlined, size: 15, color: AppColors.doctor),
                              label: AppText('${group.name} · ${group.permissions.length}', style: const TextStyle(fontSize: 11)),
                              onSelected: (value) => setState(() {
                                if (value) {
                                  _groupIds.add(group.id);
                                } else {
                                  _groupIds.remove(group.id);
                                }
                              }),
                            ),
                          );
                        }).toList(),
                      ),
                    const Divider(height: 30),
                    Row(
                      children: [
                        Expanded(
                          child: AppText('الجداول والوحدات المسموحة (${_tableIds.length})', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: context.primary)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    if (_role == AppRole.admin)
                      const AppText('حساب الإدارة يفتح كل الجداول والوحدات تلقائياً.', style: TextStyle(fontSize: 10.5, color: AppColors.muted))
                    else
                      SystemTableSelector(
                        selected: _tableIds,
                        onChanged: (next) => setState(() {
                          _tableIds
                            ..clear()
                            ..addAll(next);
                        }),
                        emptyHint: 'اترك التحديد فارغاً ليحصل الحساب على جداول دوره الافتراضية (${Tables.defaultIdsForRole(_role).length} وحدة)، أو اختر يدوياً أي جداول/وحدات تريد فتحها لهذا الحساب.',
                      ),
                    const Divider(height: 30),
                    Theme(
                      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                      child: ExpansionTile(
                        tilePadding: EdgeInsets.zero,
                        childrenPadding: const EdgeInsets.only(bottom: 8),
                        shape: const Border(),
                        collapsedShape: const Border(),
                        title: Row(
                          children: [
                            Expanded(
                              child: AppText('صلاحيات مباشرة إضافية (${_permissionIds.length})', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: context.primary)),
                            ),
                            const StatusChip('اختياري', AppColors.muted),
                          ],
                        ),
                        subtitle: const AppText('تمنح الحساب صلاحيات محددة دون إنشاء مجموعة.', style: TextStyle(fontSize: 10.5, color: AppColors.muted)),
                        children: [
                          for (final category in PermissionCategory.values) ...[
                            Padding(
                              padding: const EdgeInsets.only(top: 8, bottom: 4),
                              child: Row(
                                children: [
                                  Icon(category.icon, size: 14, color: _permissionColor(category)),
                                  const SizedBox(width: 6),
                                  AppText(category.label, style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: _permissionColor(category))),
                                ],
                              ),
                            ),
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: Permissions.grouped(category).map((permission) {
                                final selected = _permissionIds.contains(permission.name);
                                return FilterChip(
                                  selected: selected,
                                  showCheckmark: true,
                                  checkmarkColor: _permissionColor(category),
                                  selectedColor: _permissionColor(category).withValues(alpha: 0.14),
                                  visualDensity: VisualDensity.compact,
                                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                  side: BorderSide(
                                    color: selected ? _permissionColor(category).withValues(alpha: 0.35) : context.borderColor,
                                  ),
                                  label: AppText(permission.label, style: const TextStyle(fontSize: 10.5)),
                                  onSelected: (value) => setState(() {
                                    if (value) {
                                      _permissionIds.add(permission.name);
                                    } else {
                                      _permissionIds.remove(permission.name);
                                    }
                                  }),
                                );
                              }).toList(),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const Divider(height: 1),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
                child: Row(
                  children: [
                    Expanded(child: OutlinedButton(onPressed: () => Navigator.pop(context), child: const AppText('إلغاء'))),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 2,
                      child: FilledButton.icon(
                        onPressed: _submit,
                        icon: const Icon(Icons.person_add_alt_1_rounded, size: 18),
                        label: const AppText('إنشاء الحساب'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _permissionColor(PermissionCategory category) => switch (category) {
        PermissionCategory.administration => AppColors.admin,
        PermissionCategory.academic => AppColors.blue,
        PermissionCategory.analytics => AppColors.doctor,
        PermissionCategory.finance => AppColors.finance,
        PermissionCategory.support => AppColors.technical,
        PermissionCategory.content => AppColors.gold,
      };
}
