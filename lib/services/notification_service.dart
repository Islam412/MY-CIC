import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../core/locale_controller.dart';
import '../data/models.dart';

/// Local-first notification delivery: system notifications on Android, iOS,
/// macOS and Linux plus route handling when a notification is tapped.
class NotificationService {
  static final NotificationService instance = NotificationService._();

  NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();
  bool _ready = false;
  bool _initializing = false;
  int _nextId = 1000;
  ValueChanged<String>? _onSelectRoute;
  String? _pendingRoute;

  Future<void> init() async {
    if (_ready || _initializing) return;
    _initializing = true;
    try {
      const android = AndroidInitializationSettings('@mipmap/ic_launcher');
      const darwin = DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      );
      const linux = LinuxInitializationSettings(defaultActionName: 'Open');
      await _plugin.initialize(
        const InitializationSettings(android: android, iOS: darwin, macOS: darwin, linux: linux),
        onDidReceiveNotificationResponse: _handleResponse,
      );
      try {
        final launch = await _plugin.getNotificationAppLaunchDetails();
        final payload = launch?.notificationResponse?.payload?.trim();
        if (launch?.didNotificationLaunchApp == true && payload != null && payload.isNotEmpty) {
          _pendingRoute = payload;
        }
      } catch (_) {}
      _ready = true;
    } catch (_) {
      _ready = false;
    } finally {
      _initializing = false;
    }
  }

  Future<bool> requestPermission() async {
    if (!_ready) await init();
    if (!_ready) return false;
    try {
      final android = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
      if (android != null) {
        final granted = await android.requestNotificationsPermission();
        return granted ?? true;
      }
      final ios = _plugin.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>();
      if (ios != null) {
        final granted = await ios.requestPermissions(alert: true, badge: true, sound: true);
        return granted ?? true;
      }
      final macos = _plugin.resolvePlatformSpecificImplementation<MacOSFlutterLocalNotificationsPlugin>();
      if (macos != null) {
        final granted = await macos.requestPermissions(alert: true, badge: true, sound: true);
        return granted ?? true;
      }
      return true;
    } catch (_) {
      return false;
    }
  }

  void _handleResponse(NotificationResponse response) {
    final route = response.payload?.trim();
    if (route == null || route.isEmpty) return;
    final handler = _onSelectRoute;
    if (handler != null) {
      handler(route);
    } else {
      _pendingRoute = route;
    }
  }

  /// Connects notification taps to the app router. Pending taps received
  /// while the app was starting are delivered once the handler is attached.
  void attachRouteHandler(ValueChanged<String> handler) {
    _onSelectRoute = handler;
    final pending = _pendingRoute;
    _pendingRoute = null;
    if (pending != null && pending.isNotEmpty) {
      scheduleMicrotask(() => _onSelectRoute?.call(pending));
    }
  }

  String _channelLabel(AppNotificationType type) => switch (type) {
        AppNotificationType.academic => 'Academic notifications',
        AppNotificationType.finance => 'Finance notifications',
        AppNotificationType.ticket => 'Support notifications',
        AppNotificationType.user => 'Account notifications',
        AppNotificationType.system => 'General notifications',
      };

  Future<void> show({
    int? id,
    required String title,
    required String body,
    required String sound,
    AppNotificationType type = AppNotificationType.system,
    String? route,
    bool meeting = false,
    int? badgeCount,
  }) async {
    if (!_ready) await init();
    if (!_ready) return;
    try {
      final channelId = 'cic_${meeting ? 'meeting' : type.name}_$sound';
      final channelName = meeting ? 'Meeting calls' : _channelLabel(type);
      final androidPlugin = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
      final channel = AndroidNotificationChannel(
        channelId,
        channelName,
        description: 'My CIC $channelName',
        importance: Importance.max,
        playSound: true,
        sound: RawResourceAndroidNotificationSound(sound),
        enableVibration: true,
        showBadge: true,
      );
      await androidPlugin?.createNotificationChannel(channel);
      final android = AndroidNotificationDetails(
        channelId,
        channelName,
        channelDescription: 'My CIC $channelName',
        importance: Importance.max,
        priority: Priority.high,
        sound: RawResourceAndroidNotificationSound(sound),
        playSound: true,
        enableVibration: true,
        showWhen: true,
        autoCancel: true,
        category: AndroidNotificationCategory.message,
        styleInformation: BigTextStyleInformation(body),
        visibility: NotificationVisibility.public,
      );
      final darwin = DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
        badgeNumber: badgeCount,
      );
      final linux = LinuxNotificationDetails(
        sound: ThemeLinuxSound('message'),
        urgency: LinuxNotificationUrgency.normal,
        timeout: const LinuxNotificationTimeout.systemDefault(),
        category: LinuxNotificationCategory.im,
      );
      await _plugin.show(
        id ?? _nextId++,
        title,
        body,
        NotificationDetails(android: android, iOS: darwin, macOS: darwin, linux: linux),
        payload: route ?? '',
      );
    } catch (_) {}
  }

  /// Plays the selected tone through a real local notification so the user
  /// can preview every notification/meeting sound before choosing it.
  Future<void> previewSound(String sound, {bool meeting = false}) async {
    await requestPermission();
    final arabic = appLocale.value.languageCode == 'ar';
    await show(
      title: arabic ? 'تجربة النغمة' : 'Tone preview',
      body: meeting
          ? (arabic ? 'نغمة مكالمات الميتنج المختارة' : 'Selected meeting call tone')
          : (arabic ? 'نغمة الإشعارات المختارة' : 'Selected notification tone'),
      sound: sound,
      meeting: meeting,
      type: AppNotificationType.system,
    );
  }

  Future<void> cancelAll() async {
    if (!_ready) return;
    try {
      await _plugin.cancelAll();
    } catch (_) {}
  }
}
