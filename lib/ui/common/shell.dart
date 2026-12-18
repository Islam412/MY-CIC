import 'package:flutter/material.dart';

import '../../core/translations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/animations.dart';
import '../../core/config.dart';
import '../../core/enums.dart';
import '../../core/locale_controller.dart';
import '../../core/permissions.dart';
import '../../core/system_tables.dart';
import '../../core/theme.dart';
import '../../data/models.dart';
import '../../state/app_controller.dart';
import 'widgets.dart';

class _NavItem {
  final String path;
  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final Permission? permission;

  const _NavItem(this.path, this.label, this.icon, this.selectedIcon, {this.permission});
}

class RoleShell extends ConsumerWidget {
  final Widget child;

  const RoleShell({super.key, required this.child});

  static const List<_NavItem> _student = [
    _NavItem('/dashboard', 'الرئيسية', Icons.dashboard_outlined, Icons.dashboard),
    _NavItem('/schedule', 'الجدول', Icons.calendar_month_outlined, Icons.calendar_month),
    _NavItem('/grades', 'الدرجات', Icons.grading_outlined, Icons.grading),
    _NavItem('/materials', 'الملازم', Icons.menu_book_outlined, Icons.menu_book),
    _NavItem('/lectures', 'المحاضرات', Icons.video_library_outlined, Icons.video_library),
    _NavItem('/meetings', 'الميتنجات', Icons.video_call_outlined, Icons.video_call),
    _NavItem('/groups', 'مشاريعي', Icons.groups_2_outlined, Icons.groups_2),
    _NavItem('/progress-analytics', 'تطوري', Icons.insights_outlined, Icons.insights),
    _NavItem('/ai', 'المساعد', Icons.auto_awesome_outlined, Icons.auto_awesome),
  ];

  static const List<_NavItem> _doctor = [
    _NavItem('/dashboard', 'الرئيسية', Icons.dashboard_outlined, Icons.dashboard),
    _NavItem('/doctor-students', 'طلابي', Icons.groups_2_outlined, Icons.groups_2, permission: Permission.viewStudentProgress),
    _NavItem('/exams', 'الامتحانات', Icons.assignment_outlined, Icons.assignment),
    _NavItem('/submissions', 'الحلول', Icons.rule_folder_outlined, Icons.rule_folder),
    _NavItem('/progress', 'تطور الطلاب', Icons.trending_up_outlined, Icons.trending_up),
    _NavItem('/progress-analytics', 'تحليلات الطلاب', Icons.insights_outlined, Icons.insights),
    _NavItem('/attendance', 'حضوري', Icons.access_time_outlined, Icons.access_time),
    _NavItem('/groups', 'مجموعات المشاريع', Icons.groups_2_outlined, Icons.groups_2),
    _NavItem('/generator', 'توليد تلقائي', Icons.auto_fix_high_outlined, Icons.auto_fix_high),
    _NavItem('/materials', 'الملازم', Icons.menu_book_outlined, Icons.menu_book),
    _NavItem('/lectures', 'المحاضرات', Icons.video_library_outlined, Icons.video_library),
    _NavItem('/meetings', 'الميتنجات', Icons.video_call_outlined, Icons.video_call),
    _NavItem('/ai', 'المساعد', Icons.auto_awesome_outlined, Icons.auto_awesome),
  ];

