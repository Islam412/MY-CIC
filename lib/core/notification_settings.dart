import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/local_store.dart';
import '../services/notification_service.dart';

/// Whether system notifications are shown in the device notification shade.
/// The default is enabled; the preference is stored locally.
final systemNotificationsProvider = StateProvider<bool>((ref) => LocalStore.read('notifications.enabled') != '0');

void setSystemNotifications(WidgetRef ref, bool value) {
  ref.read(systemNotificationsProvider.notifier).state = value;
  LocalStore.write('notifications.enabled', value ? '1' : '0');
  if (value) {
    NotificationService.instance.requestPermission();
  } else {
    NotificationService.instance.cancelAll();
  }
}
