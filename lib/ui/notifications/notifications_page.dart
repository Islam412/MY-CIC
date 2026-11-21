import 'package:flutter/material.dart';

import '../../core/translations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config.dart';
import '../../core/theme.dart';
import '../../data/models.dart';
import '../../state/app_controller.dart';
import '../common/widgets.dart';

class NotificationsPage extends ConsumerStatefulWidget {
  const NotificationsPage({super.key});

  @override
  ConsumerState<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends ConsumerState<NotificationsPage> {
  AppNotificationType? _filter;

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(appProvider);
    final user = s.currentUser!;
    final all = ref.read(appProvider.notifier).notificationsFor(user);
    final items = all.where((n) => _filter == null || n.type == _filter).toList();
    final unread = all.where((n) => !n.isRead).length;

    return ListView(
      padding: const EdgeInsets.only(bottom: 100),
      children: [
        PageHeader(
          title: 'الإشعارات',
          subtitle: '$unread غير مقروء من ${all.length} إشعار',
          actions: [
            if (unread > 0)
              IconButton(
                tooltip: tx('تعليم الكل كمقروء'),
                icon: const Icon(Icons.done_all),
                onPressed: () => ref.read(appProvider.notifier).markAllNotificationsRead(),
              ),
            IconButton(
              tooltip: tx('مسح الإشعارات'),
              icon: const Icon(Icons.delete_sweep_outlined),
              onPressed: () async {
                final ok = await confirmAction(context, title: 'مسح الإشعارات؟', message: 'سيتم حذف كل الإشعارات.');
                if (ok) ref.read(appProvider.notifier).clearNotifications();
              },
            ),
          ],
        ),
        SizedBox(
          height: 54,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
            scrollDirection: Axis.horizontal,
            children: [
              ChoiceChip(label: const AppText('الكل'), selected: _filter == null, onSelected: (_) => setState(() => _filter = null)),
              const SizedBox(width: 8),
              ...AppNotificationType.values.map((t) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(label: AppText(t.label), selected: _filter == t, onSelected: (_) => setState(() => _filter = t)),
                  )),
            ],
          ),
        ),
        if (items.isEmpty)
          const EmptyView(title: 'لا توجد إشعارات', message: 'ستظهر هنا كل التحديثات الخاصة بك', icon: Icons.notifications_none_outlined)
        else
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
            child: Column(
              children: items.map((n) {
                final color = _color(n.type);
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  color: n.isRead ? AppColors.surface : color.withValues(alpha: 0.05),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    leading: CircleAvatar(backgroundColor: color.withValues(alpha: 0.12), child: Icon(_icon(n.type), color: color, size: 19)),
                    title: AppText(n.title, style: TextStyle(fontSize: 13.5, fontWeight: n.isRead ? FontWeight.w600 : FontWeight.w800)),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: AppText('${n.body} · ${AppConfig.date(n.createdAt)}', style: const TextStyle(fontSize: 11, color: AppColors.muted)),
                    ),
                    trailing: n.isRead
                        ? null
                        : Container(width: 8, height: 8, decoration: const BoxDecoration(color: AppColors.blue, shape: BoxShape.circle)),
                    onTap: () {
                      if (!n.isRead) ref.read(appProvider.notifier).markNotificationRead(n.id);
                      showMessage(context, n.body);
                    },
                  ),
                );
              }).toList(),
            ),
          ),
      ],
    );
  }

  Color _color(AppNotificationType type) => switch (type) {
        AppNotificationType.academic => AppColors.doctor,
        AppNotificationType.finance => AppColors.finance,
        AppNotificationType.ticket => AppColors.technical,
        AppNotificationType.system => AppColors.blue,
        AppNotificationType.user => AppColors.teal,
      };

  IconData _icon(AppNotificationType type) => switch (type) {
        AppNotificationType.academic => Icons.school_outlined,
        AppNotificationType.finance => Icons.payments_outlined,
        AppNotificationType.ticket => Icons.support_agent_outlined,
        AppNotificationType.system => Icons.campaign_outlined,
        AppNotificationType.user => Icons.person_add_outlined,
      };
}