  static const List<_NavItem> _admin = [
    _NavItem('/dashboard', 'الرئيسية', Icons.dashboard_outlined, Icons.dashboard),
    _NavItem('/people', 'الأشخاص', Icons.groups_outlined, Icons.groups),
    _NavItem('/permissions', 'الصلاحيات', Icons.admin_panel_settings_outlined, Icons.admin_panel_settings, permission: Permission.managePermissions),
    _NavItem('/doctor-students', 'متابعة الطلاب', Icons.groups_2_outlined, Icons.groups_2, permission: Permission.viewStudentProgress),
    _NavItem('/import', 'استيراد', Icons.file_upload_outlined, Icons.file_upload),
    _NavItem('/operations', 'إدارة المعهد', Icons.account_balance_wallet_outlined, Icons.account_balance_wallet),
    _NavItem('/progress-analytics', 'تحليلات الطلاب', Icons.insights_outlined, Icons.insights),
    _NavItem('/attendance', 'حضور الدكاترة', Icons.access_time_outlined, Icons.access_time),
    _NavItem('/generator', 'توليد تلقائي', Icons.auto_fix_high_outlined, Icons.auto_fix_high),
    _NavItem('/news', 'الأخبار', Icons.campaign_outlined, Icons.campaign),
    _NavItem('/meetings', 'الميتنجات', Icons.video_call_outlined, Icons.video_call),
    _NavItem('/tickets', 'الدعم', Icons.support_agent_outlined, Icons.support_agent),
    _NavItem('/ai', 'المساعد', Icons.auto_awesome_outlined, Icons.auto_awesome),
  ];

  static const List<_NavItem> _finance = [
    _NavItem('/dashboard', 'الرئيسية', Icons.dashboard_outlined, Icons.dashboard),
    _NavItem('/payments', 'المدفوعات', Icons.payments_outlined, Icons.payments),
    _NavItem('/import', 'استيراد طلاب', Icons.file_upload_outlined, Icons.file_upload),
    _NavItem('/operations', 'الربح والخسارة', Icons.account_balance_wallet_outlined, Icons.account_balance_wallet),
    _NavItem('/attendance', 'حضور الدكاترة', Icons.access_time_outlined, Icons.access_time),
    _NavItem('/emails', 'الإيمالات', Icons.mail_outline, Icons.mail),
    _NavItem('/news', 'الأخبار', Icons.campaign_outlined, Icons.campaign),
    _NavItem('/meetings', 'الميتنجات', Icons.video_call_outlined, Icons.video_call),
    _NavItem('/ai', 'المساعد', Icons.auto_awesome_outlined, Icons.auto_awesome),
  ];

  static const List<_NavItem> _technical = [
    _NavItem('/dashboard', 'الرئيسية', Icons.dashboard_outlined, Icons.dashboard),
    _NavItem('/tickets', 'التذاكر', Icons.confirmation_number_outlined, Icons.confirmation_number),
    _NavItem('/emails', 'الإيمالات', Icons.mail_outline, Icons.mail),
    _NavItem('/people', 'المستخدمون', Icons.groups_outlined, Icons.groups),
    _NavItem('/import', 'استيراد', Icons.file_upload_outlined, Icons.file_upload),
    _NavItem('/meetings', 'الميتنجات', Icons.video_call_outlined, Icons.video_call),
    _NavItem('/lectures', 'المحاضرات', Icons.video_library_outlined, Icons.video_library),
    _NavItem('/ai', 'المساعد', Icons.auto_awesome_outlined, Icons.auto_awesome),
  ];

