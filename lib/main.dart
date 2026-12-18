import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'services/local_store.dart';
import 'services/media_store.dart';
import 'services/notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await LocalStore.init();
  await NotificationService.instance.init();
  if (LocalStore.read('notifications.enabled') != '0') {
    await NotificationService.instance.requestPermission();
  }
  await MediaStore.init();
  await MediaStore.migrateLegacy('ci_v1_users');
  await MediaStore.migrateLegacy('ci_v1_materials');
  runApp(const ProviderScope(child: CanadianInstituteApp()));
}
