import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/local_store.dart';

const soundOptions = <String, String>{
  'tone_chime': 'رنين واضح',
  'tone_soft': 'نغمة ناعمة',
  'tone_bright': 'نغمة مشرقة',
  'tone_pulse': 'نبض هادئ',
  'tone_alert': 'تنبيه لطيف',
  'tone_calm': 'نغمة هادئة',
  'tone_bell': 'جرس ميتنج',
};

final notificationSoundProvider = StateProvider<String>((ref) => LocalStore.read('sound.notification') ?? 'tone_chime');
final meetingSoundProvider = StateProvider<String>((ref) => LocalStore.read('sound.meeting') ?? 'tone_bell');

void setNotificationSound(WidgetRef ref, String value) {
  ref.read(notificationSoundProvider.notifier).state = value;
  LocalStore.write('sound.notification', value);
}

void setMeetingSound(WidgetRef ref, String value) {
  ref.read(meetingSoundProvider.notifier).state = value;
  LocalStore.write('sound.meeting', value);
}
