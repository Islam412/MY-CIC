import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  static final NotificationService instance = NotificationService._();

  NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();
  bool _ready = false;

  Future<void> init() async {
    if (_ready) return;
    try {
      const android = AndroidInitializationSettings('@mipmap/ic_launcher');
      const darwin = DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      );
      await _plugin.initialize(const InitializationSettings(android: android, iOS: darwin, macOS: darwin));
      await _plugin
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
          ?.requestNotificationsPermission();
      _ready = true;
    } catch (_) {}
  }

  Future<void> show({
    required int id,
    required String title,
    required String body,
    required String sound,
    bool meeting = false,
  }) async {
    if (!_ready) await init();
    if (!_ready) return;
    try {
      final android = AndroidNotificationDetails(
        meeting ? 'meeting_calls' : 'app_notifications',
        meeting ? 'مكالمات الميتنج' : 'إشعارات التطبيق',
        channelDescription: meeting ? 'نغمة عند بدء الميتنج' : 'نغمة الإشعارات العامة',
        importance: Importance.max,
        priority: Priority.high,
        sound: RawResourceAndroidNotificationSound(sound),
        playSound: true,
        enableVibration: true,
      );
      final darwin = DarwinNotificationDetails(sound: '$sound.wav');
      await _plugin.show(
        id,
        title,
        body,
        NotificationDetails(android: android, iOS: darwin, macOS: darwin),
      );
    } catch (_) {}
  }
}
