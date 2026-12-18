import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/animations.dart';
import '../core/appearance_controller.dart';
import '../core/config.dart';
import '../core/locale_controller.dart';
import '../core/system_tables.dart';
import '../core/theme.dart';
import '../routing/router.dart';
import '../services/notification_service.dart';
import '../state/app_controller.dart';

class CanadianInstituteApp extends ConsumerStatefulWidget {
  const CanadianInstituteApp({super.key});

  @override
  ConsumerState<CanadianInstituteApp> createState() => _CanadianInstituteAppState();
}

class _CanadianInstituteAppState extends ConsumerState<CanadianInstituteApp> {
  @override
  void initState() {
    super.initState();
    NotificationService.instance.attachRouteHandler(_openNotificationRoute);
  }

  void _openNotificationRoute(String route) {
    if (!mounted || route.trim().isEmpty) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final user = ref.read(appProvider).currentUser;
      if (user == null) return;
      final target = Tables.canOpen(user, route) ? route : '/notifications';
      ref.read(routerProvider).go(target);
    });
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(routerProvider);
    final locale = ref.watch(localeProvider);
    final isArabic = locale.languageCode == 'ar';
    final background = ref.watch(backgroundProvider);
    final dark = ref.watch(darkModeProvider);
    final scale = ref.watch(fontScaleProvider);
    final accent = ref.watch(accentColorProvider);
    final fontId = ref.watch(fontFamilyProvider);
    final radius = ref.watch(cardRadiusProvider);
    final fontFamily = fontFamilyOptions.firstWhere((option) => option.id == fontId, orElse: () => fontFamilyOptions.first).family;
    return MaterialApp.router(
      title: AppConfig.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.themed(background: background, dark: dark, scale: scale, accent: accent, fontFamily: fontFamily, cardRadius: radius),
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
