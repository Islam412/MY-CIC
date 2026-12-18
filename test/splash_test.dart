import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:canadian_institute_app/ui/splash/splash_page.dart';

void main() {
  testWidgets('splash shows the CIC emblem and animates cleanly on a small phone', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const ProviderScope(child: MaterialApp(home: SplashPage())));
    await tester.pump(const Duration(milliseconds: 120));
    expect(find.byKey(const Key('splash-logo')), findsOneWidget);
    expect(find.byKey(const Key('splash-title')), findsOneWidget);
    expect(find.text('My CIC'), findsOneWidget);
    expect(find.text('CANADIAN INTERNATIONAL COLLEGE'), findsOneWidget);
    expect(find.text('THE FUTURE IS YOURS'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.pump(const Duration(milliseconds: 900));
    await tester.pump(const Duration(milliseconds: 1400));
    expect(tester.takeException(), isNull);

    // Dispose before the navigation timer fires; this also verifies safe cleanup.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 4));
  });
}
