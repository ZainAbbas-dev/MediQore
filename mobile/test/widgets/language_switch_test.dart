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
            body: ListView(children: [Card(child: LanguageSettingTile(settings: settings))]),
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

  testWidgets('switches immediately, keeps English on the left and saves the choice', (tester) async {
    smallPhone(tester);
    await pumpRow(tester);
    final english = find.text('English');
    final urdu = find.text('اردو');

    void checkSelection(Locale locale) {
      expect(tester.getCenter(english).dx, lessThan(tester.getCenter(urdu).dx));
      expect(tester.widget<SegmentedButton<Locale>>(find.byType(SegmentedButton<Locale>)).selected, {locale});
      expect(find.byIcon(Icons.check), findsOneWidget);
      expect(
        Directionality.of(tester.element(find.byType(LanguageSettingTile))),
        locale == AppSettings.urdu ? TextDirection.rtl : TextDirection.ltr,
      );
      final reopened = AppSettings(store: store);
      expect(reopened.locale, locale);
      reopened.dispose();
    }

    checkSelection(AppSettings.urdu);
    await tester.tap(english);
    await tester.pumpAndSettle();
    checkSelection(AppSettings.english);
    await tester.tap(urdu);
    await tester.pumpAndSettle();
    checkSelection(AppSettings.urdu);
    expect(tester.takeException(), isNull);
  });
}