  List<_NavItem> _items(AppUser user) {
    final base = switch (user.role) {
      AppRole.student => _student,
      AppRole.doctor => _doctor,
      AppRole.admin => _admin,
      AppRole.finance => _finance,
      AppRole.technical => _technical,
    };
    final result = base
        .where((i) => (i.permission == null || Permissions.can(user, i.permission!)) && Tables.canOpen(user, i.path))
        .toList();
    if (Permissions.can(user, Permission.managePermissions) && !result.any((i) => i.path == '/permissions')) {
      result.add(const _NavItem('/permissions', 'الصلاحيات', Icons.admin_panel_settings_outlined, Icons.admin_panel_settings, permission: Permission.managePermissions));
    }
    if (Permissions.can(user, Permission.viewStudentProgress) && !result.any((i) => i.path == '/doctor-students')) {
      result.add(const _NavItem('/doctor-students', 'متابعة الطلاب', Icons.groups_2_outlined, Icons.groups_2, permission: Permission.viewStudentProgress));
    }
    // Any extra module granted directly or through a permission group becomes
    // reachable from the "More" sheet too.
    for (final table in SystemTable.values) {
      if (table.section == SystemTableSection.system) continue;
      if (table == SystemTable.notifications) continue;
      if (result.any((i) => i.path == table.route)) continue;
      if (!Tables.canOpen(user, table.route)) continue;
      result.add(_NavItem(table.route, table.label, table.icon, table.icon));
    }
    if (!result.any((i) => i.path == '/developer')) {
      result.add(const _NavItem('/developer', 'عن المطور', Icons.code_rounded, Icons.code_rounded));
    }
    return result;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(appProvider).currentUser;
    if (user == null) return const SizedBox.shrink();
    final items = _items(user);
    final location = GoRouterState.of(context).matchedLocation;
    final activeIndex = items.indexWhere((i) => location.startsWith(i.path));
    final matchingTitles = items.where((i) => location.startsWith(i.path)).map((i) => i.label).toList();
    final title = matchingTitles.isEmpty ? AppConfig.appName : matchingTitles.first;
    final color = AppColors.roleColor(user.role);
    final unread = ref.read(appProvider.notifier).unreadCount(user);
    final onAi = location.startsWith('/ai');

    void logout() async {
      final ok = await confirmAction(context, title: 'تسجيل الخروج؟', message: 'هل تريد الخروج من الحساب الحالي؟', danger: true);
      if (ok && context.mounted) ref.read(appProvider.notifier).logout();
    }

    void openMore() {
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (sheetContext) => _MoreSheet(
          items: items,
          activeIndex: activeIndex,
          color: color,
          onSelected: (item) {
            Navigator.pop(sheetContext);
            context.go(item.path);
          },
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 900;
        final compact = constraints.maxWidth < 640;
        return Scaffold(
          appBar: AppBar(
            title: AnimatedSwitcher(
              duration: AppMotion.fast,
              switchInCurve: AppMotion.curve,
              child: AppText(title, key: ValueKey(title)),
            ),
            leading: wide
                ? null
                : Padding(
                    padding: const EdgeInsetsDirectional.only(start: 12),
                    child: Hero(
                      tag: 'user-avatar',
                      child: GestureDetector(
                        onTap: () => context.go('/profile'),
                        child: CircleAvatar(
                          backgroundColor: color.withValues(alpha: 0.15),
                          child: AppText(user.initials, style: TextStyle(color: color, fontWeight: FontWeight.w800, fontSize: 12)),
                        ),
                      ),
                    ),
                  ),
            actions: [
              if (!compact) ...[
                Container(
                  margin: const EdgeInsetsDirectional.only(end: 4),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: color.withValues(alpha: 0.16)),
                  ),
                  child: AppText(user.branch.label, style: TextStyle(fontSize: 10.5, color: color, fontWeight: FontWeight.w800)),
                ),
                IconButton(
                  tooltip: tx('قاعدة البيانات'),
                  icon: const Icon(Icons.storage_outlined),
                  onPressed: () => context.go('/database'),
                ),
                IconButton(
                  tooltip: tx('مظهر التطبيق'),
                  icon: const Icon(Icons.palette_outlined),
                  onPressed: () => context.go('/appearance'),
                ),
                IconButton(
                  tooltip: tx('English / العربية'),
                  icon: const Icon(Icons.language_outlined),
                  onPressed: () => ref.read(localeProvider.notifier).toggle(),
                ),
                IconButton(
                  tooltip: tx('الملف الشخصي'),
                  icon: const Icon(Icons.person_outline),
                  onPressed: () => context.go('/profile'),
                ),
              ],
              IconButton(
                tooltip: tx('الإشعارات'),
                icon: Badge(
                  isLabelVisible: unread > 0,
                  backgroundColor: AppColors.danger,
                  label: AppText('$unread', style: const TextStyle(fontSize: 9, color: Colors.white, fontWeight: FontWeight.w800)),
                  child: const Icon(Icons.notifications_none_outlined),
                ),
                onPressed: () => context.go('/notifications'),
              ),
              if (compact)
                PopupMenuButton<String>(
                  tooltip: tx('المزيد'),
                  icon: const Icon(Icons.more_vert_rounded),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                  onSelected: (value) {
                    switch (value) {
                      case 'profile':
                        context.go('/profile');
                      case 'database':
                        context.go('/database');
                      case 'appearance':
                        context.go('/appearance');
                      case 'developer':
                        context.go('/developer');
                      case 'language':
                        ref.read(localeProvider.notifier).toggle();
                      case 'logout':
                        logout();
                    }
                  },
                  itemBuilder: (menuContext) => [
                    _menuItem(menuContext, 'profile', Icons.person_outline, tx('الملف الشخصي')),
                    _menuItem(menuContext, 'database', Icons.storage_outlined, tx('قاعدة البيانات')),
                    _menuItem(menuContext, 'appearance', Icons.palette_outlined, tx('مظهر التطبيق')),
                    _menuItem(menuContext, 'language', Icons.language_outlined, tx('English / العربية')),
                    _menuItem(menuContext, 'developer', Icons.code_rounded, tx('عن المطور')),
                    const PopupMenuDivider(height: 8),
                    _menuItem(menuContext, 'logout', Icons.logout_outlined, tx('تسجيل الخروج'), color: AppColors.danger),
                  ],
                )
              else
                IconButton(
                  tooltip: tx('تسجيل الخروج'),
                  icon: const Icon(Icons.logout_outlined),
                  onPressed: logout,
                ),
            ],
          ),
          body: Row(
            children: [
              if (wide)
                Padding(
                  padding: const EdgeInsets.fromLTRB(10, 12, 4, 16),
                  child: Container(
                    width: 82,
                    decoration: BoxDecoration(
                      color: context.surfaceColor.withValues(alpha: 0.78),
                      borderRadius: BorderRadius.circular(28),
                      border: Border.all(color: context.borderColor),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final neededHeight = items.length * 74.0 + 150;
                        final railHeight = constraints.maxHeight > neededHeight ? constraints.maxHeight : neededHeight;
                        return SingleChildScrollView(
                          child: SizedBox(
                            height: railHeight,
                            child: NavigationRail(
                              selectedIndex: activeIndex < 0 ? 0 : activeIndex,
                              onDestinationSelected: (i) => context.go(items[i].path),
                              labelType: NavigationRailLabelType.all,
                              groupAlignment: -0.75,
                              minWidth: 82,
                              minExtendedWidth: 82,
                              selectedIconTheme: IconThemeData(color: color),
                              unselectedIconTheme: IconThemeData(color: context.mutedColor),
                              selectedLabelTextStyle: TextStyle(color: color, fontWeight: FontWeight.w800, fontSize: 10.5),
                              unselectedLabelTextStyle: TextStyle(color: context.mutedColor, fontWeight: FontWeight.w600, fontSize: 10.5),
                              leading: Padding(
                                padding: const EdgeInsets.only(top: 14, bottom: 16),
                                child: CircleAvatar(
                                  radius: 24,
                                  backgroundColor: color,
                                  child: Center(child: AppText(user.initials, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 13))),
                                ),
                              ),
                              destinations: items
                                  .map((i) => NavigationRailDestination(
                                        icon: Icon(i.icon, size: 22),
                                        selectedIcon: Icon(i.selectedIcon, size: 23),
                                        label: AppText(tx(i.label), style: const TextStyle(fontSize: 10.5)),
                                      ))
                                  .toList(),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              if (wide) const VerticalDivider(width: 1),
              Expanded(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1240),
                    child: SizedBox.expand(child: child),
                  ),
                ),
              ),
            ],
          ),
          floatingActionButton: onAi
              ? null
              : FloatingActionButton(
                  tooltip: tx('كي · المساعد الذكي'),
                  backgroundColor: color,
                  foregroundColor: Colors.white,
                  onPressed: () => context.go('/ai'),
                  child: const Icon(Icons.auto_awesome_rounded),
                ),
          bottomNavigationBar: wide ? null : _buildBottomBar(context, items, activeIndex, color, openMore),
        );
      },
    );
  }

