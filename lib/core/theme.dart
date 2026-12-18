import 'package:flutter/material.dart';

import 'animations.dart';
import 'appearance_controller.dart';
import 'enums.dart';

class AppColors {
  static const navy = Color(0xFF0B2545);
  static const blue = Color(0xFF1D5FA8);
  static const teal = Color(0xFF0E9F9F);
  static const gold = Color(0xFFD4A017);
  static const background = Color(0xFFF4F7FC);
  static const surface = Colors.white;
  static const text = Color(0xFF12233A);
  static const muted = Color(0xFF68788F);
  static const border = Color(0xFFE2E9F3);
  static const success = Color(0xFF17946A);
  static const warning = Color(0xFFE08A00);
  static const danger = Color(0xFFD64550);
  static const student = Color(0xFF1D5FA8);
  static const doctor = Color(0xFF7B4FC7);
  static const admin = Color(0xFF0B2545);
  static const finance = Color(0xFF17946A);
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
  Color get borderColor => Theme.of(this).dividerColor;
  Color get inputFillColor => isDark ? Colors.white.withValues(alpha: 0.06) : const Color(0xFFF6F8FC);
  bool get isDark => Theme.of(this).brightness == Brightness.dark;
}

class AppTheme {
  static const String font = 'Amiry';

  static const Color _darkSurface = Color(0xFF151F31);
  static const Color _darkSurfaceHigh = Color(0xFF1C2940);
  static const Color _darkBorder = Color(0xFF2A3A56);

