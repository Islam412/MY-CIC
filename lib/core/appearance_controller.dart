import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/local_store.dart';

enum AppBackground { aurora, light, ocean, sunset, navy, dark }

extension AppBackgroundX on AppBackground {
  String get label => switch (this) {
        AppBackground.aurora => 'شفق',
        AppBackground.light => 'فاتح',
        AppBackground.ocean => 'محيطي',
        AppBackground.sunset => 'غروب',
        AppBackground.navy => 'كحلي',
        AppBackground.dark => 'داكن',
      };

  String get hint => switch (this) {
        AppBackground.aurora => 'تدرج ناعم مريح للعين',
        AppBackground.light => 'أبيض نظيف وكلاسيكي',
        AppBackground.ocean => 'نسيم أزرق مائي',
        AppBackground.sunset => 'دفء ذهبي ووردي',
        AppBackground.navy => 'عمق ملكي داكن',
        AppBackground.dark => 'وضع ليلي هادئ',
      };

  Color get scaffold => switch (this) {
        AppBackground.aurora => const Color(0xFFF4F7FC),
        AppBackground.light => const Color(0xFFF6F8FC),
        AppBackground.ocean => const Color(0xFFEAF7F8),
        AppBackground.sunset => const Color(0xFFFFF5EC),
        AppBackground.navy => const Color(0xFF0B2545),
        AppBackground.dark => const Color(0xFF111725),
      };

  List<Color> get gradient => switch (this) {
        AppBackground.aurora => const [Color(0xFFF8F6FF), Color(0xFFEEF4FF), Color(0xFFFFF8F2)],
        AppBackground.light => const [Color(0xFFF9FBFF), Color(0xFFF1F5FC)],
        AppBackground.ocean => const [Color(0xFFE7FBFA), Color(0xFFEBF3FF), Color(0xFFFFFFFF)],
        AppBackground.sunset => const [Color(0xFFFFF3E8), Color(0xFFFFEAF0), Color(0xFFFFFAEF)],
        AppBackground.navy => const [Color(0xFF06182E), Color(0xFF12365E), Color(0xFF0B2545)],
        AppBackground.dark => const [Color(0xFF0B111E), Color(0xFF151F33), Color(0xFF0F1626)],
      };

  Color get surface => switch (this) {
        AppBackground.navy => const Color(0xFF14355C),
        AppBackground.dark => const Color(0xFF172034),
        _ => Colors.white,
      };

  Color get foreground => switch (this) {
        AppBackground.navy || AppBackground.dark => Colors.white,
        _ => const Color(0xFF12233A),
      };

  bool get isDark => this == AppBackground.navy || this == AppBackground.dark;
}

const List<({String label, Color color})> accentOptions = [
  (label: 'أزرق', color: Color(0xFF1D5FA8)),
  (label: 'تركوازي', color: Color(0xFF0E9F9F)),
  (label: 'بنفسجي', color: Color(0xFF7B4FC7)),
  (label: 'أخضر', color: Color(0xFF17946A)),
  (label: 'برتقالي', color: Color(0xFFE06C3A)),
  (label: 'ذهبي', color: Color(0xFFB8860B)),
];

final backgroundProvider = StateProvider<AppBackground>((ref) {
  final value = LocalStore.read('appearance.background');
  return AppBackground.values.firstWhere(
    (item) => item.name == value,
    orElse: () => AppBackground.aurora,
  );
});

final darkModeProvider = StateProvider<bool>((ref) => LocalStore.read('appearance.dark') == '1');

final fontScaleProvider = StateProvider<double>((ref) => double.tryParse(LocalStore.read('appearance.scale') ?? '') ?? 1.0);

final accentColorProvider = StateProvider<Color>((ref) {
  final stored = int.tryParse(LocalStore.read('appearance.accent') ?? '');
  if (stored == null) return accentOptions.first.color;
  return accentOptions.any((option) => option.color.toARGB32() == stored) ? Color(stored) : accentOptions.first.color;
});

void setBackground(WidgetRef ref, AppBackground value) {
  ref.read(backgroundProvider.notifier).state = value;
  LocalStore.write('appearance.background', value.name);
}

void setDarkMode(WidgetRef ref, bool value) {
  ref.read(darkModeProvider.notifier).state = value;
  LocalStore.write('appearance.dark', value ? '1' : '0');
}

void setFontScale(WidgetRef ref, double value) {
  ref.read(fontScaleProvider.notifier).state = value;
  LocalStore.write('appearance.scale', value.toStringAsFixed(2));
}

void setAccentColor(WidgetRef ref, Color value) {
  ref.read(accentColorProvider.notifier).state = value;
  LocalStore.write('appearance.accent', value.toARGB32().toString());
}

void resetAppearance(WidgetRef ref) {
  setBackground(ref, AppBackground.aurora);
  setDarkMode(ref, false);
  setFontScale(ref, 1.0);
  setAccentColor(ref, accentOptions.first.color);
}