  Widget _buildBottomBar(BuildContext context, List<_NavItem> items, int activeIndex, Color color, VoidCallback openMore) {
    final hasMore = items.length > 5;
    final primary = hasMore ? items.take(4).toList() : items;
    final moreActive = hasMore && (activeIndex < 0 || activeIndex >= 4);
    final selected = hasMore
        ? (moreActive ? 4 : (activeIndex < 0 ? 0 : activeIndex))
        : (activeIndex < 0 ? 0 : activeIndex);
    return Container(
      decoration: BoxDecoration(
        color: context.surfaceColor.withValues(alpha: 0.97),
        border: Border(top: BorderSide(color: context.borderColor)),
      ),
      child: NavigationBar(
        selectedIndex: selected,
        animationDuration: AppMotion.normal,
        onDestinationSelected: (i) {
          if (hasMore && i == 4) {
            openMore();
          } else {
            context.go(primary[i].path);
          }
        },
        destinations: [
          ...primary.map((i) => NavigationDestination(icon: Icon(i.icon), selectedIcon: Icon(i.selectedIcon), label: tx(i.label))),
          if (hasMore)
            NavigationDestination(
              icon: Icon(Icons.grid_view_outlined, color: context.mutedColor),
              selectedIcon: Icon(Icons.grid_view_rounded, color: color),
              label: tx('المزيد'),
            ),
        ],
      ),
    );
  }

