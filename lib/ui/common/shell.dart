import 'package:flutter/material.dart';

import '../../core/translations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/animations.dart';
import '../../core/config.dart';
import '../../core/enums.dart';
import '../../core/locale_controller.dart';
import '../../core/theme.dart';
import '../../state/app_controller.dart';
import 'widgets.dart';

class _NavItem {
  final String path;
  final String label;
  final IconData icon;
  final IconData selectedIcon;

  const _NavItem(this.path, this.label, this.icon, this.selectedIcon);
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

  List<_NavItem> _items(AppRole role) => switch (role) {
        AppRole.student => _student,
        AppRole.doctor => _doctor,
        AppRole.admin => _admin,
        AppRole.finance => _finance,
        AppRole.technical => _technical,
      };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(appProvider).currentUser;
    if (user == null) return const SizedBox.shrink();
    final items = _items(user.role);
    final location = GoRouterState.of(context).matchedLocation;
    final activeIndex = items.indexWhere((i) => location.startsWith(i.path));
    final matchingTitles = items.where((i) => location.startsWith(i.path)).map((i) => i.label).toList();
    final title = matchingTitles.isEmpty ? AppConfig.appName : matchingTitles.first;
    final color = AppColors.roleColor(user.role);
    final unread = ref.read(appProvider.notifier).unreadCount(user);
    final onAi = location.startsWith('/ai');

    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 900;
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
                    padding: const EdgeInsets.only(right: 12),
                    child: Hero(
                      tag: 'user-avatar',
                      child: CircleAvatar(
                        backgroundColor: color.withValues(alpha: 0.15),
                        child: AppText(user.initials, style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 12)),
                      ),
                    ),
                  ),
            actions: [
              Container(
                margin: const EdgeInsets.only(left: 6),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(20)),
                child: AppText(user.branch.label, style: TextStyle(fontSize: 10.5, color: color, fontWeight: FontWeight.w800)),
              ),
              IconButton(
                tooltip: 'قاعدة البيانات',
                icon: const Icon(Icons.storage_outlined),
                onPressed: () => context.go('/database'),
              ),
              IconButton(
                tooltip: 'مظهر التطبيق',
                icon: const Icon(Icons.palette_outlined),
                onPressed: () => context.go('/appearance'),
              ),
              IconButton(
                tooltip: tx('English / العربية'),
                icon: const Icon(Icons.language_outlined),
                onPressed: () => ref.read(localeProvider.notifier).toggle(),
              ),
              IconButton(
                tooltip: tx('الإشعارات'),
                icon: Badge(
                  isLabelVisible: unread > 0,
                  label: AppText('$unread'),
                  child: const Icon(Icons.notifications_none_outlined),
                ),
                onPressed: () => context.go('/notifications'),
              ),
              IconButton(
                tooltip: tx('الملف الشخصي'),
                icon: const Icon(Icons.person_outline),
                onPressed: () => context.go('/profile'),
              ),
              IconButton(
                tooltip: tx('تسجيل الخروج'),
                icon: const Icon(Icons.logout_outlined),
                onPressed: () async {
                  final ok = await confirmAction(context, title: 'تسجيل الخروج؟', message: 'هل تريد الخروج من الحساب الحالي؟');
                  if (ok && context.mounted) {
                    ref.read(appProvider.notifier).logout();
                  }
                },
              ),
            ],
          ),
          body: Row(
            children: [
              if (wide)
                LayoutBuilder(
                  builder: (context, constraints) {
                    final neededHeight = items.length * 76.0 + 120;
                    final railHeight = constraints.maxHeight > neededHeight ? constraints.maxHeight : neededHeight;
                    return SizedBox(
                      width: 80,
                      height: constraints.maxHeight,
                      child: SingleChildScrollView(
                        child: SizedBox(
                          height: railHeight,
                          child: NavigationRail(
                            selectedIndex: activeIndex < 0 ? 0 : activeIndex,
                            onDestinationSelected: (i) => context.go(items[i].path),
                            labelType: NavigationRailLabelType.all,
                            groupAlignment: -0.8,
                            indicatorColor: color.withValues(alpha: 0.12),
                            selectedIconTheme: IconThemeData(color: color),
                            selectedLabelTextStyle: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 11),
                            leading: Padding(
                              padding: const EdgeInsets.only(top: 14, bottom: 20),
                              child: CircleAvatar(
                                radius: 26,
                                backgroundColor: color,
                                child: Container(
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    gradient: LinearGradient(colors: [Colors.transparent, Colors.white.withValues(alpha: 0.18)]),
                                  ),
                                  child: Center(child: AppText(user.initials, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700))),
                                ),
                              ),
                            ),
                            destinations: items
                                .map((i) => NavigationRailDestination(icon: Icon(i.icon), selectedIcon: Icon(i.selectedIcon), label: AppText(i.label)))
                                .toList(),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              if (wide) const VerticalDivider(width: 1),
              Expanded(child: child),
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
          bottomNavigationBar: wide
              ? null
              : NavigationBar(
                  selectedIndex: activeIndex < 0 ? 0 : activeIndex,
                  animationDuration: AppMotion.normal,
                  onDestinationSelected: (i) => context.go(items[i].path),
                  destinations: items
                      .map((i) => NavigationDestination(
                            icon: Icon(i.icon),
                            selectedIcon: Icon(i.selectedIcon),
                            label: tx(i.label),
                          ))
                      .toList(),
                ),
        );
      },
    );
  }
}
