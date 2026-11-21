import 'package:flutter/material.dart';

import 'animations.dart';
import 'appearance_controller.dart';
import 'enums.dart';

class AppColors {
  static const navy = Color(0xFF0B2545);
  static const blue = Color(0xFF1D5FA8);
  static const teal = Color(0xFF0E9F9F);
  static const gold = Color(0xFFD4A017);
  static const background = Color(0xFFF5F7FF);
  static const surface = Colors.white;
  static const text = Color(0xFF16263D);
  static const muted = Color(0xFF6B7A90);
  static const border = Color(0xFFE4EAF4);
  static const success = Color(0xFF1E9E6A);
  static const warning = Color(0xFFE08A00);
  static const danger = Color(0xFFD64550);
  static const student = Color(0xFF1D5FA8);
  static const doctor = Color(0xFF7B4FC7);
  static const admin = Color(0xFF0B2545);
  static const finance = Color(0xFF1E9E6A);
  static const technical = Color(0xFFE06C3A);

  static Color roleColor(AppRole role) => switch (role) {
        AppRole.student => student,
        AppRole.doctor => doctor,
        AppRole.admin => admin,
        AppRole.finance => finance,
        AppRole.technical => technical,
      };
}

extension AppContextColors on BuildContext {
  Color get primary => Theme.of(this).colorScheme.primary;
  Color get surfaceColor => Theme.of(this).colorScheme.surface;
  Color get onSurfaceColor => Theme.of(this).colorScheme.onSurface;
  Color get foregroundColor => isDark ? Colors.white : AppColors.text;
  Color get mutedColor => isDark ? Colors.white70 : AppColors.muted;
  Color get subtleColor => isDark ? Colors.white54 : AppColors.muted;
  bool get isDark => Theme.of(this).brightness == Brightness.dark;
}

class AppTheme {
  static const String font = 'Amiry';

