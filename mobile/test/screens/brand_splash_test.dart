// The opening of the app: the name is written under the logo, then the app shows.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mediqore/app.dart';
import 'package:mediqore/app_services.dart';
import 'package:mediqore/screens/activation_screen.dart';
import 'package:mediqore/screens/brand_splash.dart';
import 'package:mediqore/settings/app_settings.dart';

import '../helpers.dart';
import '../support/fake_sync_server.dart';

void main() {
  late AppServices services;
  final splash = find.byKey(const ValueKey('brand-splash'));

  setUp(() => services = testServices(FakeSyncServer()));
  tearDown(() => services.dispose());

  double opacityOf(WidgetTester tester, String letter) => tester
      .widget<Opacity>(find.ancestor(of: find.descendant(of: splash, matching: find.text(letter)), matching: find.byType(Opacity)).first)
      .opacity;

  for (final locale in [AppSettings.urdu, AppSettings.english]) {
    testWidgets('writes MediQore under the logo, then opens the app (${locale.languageCode}, small phone)', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 640);
      addTearDown(tester.view.reset);
      await services.settings.setLocale(locale);
      await tester.pumpWidget(MediQoreApp(services: services, splash: true));
      await tester.pump();

      expect(splash, findsOneWidget);
      expect(opacityOf(tester, 'M'), 0);

      // Part of the way: the first letter is written, the last is not.
      await tester.pump(const Duration(milliseconds: 700));
      expect(opacityOf(tester, 'M'), 1);
      expect(opacityOf(tester, 'Q'), lessThan(1));

      await tester.pump(const Duration(milliseconds: 1100));
      for (final letter in 'MediQor'.split('')) {
        expect(opacityOf(tester, letter), 1, reason: letter);
      }
      // Left to right in both languages, under the logo and inside the screen.
      final first = tester.getRect(find.descendant(of: splash, matching: find.text('M')));
      final last = tester.getRect(find.descendant(of: splash, matching: find.text('r')));
      expect(first.left, lessThan(last.left));
      expect(first.left, greaterThan(0));
      expect(last.right, lessThan(320));
      expect(first.top, greaterThan(320 + 82));
      expect(tester.takeException(), isNull);

      await tester.pumpAndSettle();
      expect(splash, findsNothing);
      expect(find.byType(ActivationScreen), findsOneWidget);
    });
  }

  testWidgets('a tap opens the app at once', (tester) async {
    await tester.pumpWidget(MediQoreApp(services: services, splash: true));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(splash);
    await tester.pump();
    expect(splash, findsNothing);
    await tester.pumpAndSettle();
  });

  testWidgets('with "Remove animations" on, the finished name shows briefly without moving', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await tester.pumpWidget(MediQoreApp(services: services, splash: true));
    await tester.pump();
    expect(opacityOf(tester, 'M'), 1);
    expect(opacityOf(tester, 'r'), 1);
    await tester.pump(const Duration(milliseconds: 950));
    await tester.pump();
    expect(splash, findsNothing);
    await tester.pumpAndSettle();
  });

  testWidgets('changing the language does not play it again', (tester) async {
    await tester.pumpWidget(MediQoreApp(services: services, splash: true));
    await tester.pumpAndSettle();
    await services.settings.setLocale(AppSettings.english);
    await tester.pumpAndSettle();
    expect(find.byType(BrandSplash), findsOneWidget);
    expect(splash, findsNothing);
  });
}
