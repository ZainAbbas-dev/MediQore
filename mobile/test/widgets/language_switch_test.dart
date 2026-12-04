import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mediqore/l10n/app_localizations.dart';
import 'package:mediqore/settings/app_settings.dart';
import 'package:mediqore/theme/app_theme.dart';
import 'package:mediqore/widgets/language_switch.dart';

void main() {
  late MemorySettingsStore store;
  late AppSettings settings;

  setUp(() {
    store = MemorySettingsStore();
    settings = AppSettings(store: store);
  });

  /// The settings row in an app that follows [settings], as `MediQoreApp` does.
  Future<void> pumpRow(WidgetTester tester) async {
    await tester.pumpWidget(
      ListenableBuilder(
        listenable: settings,
        builder: (context, _) => MaterialApp(
          theme: AppTheme.light(urdu: settings.isUrdu),
          locale: settings.locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: Scaffold(
            body: ListView(children: [Card(child: LanguageDropdown(settings: settings))]),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  void smallPhone(WidgetTester tester) {
    tester.view.physicalSize = const Size(640, 1280);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
  }

  testWidgets('shows an anchored menu, applies the selection immediately and saves it', (tester) async {
    smallPhone(tester);
    await pumpRow(tester);

    final dropdown = find.byType(LanguageDropdown);
    final trigger = find.descendant(of: dropdown, matching: find.byType(TextButton));
    Finder option(String label) => find.widgetWithText(MenuItemButton, label);

    void checkCurrent(Locale locale, String label) {
      expect(find.descendant(of: trigger, matching: find.text(label)), findsOneWidget);
      expect(find.byType(MenuItemButton), findsNothing);
      expect(
        Directionality.of(tester.element(dropdown)),
        locale == AppSettings.urdu ? TextDirection.rtl : TextDirection.ltr,
      );
      final reopened = AppSettings(store: store);
      expect(reopened.locale, locale);
      reopened.dispose();
    }

    Future<void> openMenu(String current) async {
      final triggerBottom = tester.getBottomLeft(trigger).dy;
      await tester.tap(trigger);
      await tester.pumpAndSettle();
      expect(option('English'), findsOneWidget);
      expect(option('اردو'), findsOneWidget);
      expect(find.descendant(of: option(current), matching: find.byIcon(Icons.check)), findsOneWidget);
      expect(tester.getTopLeft(option('English')).dy, greaterThanOrEqualTo(triggerBottom));
    }

    checkCurrent(AppSettings.urdu, 'اردو');
    await openMenu('اردو');
    await tester.tapAt(const Offset(10, 380));
    await tester.pumpAndSettle();
    checkCurrent(AppSettings.urdu, 'اردو');

    await openMenu('اردو');
    await tester.tap(option('English'));
    await tester.pumpAndSettle();
    checkCurrent(AppSettings.english, 'English');

    await openMenu('English');
    await tester.tap(option('اردو'));
    await tester.pumpAndSettle();
    checkCurrent(AppSettings.urdu, 'اردو');
    expect(tester.takeException(), isNull);
  });
}