  static ThemeData light({Color accent = AppColors.blue}) {
    final scheme = ColorScheme.fromSeed(
      seedColor: accent,
      primary: accent,
      surface: AppColors.surface,
      surfaceTint: Colors.transparent,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      canvasColor: Colors.transparent,
      scaffoldBackgroundColor: Colors.transparent,
      fontFamily: font,
      visualDensity: VisualDensity.adaptivePlatformDensity,
      textTheme: const TextTheme(
        displayLarge: TextStyle(fontWeight: FontWeight.w700, height: 1.2),
        displayMedium: TextStyle(fontWeight: FontWeight.w700, height: 1.25),
        titleLarge: TextStyle(fontWeight: FontWeight.w700, height: 1.3),
        titleMedium: TextStyle(fontWeight: FontWeight.w700, height: 1.35),
        bodyLarge: TextStyle(fontWeight: FontWeight.w400, height: 1.6),
        bodyMedium: TextStyle(fontWeight: FontWeight.w400, height: 1.55),
        bodySmall: TextStyle(height: 1.5),
        labelLarge: TextStyle(fontWeight: FontWeight.w700),
      ),
      appBarTheme: AppBarTheme(
        centerTitle: true,
        elevation: 0,
        scrolledUnderElevation: 1,
        backgroundColor: AppColors.surface.withValues(alpha: 0.88),
        foregroundColor: AppColors.text,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: const TextStyle(fontFamily: font, fontSize: 19, fontWeight: FontWeight.w700, color: AppColors.text),
      ),
      cardTheme: CardThemeData(
        elevation: 1,
        color: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        shadowColor: accent.withValues(alpha: 0.08),
        margin: const EdgeInsets.symmetric(vertical: 6),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: const BorderSide(color: AppColors.border),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFFF7F9FC),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: AppColors.border)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: AppColors.border)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: accent, width: 1.8)),
        labelStyle: const TextStyle(fontFamily: font, color: AppColors.muted, fontSize: 14),
        hintStyle: const TextStyle(fontFamily: font, color: AppColors.muted, fontSize: 13),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: accent,
          foregroundColor: Colors.white,
          elevation: 3,
          shadowColor: accent.withValues(alpha: 0.28),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 15),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          textStyle: const TextStyle(fontFamily: font, fontWeight: FontWeight.w700, fontSize: 14),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: accent,
          foregroundColor: Colors.white,
          elevation: 2,
          shadowColor: accent.withValues(alpha: 0.22),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: const TextStyle(fontFamily: font, fontWeight: FontWeight.w700, fontSize: 13),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        side: BorderSide.none,
        labelStyle: const TextStyle(fontFamily: font, fontSize: 12, fontWeight: FontWeight.w600),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.surface.withValues(alpha: 0.94),
        elevation: 0,
        indicatorColor: accent.withValues(alpha: 0.13),
        labelTextStyle: WidgetStateProperty.all(const TextStyle(fontFamily: font, fontSize: 11.5, fontWeight: FontWeight.w700)),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: Colors.transparent,
        indicatorColor: accent.withValues(alpha: 0.13),
        selectedIconTheme: IconThemeData(color: accent),
        selectedLabelTextStyle: TextStyle(color: accent, fontWeight: FontWeight.w700, fontSize: 11.5),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: accent,
        foregroundColor: Colors.white,
        elevation: 5,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      dividerTheme: const DividerThemeData(color: AppColors.border, space: 1),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: accent, linearTrackColor: accent.withValues(alpha: 0.12)),
      listTileTheme: ListTileThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
        titleTextStyle: const TextStyle(fontFamily: font, fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.text),
        subtitleTextStyle: const TextStyle(fontFamily: font, fontSize: 12, color: AppColors.muted),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        contentTextStyle: const TextStyle(fontFamily: font, fontSize: 13),
      ),
      dialogTheme: DialogThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        titleTextStyle: const TextStyle(fontFamily: font, fontSize: 18, fontWeight: FontWeight.w700),
        contentTextStyle: const TextStyle(fontFamily: font, fontSize: 13.5, height: 1.5),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: Colors.transparent,
        modalBackgroundColor: Colors.transparent,
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: accent,
        thumbColor: accent,
        overlayColor: accent.withValues(alpha: 0.14),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? accent : null),
        trackColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? accent.withValues(alpha: 0.45) : null),
      ),
      textSelectionTheme: TextSelectionThemeData(cursorColor: accent, selectionColor: accent.withValues(alpha: 0.22)),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: AppPageTransitionBuilder(),
          TargetPlatform.iOS: AppPageTransitionBuilder(),
          TargetPlatform.linux: AppPageTransitionBuilder(),
          TargetPlatform.macOS: AppPageTransitionBuilder(),
          TargetPlatform.windows: AppPageTransitionBuilder(),
        },
      ),
    );
  }

  static List<Color> gradientFor(AppBackground background, bool dark) {
    if (dark) return const [Color(0xFF0D1220), Color(0xFF182238), Color(0xFF111725)];
    return background.gradient;
  }

  static ThemeData themed({
    required AppBackground background,
    required bool dark,
    required double scale,
    Color accent = AppColors.blue,
  }) {
    final base = light(accent: accent);
    final isDark = dark || background.isDark;
    final scheme = ColorScheme.fromSeed(
      seedColor: accent,
      primary: accent,
      brightness: isDark ? Brightness.dark : Brightness.light,
      surface: isDark ? const Color(0xFF1A2233) : background.surface,
      surfaceTint: Colors.transparent,
    );
    final foreground = isDark ? Colors.white : background.foreground;
    final muted = isDark ? Colors.white70 : AppColors.muted;
    final border = isDark ? Colors.white.withValues(alpha: 0.16) : AppColors.border;
    final surface = isDark ? const Color(0xFF1A2233) : background.surface;
    return base.copyWith(
      colorScheme: scheme,
      canvasColor: Colors.transparent,
      scaffoldBackgroundColor: Colors.transparent,
      appBarTheme: base.appBarTheme.copyWith(
        backgroundColor: surface.withValues(alpha: isDark ? 0.9 : 0.86),
        foregroundColor: foreground,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: TextStyle(fontFamily: font, fontSize: 19 * scale, fontWeight: FontWeight.w700, color: foreground),
      ),
      cardTheme: base.cardTheme.copyWith(
        color: surface,
        surfaceTintColor: Colors.transparent,
        shadowColor: accent.withValues(alpha: isDark ? 0.16 : 0.08),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22), side: BorderSide(color: border)),
      ),
      inputDecorationTheme: base.inputDecorationTheme.copyWith(
        fillColor: isDark ? Colors.white10 : const Color(0xFFF7F9FC),
        hintStyle: TextStyle(fontFamily: font, color: muted, fontSize: 13 * scale),
        labelStyle: TextStyle(fontFamily: font, color: muted, fontSize: 14 * scale),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: accent, width: 1.8)),
      ),
      listTileTheme: base.listTileTheme.copyWith(
        titleTextStyle: TextStyle(fontFamily: font, fontSize: 14 * scale, fontWeight: FontWeight.w700, color: foreground),
        subtitleTextStyle: TextStyle(fontFamily: font, fontSize: 12 * scale, color: muted),
      ),
      chipTheme: base.chipTheme.copyWith(
        labelStyle: TextStyle(fontFamily: font, fontSize: 12 * scale, fontWeight: FontWeight.w600, color: foreground),
      ),
      navigationBarTheme: base.navigationBarTheme.copyWith(backgroundColor: surface.withValues(alpha: 0.95)),
      dividerTheme: DividerThemeData(color: border, space: 1),
      dialogTheme: base.dialogTheme.copyWith(
        titleTextStyle: TextStyle(fontFamily: font, fontSize: 18 * scale, fontWeight: FontWeight.w700, color: foreground),
        contentTextStyle: TextStyle(fontFamily: font, fontSize: 13.5 * scale, height: 1.5, color: foreground),
      ),
      snackBarTheme: base.snackBarTheme.copyWith(
        contentTextStyle: TextStyle(fontFamily: font, fontSize: 13 * scale, color: Colors.white),
      ),
      iconTheme: IconThemeData(color: foreground),
      textTheme: base.textTheme.apply(fontFamily: font, bodyColor: foreground, displayColor: foreground).copyWith(
            displayLarge: base.textTheme.displayLarge?.copyWith(fontSize: 36 * scale),
            displayMedium: base.textTheme.displayMedium?.copyWith(fontSize: 28 * scale),
            titleLarge: base.textTheme.titleLarge?.copyWith(fontSize: 21 * scale),
            titleMedium: base.textTheme.titleMedium?.copyWith(fontSize: 16.5 * scale),
            bodyLarge: base.textTheme.bodyLarge?.copyWith(fontSize: 15.5 * scale),
            bodyMedium: base.textTheme.bodyMedium?.copyWith(fontSize: 13.5 * scale),
            bodySmall: base.textTheme.bodySmall?.copyWith(fontSize: 11.5 * scale),
          ),
    );
  }
}