  static ThemeData light({Color accent = AppColors.blue, String fontFamily = font}) {
    final scheme = ColorScheme.fromSeed(
      seedColor: accent,
      primary: accent,
      secondary: AppColors.teal,
      tertiary: AppColors.gold,
      surface: AppColors.surface,
      surfaceContainerHighest: const Color(0xFFEEF3FB),
      surfaceTint: Colors.transparent,
      error: AppColors.danger,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      canvasColor: Colors.transparent,
      scaffoldBackgroundColor: Colors.transparent,
      fontFamily: fontFamily,
      splashFactory: InkRipple.splashFactory,
      visualDensity: VisualDensity.adaptivePlatformDensity,
      textTheme: TextTheme(
        displayLarge: TextStyle(fontWeight: FontWeight.w800, height: 1.15, letterSpacing: -0.5),
        displayMedium: TextStyle(fontWeight: FontWeight.w800, height: 1.2, letterSpacing: -0.4),
        displaySmall: TextStyle(fontWeight: FontWeight.w800, height: 1.25),
        headlineMedium: TextStyle(fontWeight: FontWeight.w800, height: 1.3),
        titleLarge: TextStyle(fontWeight: FontWeight.w800, height: 1.3),
        titleMedium: TextStyle(fontWeight: FontWeight.w700, height: 1.35),
        titleSmall: TextStyle(fontWeight: FontWeight.w700, height: 1.4),
        bodyLarge: TextStyle(fontWeight: FontWeight.w400, height: 1.6),
        bodyMedium: TextStyle(fontWeight: FontWeight.w400, height: 1.55),
        bodySmall: TextStyle(height: 1.5),
        labelLarge: TextStyle(fontWeight: FontWeight.w700, letterSpacing: 0.1),
      ),
      appBarTheme: AppBarTheme(
        centerTitle: true,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: AppColors.surface.withValues(alpha: 0.9),
        foregroundColor: AppColors.text,
        surfaceTintColor: Colors.transparent,
        iconTheme: const IconThemeData(color: AppColors.text, size: 22),
        actionsIconTheme: const IconThemeData(color: AppColors.text, size: 22),
        titleTextStyle: TextStyle(fontFamily: fontFamily, fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.text),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        shadowColor: accent.withValues(alpha: 0.10),
        margin: const EdgeInsets.symmetric(vertical: 6),
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: const BorderSide(color: AppColors.border),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFFF6F8FC),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        prefixIconColor: AppColors.muted,
        suffixIconColor: AppColors.muted,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: AppColors.border)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: AppColors.border)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: accent, width: 1.8)),
        errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: AppColors.danger, width: 1.4)),
        focusedErrorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: AppColors.danger, width: 1.8)),
        labelStyle: TextStyle(fontFamily: fontFamily, color: AppColors.muted, fontSize: 14),
        hintStyle: TextStyle(fontFamily: fontFamily, color: AppColors.muted, fontSize: 13),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: accent,
          foregroundColor: Colors.white,
          elevation: 2,
          shadowColor: accent.withValues(alpha: 0.3),
          minimumSize: const Size(64, 48),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          textStyle: TextStyle(fontFamily: fontFamily, fontWeight: FontWeight.w700, fontSize: 14),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: accent,
          foregroundColor: Colors.white,
          elevation: 0,
          minimumSize: const Size(56, 44),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: TextStyle(fontFamily: fontFamily, fontWeight: FontWeight.w700, fontSize: 13),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: accent,
          side: BorderSide(color: accent.withValues(alpha: 0.45)),
          minimumSize: const Size(56, 44),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: TextStyle(fontFamily: fontFamily, fontWeight: FontWeight.w700, fontSize: 13),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: accent,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: TextStyle(fontFamily: fontFamily, fontWeight: FontWeight.w700, fontSize: 12.5),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: AppColors.text,
          highlightColor: accent.withValues(alpha: 0.10),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        side: BorderSide.none,
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
        labelStyle: TextStyle(fontFamily: fontFamily, fontSize: 12, fontWeight: FontWeight.w600),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 68,
        backgroundColor: AppColors.surface.withValues(alpha: 0.96),
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        indicatorColor: accent.withValues(alpha: 0.14),
        indicatorShape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(size: 23, color: states.contains(WidgetState.selected) ? accent : AppColors.muted),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => TextStyle(
            fontFamily: fontFamily,
            fontSize: 11,
            fontWeight: states.contains(WidgetState.selected) ? FontWeight.w800 : FontWeight.w600,
            color: states.contains(WidgetState.selected) ? accent : AppColors.muted,
          ),
        ),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: Colors.transparent,
        indicatorColor: accent.withValues(alpha: 0.14),
        indicatorShape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        selectedIconTheme: IconThemeData(color: accent, size: 23),
        unselectedIconTheme: const IconThemeData(color: AppColors.muted, size: 22),
        selectedLabelTextStyle: TextStyle(color: accent, fontWeight: FontWeight.w800, fontSize: 11),
        unselectedLabelTextStyle: TextStyle(color: AppColors.muted, fontWeight: FontWeight.w600, fontSize: 11),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: accent,
        foregroundColor: Colors.white,
        elevation: 4,
        highlightElevation: 8,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      dividerTheme: const DividerThemeData(color: AppColors.border, space: 1, thickness: 1),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: accent, linearTrackColor: accent.withValues(alpha: 0.12)),
      listTileTheme: ListTileThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        iconColor: AppColors.muted,
        titleTextStyle: TextStyle(fontFamily: fontFamily, fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.text),
        subtitleTextStyle: TextStyle(fontFamily: fontFamily, fontSize: 12, color: AppColors.muted),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        elevation: 6,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        backgroundColor: AppColors.navy,
        contentTextStyle: TextStyle(fontFamily: fontFamily, fontSize: 13, color: Colors.white),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.surface,
        elevation: 12,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
        titleTextStyle: TextStyle(fontFamily: fontFamily, fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.text),
        contentTextStyle: TextStyle(fontFamily: fontFamily, fontSize: 13.5, height: 1.5, color: AppColors.text),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: Colors.transparent,
        modalBackgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: AppColors.surface,
        elevation: 8,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18), side: const BorderSide(color: AppColors.border)),
        textStyle: TextStyle(fontFamily: fontFamily, fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.text),
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(color: AppColors.navy.withValues(alpha: 0.94), borderRadius: BorderRadius.circular(10)),
        textStyle: TextStyle(fontFamily: fontFamily, fontSize: 11.5, color: Colors.white),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: accent,
        inactiveTrackColor: accent.withValues(alpha: 0.16),
        thumbColor: accent,
        overlayColor: accent.withValues(alpha: 0.14),
        trackHeight: 5,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? Colors.white : null),
        trackColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? accent : null),
        trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
      ),
      textSelectionTheme: TextSelectionThemeData(cursorColor: accent, selectionColor: accent.withValues(alpha: 0.22)),
      scrollbarTheme: ScrollbarThemeData(
        thickness: WidgetStateProperty.all(6),
        radius: const Radius.circular(8),
        thumbColor: WidgetStateProperty.all(AppColors.muted.withValues(alpha: 0.35)),
      ),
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
    if (dark) return const [Color(0xFF0A1120), Color(0xFF131E33), Color(0xFF0D1526)];
    return background.gradient;
  }

  static ThemeData themed({
    required AppBackground background,
    required bool dark,
    required double scale,
    Color accent = AppColors.blue,
    String fontFamily = font,
    double cardRadius = 24,
  }) {
    final base = light(accent: accent, fontFamily: fontFamily);
    BorderRadius br(double value) => BorderRadius.circular(value * (cardRadius / 24));
    final isDark = dark || background.isDark;
    final surface = isDark ? _darkSurface : background.surface;
    final foreground = isDark ? Colors.white : background.foreground;
    final muted = isDark ? Colors.white70 : AppColors.muted;
    final border = isDark ? _darkBorder : AppColors.border;
    final scheme = ColorScheme.fromSeed(
      seedColor: accent,
      primary: accent,
      secondary: AppColors.teal,
      tertiary: AppColors.gold,
      brightness: isDark ? Brightness.dark : Brightness.light,
      surface: surface,
      surfaceContainerHighest: isDark ? _darkSurfaceHigh : const Color(0xFFEEF3FB),
      surfaceTint: Colors.transparent,
      error: AppColors.danger,
    );
    return base.copyWith(
      colorScheme: scheme,
      canvasColor: Colors.transparent,
      scaffoldBackgroundColor: Colors.transparent,
      appBarTheme: base.appBarTheme.copyWith(
        backgroundColor: surface.withValues(alpha: isDark ? 0.92 : 0.88),
        foregroundColor: foreground,
        surfaceTintColor: Colors.transparent,
        iconTheme: IconThemeData(color: foreground, size: 22),
        actionsIconTheme: IconThemeData(color: foreground, size: 22),
        titleTextStyle: TextStyle(fontFamily: fontFamily, fontSize: 18 * scale, fontWeight: FontWeight.w800, color: foreground),
      ),
      cardTheme: base.cardTheme.copyWith(
        color: surface,
        surfaceTintColor: Colors.transparent,
        shadowColor: accent.withValues(alpha: isDark ? 0.18 : 0.10),
        shape: RoundedRectangleBorder(borderRadius: br(24), side: BorderSide(color: border)),
      ),
      inputDecorationTheme: base.inputDecorationTheme.copyWith(
        fillColor: isDark ? Colors.white.withValues(alpha: 0.06) : const Color(0xFFF6F8FC),
        hintStyle: TextStyle(fontFamily: fontFamily, color: muted, fontSize: 13 * scale),
        labelStyle: TextStyle(fontFamily: fontFamily, color: muted, fontSize: 14 * scale),
        prefixIconColor: muted,
        suffixIconColor: muted,
        focusedBorder: OutlineInputBorder(borderRadius: br(16), borderSide: BorderSide(color: accent, width: 1.8)),
        enabledBorder: OutlineInputBorder(borderRadius: br(16), borderSide: BorderSide(color: border)),
        border: OutlineInputBorder(borderRadius: br(16), borderSide: BorderSide(color: border)),
      ),
      listTileTheme: base.listTileTheme.copyWith(
        iconColor: muted,
        titleTextStyle: TextStyle(fontFamily: fontFamily, fontSize: 14 * scale, fontWeight: FontWeight.w700, color: foreground),
        subtitleTextStyle: TextStyle(fontFamily: fontFamily, fontSize: 12 * scale, color: muted),
      ),
      chipTheme: base.chipTheme.copyWith(
        labelStyle: TextStyle(fontFamily: fontFamily, fontSize: 12 * scale, fontWeight: FontWeight.w600, color: foreground),
      ),
      navigationBarTheme: base.navigationBarTheme.copyWith(
        backgroundColor: surface.withValues(alpha: 0.97),
        indicatorColor: accent.withValues(alpha: isDark ? 0.22 : 0.14),
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(size: 23, color: states.contains(WidgetState.selected) ? accent : muted),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => TextStyle(
            fontFamily: fontFamily,
            fontSize: 11,
            fontWeight: states.contains(WidgetState.selected) ? FontWeight.w800 : FontWeight.w600,
            color: states.contains(WidgetState.selected) ? accent : muted,
          ),
        ),
      ),
      navigationRailTheme: base.navigationRailTheme.copyWith(
        selectedIconTheme: IconThemeData(color: accent, size: 23),
        unselectedIconTheme: IconThemeData(color: muted, size: 22),
        selectedLabelTextStyle: TextStyle(color: accent, fontWeight: FontWeight.w800, fontSize: 11),
        unselectedLabelTextStyle: TextStyle(color: muted, fontWeight: FontWeight.w600, fontSize: 11),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: foreground,
          highlightColor: accent.withValues(alpha: 0.14),
          shape: RoundedRectangleBorder(borderRadius: br(12)),
        ),
      ),
      dividerTheme: DividerThemeData(color: border, space: 1, thickness: 1),
      iconTheme: IconThemeData(color: foreground),
      dialogTheme: base.dialogTheme.copyWith(
        backgroundColor: surface,
        shape: RoundedRectangleBorder(borderRadius: br(26)),
        titleTextStyle: TextStyle(fontFamily: fontFamily, fontSize: 18 * scale, fontWeight: FontWeight.w800, color: foreground),
        contentTextStyle: TextStyle(fontFamily: fontFamily, fontSize: 13.5 * scale, height: 1.5, color: foreground),
      ),
      popupMenuTheme: base.popupMenuTheme.copyWith(
        color: isDark ? _darkSurfaceHigh : surface,
        shape: RoundedRectangleBorder(borderRadius: br(18), side: BorderSide(color: border)),
        textStyle: TextStyle(fontFamily: fontFamily, fontSize: 13, fontWeight: FontWeight.w600, color: foreground),
      ),
      bottomSheetTheme: base.bottomSheetTheme,
      snackBarTheme: base.snackBarTheme.copyWith(
        contentTextStyle: TextStyle(fontFamily: fontFamily, fontSize: 13 * scale, color: Colors.white),
      ),
      textTheme: base.textTheme.apply(fontFamily: fontFamily, bodyColor: foreground, displayColor: foreground).copyWith(
            displayLarge: base.textTheme.displayLarge?.copyWith(fontSize: 36 * scale, color: foreground),
            displayMedium: base.textTheme.displayMedium?.copyWith(fontSize: 28 * scale, color: foreground),
            displaySmall: base.textTheme.displaySmall?.copyWith(fontSize: 24 * scale, color: foreground),
            headlineMedium: base.textTheme.headlineMedium?.copyWith(fontSize: 22 * scale, color: foreground),
            titleLarge: base.textTheme.titleLarge?.copyWith(fontSize: 21 * scale, color: foreground),
            titleMedium: base.textTheme.titleMedium?.copyWith(fontSize: 16.5 * scale, color: foreground),
            titleSmall: base.textTheme.titleSmall?.copyWith(fontSize: 14.5 * scale, color: foreground),
            bodyLarge: base.textTheme.bodyLarge?.copyWith(fontSize: 15.5 * scale, color: foreground),
            bodyMedium: base.textTheme.bodyMedium?.copyWith(fontSize: 13.5 * scale, color: foreground),
            bodySmall: base.textTheme.bodySmall?.copyWith(fontSize: 11.5 * scale, color: muted),
            labelLarge: base.textTheme.labelLarge?.copyWith(fontSize: 13.5 * scale, color: foreground),
          ),
    );
  }
}
