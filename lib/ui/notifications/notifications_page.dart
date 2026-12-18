import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/config.dart';
import '../../core/system_tables.dart';
import '../../core/theme.dart';
import '../../core/translations.dart';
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
  bool _unreadOnly = false;

  String _timeLabel(DateTime dt) {
    final hh = dt.hour.toString().padLeft(2, '0');
    final mm = dt.minute.toString().padLeft(2, '0');
    return '${AppConfig.date(dt)} · $hh:$mm';
  }

  void _openNotification(AppNotification n, AppUser user) {
    final controller = ref.read(appProvider.notifier);
    if (!n.isReadBy(user.id)) controller.markNotificationRead(n.id, userId: user.id);
    final route = (n.route ?? '').trim();
    if (route.isNotEmpty && Tables.canOpen(user, route)) {
      context.go(route);
    } else {
      showMessage(context, n.body);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(appProvider);
    final user = s.currentUser!;
    final controller = ref.read(appProvider.notifier);
    final all = controller.notificationsFor(user);
    final unread = all.where((n) => !n.isReadBy(user.id)).length;
    final items = all
        .where((n) => _filter == null || n.type == _filter)
        .where((n) => !_unreadOnly || !n.isReadBy(user.id))
        .toList();

    return ListView(
      padding: const EdgeInsets.only(bottom: 110),
      children: [
        PageHeader(
          title: 'الإشعارات',
          subtitle: '$unread غير مقروء من ${all.length} إشعار',
          icon: Icons.notifications_active_outlined,
          actions: [
            IconButton(
              tooltip: tx('إرسال إشعار تجريبي'),
              icon: const Icon(Icons.notification_add_outlined),
              onPressed: () {
                controller.notify(
                  'إشعار تجريبي',
                  'تم تفعيل إشعارات My CIC بنجاح',
                  AppNotificationType.system,
                  route: '/notifications',
                );
                showMessage(context, 'تم إرسال إشعار تجريبي');
              },
            ),
            if (unread > 0)
              IconButton(
                tooltip: tx('تعليم الكل كمقروء'),
                icon: const Icon(Icons.done_all_rounded),
                onPressed: () {
                  controller.markAllNotificationsRead(userId: user.id);
                  showMessage(context, 'تم تعليم كل الإشعارات كمقروءة');
                },
              ),
            IconButton(
              tooltip: tx('مسح الإشعارات'),
              icon: const Icon(Icons.delete_sweep_outlined),
              onPressed: () async {
                final ok = await confirmAction(
                  context,
                  title: 'مسح الإشعارات؟',
                  message: 'سيتم حذف إشعارات حسابك فقط.',
                  danger: true,
                );
                if (ok && mounted) {
                  controller.clearNotifications(user: user);
                  showMessage(context, 'تم مسح الإشعارات');
                }
              },
            ),
          ],
        ),
        SizedBox(
          height: 56,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
            scrollDirection: Axis.horizontal,
            children: [
              ChoiceChip(
                avatar: const Icon(Icons.all_inbox_outlined, size: 16),
                label: const AppText('الكل', style: TextStyle(fontSize: 11.5)),
                selected: _filter == null && !_unreadOnly,
                onSelected: (_) => setState(() {
                  _filter = null;
                  _unreadOnly = false;
                }),
              ),
              const SizedBox(width: 8),
              ChoiceChip(
                avatar: Icon(Icons.mark_email_unread_outlined, size: 16, color: unread > 0 ? AppColors.danger : AppColors.muted),
                label: AppText('${tx('غير المقروءة')} ($unread)', style: const TextStyle(fontSize: 11.5)),
                selected: _unreadOnly,
                selectedColor: AppColors.danger.withValues(alpha: 0.14),
                onSelected: (value) => setState(() => _unreadOnly = value),
              ),
              const SizedBox(width: 8),
              ...AppNotificationType.values.expand((t) => [
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        avatar: Icon(_icon(t), size: 15, color: _color(t)),
                        label: AppText(t.label, style: const TextStyle(fontSize: 11.5)),
                        selected: _filter == t && !_unreadOnly,
                        selectedColor: _color(t).withValues(alpha: 0.16),
                        onSelected: (value) => setState(() {
                          _filter = value ? t : null;
                          _unreadOnly = false;
                        }),
                      ),
                    ),
                  ]),
            ],
          ),
        ),
        if (items.isEmpty)
          EmptyView(
            title: _unreadOnly ? 'لا توجد إشعارات غير مقروءة' : 'لا توجد إشعارات',
            message: 'ستظهر هنا كل التحديثات الخاصة بك',
            icon: Icons.notifications_none_outlined,
          )
        else
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
            child: Column(
              children: items.map((n) {
                final color = _color(n.type);
                final read = n.isReadBy(user.id);
                return Dismissible(
                  key: ValueKey(n.id),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsetsDirectional.only(end: 20),
                    alignment: AlignmentDirectional.centerEnd,
                    decoration: BoxDecoration(
                      color: AppColors.danger,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: const Row(mainAxisSize: MainAxisSize.min, children: [
                      AppText('حذف', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 12)),
                      SizedBox(width: 6),
                      Icon(Icons.delete_outline_rounded, color: Colors.white, size: 20),
                    ]),
                  ),
                  onDismissed: (_) {
                    controller.deleteNotification(n.id);
                    showMessage(context, 'تم حذف الإشعار');
                  },
                  child: Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () => _openNotification(n, user),
                      child: Container(
                        decoration: BoxDecoration(
                          border: BorderDirectional(
                            start: BorderSide(color: read ? Colors.transparent : color, width: 4),
                          ),
                          gradient: LinearGradient(
                            colors: read
                                ? [context.surfaceColor, context.surfaceColor]
                                : [color.withValues(alpha: 0.10), context.surfaceColor],
                            begin: AlignmentDirectional.centerStart,
                            end: AlignmentDirectional.centerEnd,
                          ),
                        ),
                        padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Stack(
                              clipBehavior: Clip.none,
                              children: [
                                Container(
                                  width: 42,
                                  height: 42,
                                  decoration: BoxDecoration(
                                    color: color.withValues(alpha: 0.13),
                                    borderRadius: BorderRadius.circular(13),
                                  ),
                                  child: Icon(_icon(n.type), color: color, size: 20),
                                ),
                                if (!read)
                                  PositionedDirectional(
                                    top: -2,
                                    end: -2,
                                    child: Container(
                                      width: 11,
                                      height: 11,
                                      decoration: BoxDecoration(
                                        color: AppColors.danger,
                                        shape: BoxShape.circle,
                                        border: Border.all(color: context.surfaceColor, width: 2),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(children: [
                                    Expanded(
                                      child: AppText(
                                        n.title,
                                        style: TextStyle(fontSize: 13.5, fontWeight: read ? FontWeight.w600 : FontWeight.w800, height: 1.3),
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    StatusChip(n.type.label, color),
                                  ]),
                                  const SizedBox(height: 5),
                                  AppText(
                                    n.body,
                                    maxLines: 3,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(fontSize: 11.5, height: 1.45, color: context.mutedColor),
                                  ),
                                  const SizedBox(height: 8),
                                  Row(children: [
                                    Icon(Icons.schedule_rounded, size: 13, color: context.mutedColor),
                                    const SizedBox(width: 4),
                                    Expanded(
                                      child: AppText(
                                        _timeLabel(n.createdAt),
                                        style: TextStyle(fontSize: 10.5, color: context.mutedColor, fontWeight: FontWeight.w600),
                                      ),
                                    ),
                                    if (n.route != null && n.route!.isNotEmpty)
                                      Padding(
                                        padding: const EdgeInsetsDirectional.only(start: 6),
                                        child: Icon(Icons.arrow_forward_rounded, size: 15, color: color),
                                      ),
                                  ]),
                                ],
                              ),
                            ),
                            if (!read)
                              Padding(
                                padding: const EdgeInsetsDirectional.only(start: 4),
                                child: IconButton(
                                  tooltip: tx('تعليم كمقروء'),
                                  visualDensity: VisualDensity.compact,
                                  constraints: const BoxConstraints.tightFor(width: 34, height: 34),
                                  padding: EdgeInsets.zero,
                                  icon: Icon(Icons.mark_email_read_outlined, size: 18, color: color),
                                  onPressed: () => controller.markNotificationRead(n.id, userId: user.id),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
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
