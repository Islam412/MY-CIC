import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/local_store.dart';

final ValueNotifier<Locale> appLocale = ValueNotifier<Locale>(const Locale('ar'));

final localeProvider = NotifierProvider<LocaleController, Locale>(LocaleController.new);

class LocaleController extends Notifier<Locale> {
  @override
  Locale build() {
    final code = LocalStore.read('ci_locale');
    final locale = Locale(code == 'en' ? 'en' : 'ar');
    appLocale.value = locale;
    return locale;
  }

  void setLocale(Locale locale) {
    appLocale.value = locale;
    LocalStore.write('ci_locale', locale.languageCode);
    state = locale;
  }

  void toggle() {
    setLocale(state.languageCode == 'ar' ? const Locale('en') : const Locale('ar'));
  }
}
