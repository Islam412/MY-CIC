import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:canadian_institute_app/core/appearance_controller.dart';
import 'package:canadian_institute_app/core/locale_controller.dart';
import 'package:canadian_institute_app/core/sound_controller.dart';
import 'package:canadian_institute_app/core/theme.dart';
import 'package:canadian_institute_app/core/translations.dart';
import 'package:canadian_institute_app/ui/common/widgets.dart';
import 'package:canadian_institute_app/ui/settings/appearance_page.dart';
import 'package:canadian_institute_app/ui/settings/developer_page.dart';

void main() {
  tearDown(() {
    appLocale.value = const Locale('ar');
  });

  test('locale controller switches between Arabic and English and updates tx', () {
    appLocale.value = const Locale('ar');
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final ctrl = container.read(localeProvider.notifier);
    expect(container.read(localeProvider).languageCode, 'ar');

    ctrl.setLocale(const Locale('en'));
    expect(container.read(localeProvider).languageCode, 'en');
    expect(appLocale.value.languageCode, 'en');
    expect(tx('إضافة مستخدم جديد'), 'Add a new user');
    expect(tx('البريد الإلكتروني'), 'Email');
    expect(tx('مهندس اسلام حمدى'), 'Eng. Islam Hamdy');
    expect(tx('3 صلاحية'), '3 permissions');
    expect(tx('5 جدول/وحدة'), '5 tables/modules');
    expect(tx('2 جدول/وحدة محددة'), '2 tables/modules selected');
    expect(tx('120 ج.م'), '120 EGP');
    expect(tx('15 دقيقة'), '15 min');
    expect(tx('4 طالب'), '4 students');
    expect(tx('تم نسخ'), 'Copied');
    expect(tx('الهاتف'), 'Phone');
    expect(tx('تم تحديث صلاحيات أحمد (2 صلاحية · 3 جدول/وحدة)'), 'Updated permissions for أحمد (2 permissions · 3 tables/modules)');

    ctrl.toggle();
    expect(container.read(localeProvider).languageCode, 'ar');
    expect(appLocale.value.languageCode, 'ar');
    expect(tx('إضافة مستخدم جديد'), 'إضافة مستخدم جديد');
  });

  test('translations cover the new developer and appearance strings', () {
    appLocale.value = const Locale('en');
    expect(tx('عن المطور'), 'About the developer');
    expect(tx('وسائل التواصل'), 'Contact & social');
    expect(tx('دعم التطبيق'), 'App info');
    expect(tx('المظهر واللغة'), 'Appearance & language');
    expect(tx('اختر لغة واجهة التطبيق'), 'Choose the app language');
    expect(tx('اللغة'), 'Language');
    expect(tx('العربية'), 'Arabic');
    expect(tx('الدعم والتواصل'), 'Support and communication');
    expect(tx('الجداول والوحدات'), 'Tables & modules');
    expect(tx('المساعد الذكي كي'), 'Ki AI Assistant');
    expect(tx('\nسجل'), '\nRecord');
    expect(tx('عزيزي {{name}}،\n\nنذكركم بأن موعد سداد الرسوم هو {{date}}. يمكن الدفع مباشرة من داخل التطبيق.\n\nالفريق المالي'), contains('tuition is due'));
  });

  testWidgets('AppTextField translates labels and hints', (tester) async {
    appLocale.value = const Locale('en');
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: AppTextField(label: 'البريد الإلكتروني', hint: 'أدخل اسم المستخدم', controller: controller),
      ),
    ));
    await tester.pump();
    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Enter the user name'), findsOneWidget);
  });

  testWidgets('developer page shows photo, name and contact links in both languages', (tester) async {
    tester.view.physicalSize = const Size(1200, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    appLocale.value = const Locale('ar');
    await tester.pumpWidget(ProviderScope(
      child: MaterialApp(
        theme: AppTheme.light(),
        home: const Scaffold(body: DeveloperPage()),
      ),
    ));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('مهندس اسلام حمدى'), findsOneWidget);
    expect(find.text(DeveloperPage.phone), findsOneWidget);
    expect(find.text(DeveloperPage.email), findsOneWidget);
    expect(find.text('GitHub'), findsWidgets);
    expect(find.text('LinkedIn'), findsOneWidget);
    expect(find.text('Facebook'), findsOneWidget);
    expect(find.text('Instagram'), findsOneWidget);
    expect(find.textContaining('Full Stack Developer'), findsOneWidget);
    expect(find.byType(Image), findsWidgets);
    expect(DeveloperPage.portfolio, contains('islam-portfolio'));
    expect(DeveloperPage.github, contains('Islam412'));
    expect(DeveloperPage.linkedin, contains('islam-hamdy'));
    expect(DeveloperPage.instagram, contains('islam_hamdy412'));
    expect(DeveloperPage.whatsapp, contains('201127782279'));

    appLocale.value = const Locale('en');
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Eng. Islam Hamdy'), findsOneWidget);
    expect(find.text('About the developer'), findsOneWidget);
    expect(find.text('Contact & social'), findsOneWidget);
  });

  testWidgets('appearance page switches language and dark mode from UI', (tester) async {
    tester.view.physicalSize = const Size(1200, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    appLocale.value = const Locale('ar');
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: AppTheme.light(),
        home: const Scaffold(body: AppearancePage()),
      ),
    ));
    await tester.pumpAndSettle();
    expect(container.read(darkModeProvider), isFalse);
    expect(container.read(localeProvider).languageCode, 'ar');

    await tester.tap(find.byKey(const Key('dark-mode-switch')));
    await tester.pumpAndSettle();
    expect(container.read(darkModeProvider), isTrue);

    final englishChip = find.widgetWithText(ChoiceChip, 'English');
    await tester.ensureVisible(englishChip);
    await tester.tap(englishChip);
    await tester.pumpAndSettle();
    expect(container.read(localeProvider).languageCode, 'en');
    expect(appLocale.value.languageCode, 'en');
    expect(find.text('Language'), findsOneWidget);
    expect(find.text('Dark mode'), findsOneWidget);
  });

  test('theme applies custom font family and card radius', () {
    final theme = AppTheme.themed(
      background: AppBackground.aurora,
      dark: false,
      scale: 1.0,
      accent: const Color(0xFFD81B60),
      fontFamily: 'Almarai',
      cardRadius: 14,
    );
    expect(theme.textTheme.bodyMedium?.fontFamily, 'Almarai');
    final shape = theme.cardTheme.shape! as RoundedRectangleBorder;
    expect(shape.borderRadius, BorderRadius.circular(14));
  });

  testWidgets('appearance page customizes font, cards, accent color and notification tone', (tester) async {
    tester.view.physicalSize = const Size(1200, 3800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    appLocale.value = const Locale('ar');
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: AppTheme.light(),
        home: const Scaffold(body: AppearancePage()),
      ),
    ));
    await tester.pumpAndSettle();

    final almarai = find.text('خط المراعي');
    await tester.ensureVisible(almarai);
    await tester.tap(almarai);
    await tester.pumpAndSettle();
    expect(container.read(fontFamilyProvider), 'almarai');

    final sharp = find.text('حاد');
    await tester.ensureVisible(sharp);
    await tester.tap(sharp);
    await tester.pumpAndSettle();
    expect(container.read(cardRadiusProvider), 14);

    final rose = find.text('وردي');
    await tester.ensureVisible(rose);
    await tester.tap(rose);
    await tester.pumpAndSettle();
    expect(container.read(accentColorProvider).toARGB32(), const Color(0xFFD81B60).toARGB32());

    final customButton = find.text('لون مخصص').first;
    await tester.ensureVisible(customButton);
    await tester.tap(customButton);
    await tester.pumpAndSettle();
    expect(find.text('درجة اللون'), findsOneWidget);
    expect(find.text('التشبع'), findsOneWidget);
    expect(find.text('السطوع'), findsOneWidget);
    await tester.tap(find.text('تطبيق'));
    await tester.pumpAndSettle();
    expect(find.text('درجة اللون'), findsNothing);
    expect(container.read(accentColorProvider).toARGB32(), const Color(0xFFD81B60).toARGB32());

    final softTone = find.descendant(
      of: find.byKey(const Key('notification-sound-picker')),
      matching: find.text('نغمة ناعمة'),
    );
    await tester.ensureVisible(softTone);
    await tester.tap(softTone);
    await tester.pumpAndSettle();
    expect(container.read(notificationSoundProvider), 'tone_soft');
    expect(soundOptions.length, greaterThanOrEqualTo(7));
    expect(soundOptions.keys, containsAll(['tone_chime', 'tone_soft', 'tone_bright', 'tone_pulse', 'tone_alert', 'tone_calm', 'tone_bell']));
  });
}
