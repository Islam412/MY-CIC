import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/animations.dart';
import '../core/appearance_controller.dart';
import '../core/config.dart';
import '../core/locale_controller.dart';
import '../core/theme.dart';
import '../routing/router.dart';

class CanadianInstituteApp extends ConsumerWidget {
  const CanadianInstituteApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    final locale = ref.watch(localeProvider);
    final isArabic = locale.languageCode == 'ar';
    final background = ref.watch(backgroundProvider);
    final dark = ref.watch(darkModeProvider);
    final scale = ref.watch(fontScaleProvider);
    final accent = ref.watch(accentColorProvider);
    return MaterialApp.router(
      title: AppConfig.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.themed(background: background, dark: dark, scale: scale, accent: accent),
      routerConfig: router,
      locale: locale,
      supportedLocales: const [Locale('ar'), Locale('en')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      builder: (context, child) {
        final media = MediaQuery.of(context);
        return Directionality(
          textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
          child: MediaQuery(
            data: media.copyWith(textScaler: media.textScaler.clamp(minScaleFactor: scale * 0.9, maxScaleFactor: scale * 1.15)),
            child: AnimatedContainer(
              duration: AppMotion.slow,
              curve: AppMotion.curve,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: AppTheme.gradientFor(background, dark),
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                ),
              ),
              child: child ?? const SizedBox.shrink(),
            ),
          ),
        );
      },
    );
  }
}