  PopupMenuItem<String> _menuItem(BuildContext context, String value, IconData icon, String label, {Color? color}) => PopupMenuItem<String>(
        value: value,
        child: Row(children: [
          Icon(icon, size: 19, color: color ?? context.mutedColor),
          const SizedBox(width: 10),
          Expanded(child: AppText(label, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: color))),
        ]),
      );
}

class _MoreSheet extends StatelessWidget {
  final List<_NavItem> items;
  final int activeIndex;
  final Color color;
  final ValueChanged<_NavItem> onSelected;

  const _MoreSheet({required this.items, required this.activeIndex, required this.color, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    final maxHeight = MediaQuery.sizeOf(context).height * 0.78;
    return Container(
      constraints: BoxConstraints(maxHeight: maxHeight),
      decoration: BoxDecoration(
        color: context.surfaceColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.18), blurRadius: 28, offset: const Offset(0, -8))],
      ),
      clipBehavior: Clip.antiAlias,
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Container(
                width: 44,
                height: 5,
                decoration: BoxDecoration(color: context.borderColor, borderRadius: BorderRadius.circular(6)),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
              child: Row(children: [
                Container(
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(12)),
                  child: Icon(Icons.apps_rounded, color: color, size: 20),
                ),
                const SizedBox(width: 11),
                Expanded(child: AppText('جميع الأقسام', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: context.onSurfaceColor))),
                IconButton(
                  tooltip: tx('إغلاق'),
                  icon: const Icon(Icons.close_rounded, size: 20),
                  onPressed: () => Navigator.pop(context),
                ),
              ]),
            ),
            const Divider(height: 1),
            Flexible(
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 14),
                shrinkWrap: true,
                itemCount: items.length,
                itemBuilder: (context, index) {
                  final item = items[index];
                  final selected = index == activeIndex;
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 3),
                    child: Material(
                      color: selected ? color.withValues(alpha: 0.11) : Colors.transparent,
                      borderRadius: BorderRadius.circular(16),
                      child: ListTile(
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        leading: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: selected ? color.withValues(alpha: 0.16) : context.primary.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(selected ? item.selectedIcon : item.icon, color: selected ? color : context.primary, size: 20),
                        ),
                        title: AppText(
                          tx(item.label),
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                            color: selected ? color : context.onSurfaceColor,
                          ),
                        ),
                        trailing: selected ? Icon(Icons.check_circle_rounded, color: color, size: 19) : null,
                        onTap: () => onSelected(item),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

