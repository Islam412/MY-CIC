import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/local_store.dart';

final autoSpeakProvider = StateProvider<bool>((ref) => LocalStore.read('ai.autospeak') == '1');

final speechRateProvider = StateProvider<double>((ref) => double.tryParse(LocalStore.read('ai.rate') ?? '') ?? 0.92);

final aiFocusRequestProvider = StateProvider<int>((ref) => 0);

void setAutoSpeak(WidgetRef ref, bool value) {
  ref.read(autoSpeakProvider.notifier).state = value;
  LocalStore.write('ai.autospeak', value ? '1' : '0');
}

void setSpeechRate(WidgetRef ref, double value) {
  ref.read(speechRateProvider.notifier).state = value;
  LocalStore.write('ai.rate', value.toStringAsFixed(2));
}
