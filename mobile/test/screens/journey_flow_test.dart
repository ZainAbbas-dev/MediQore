import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mediqore/app.dart';
import 'package:mediqore/app_services.dart';
import 'package:mediqore/data/field_record_store.dart';
import 'package:mediqore/l10n/app_localizations.dart';
import 'package:mediqore/screens/journey_screen.dart';
import 'package:mediqore/screens/outcome_screen.dart';
import 'package:mediqore/screens/patient_file_screen.dart';
import 'package:mediqore/screens/report_scan_screen.dart';
import 'package:mediqore/settings/app_settings.dart';
import 'package:mediqore/widgets/trend_chart.dart';

import '../helpers.dart';
import '../support/emergency_visit.dart';
import '../support/fake_report_scanner.dart';
import '../support/fake_sync_server.dart';

/// Module 6 in the whole app, offline unless said: the journey (SRS FR6.1 to
/// FR6.7), the report scan (FR7.1 to FR7.7), the outcome (FR15.3 to FR15.5) and
/// the missed-visit notice (FR1.6). All records are synthetic.
void main() {
  late FakeSyncServer server;
  late FakeReportScanner scanner;
  late AppServices services;
  late AppLocalizations l10n;

  setUp(() {
    server = FakeSyncServer();
    scanner = FakeReportScanner();
    services = testServices(server, null, null, null, null, null, null, null, null, scanner);
  });
  tearDown(() => services.dispose());

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 4; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 40)));
      await tester.pump(const Duration(milliseconds: 600));
    }
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder.first);
    await tester.pumpAndSettle();
    await tester.runAsync(() => tester.tap(finder.first));
    await settle(tester);
  }

  // The app on Home with a woman in her seventh month and three visits with a rising pressure.
  Future<void> pumpApp(WidgetTester tester, {Locale locale = AppSettings.english, Size size = const Size(420, 3200), bool visits = true}) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    l10n = lookupAppLocalizations(locale);
    await tester.runAsync(() async {
      await services.settings.setLocale(locale);
      await activateApp(services, server);
      await services.autoSync.run();
      final pregnancyId = await registerWoman(services);
      for (final (systolic, diastolic) in [if (visits) ...[(118, 76), (124, 80), (132, 84)]]) {
        await saveVisit(services, pregnancyId, systolic: systolic, diastolic: diastolic);
      }
      await services.updateJourneys();
    });
    await tester.pumpWidget(MediQoreApp(services: services));
    await settle(tester);
  }

  Future<void> openJourney(WidgetTester tester) async {
    await tap(tester, find.textContaining('Synthetic Woman'));
    expect(find.byType(PatientFileScreen), findsOneWidget);
    await tap(tester, find.text(l10n.journeyButton));
    expect(find.byType(JourneyScreen), findsOneWidget);
  }

  Future<List<Map<String, dynamic>>> records(WidgetTester tester, String table) async => (await tester.runAsync(
    () async => [for (final r in await services.db.fieldRecords.journey(table, areaId: 'area-1')) r.data],
  ))!;

  testWidgets('the journey shows the contacts, the rising trend, a TT dose and the supplement score (FE-1, FE-3)', (tester) async {
    await pumpApp(tester);
    server.offline = true;
    await openJourney(tester);
    expect(find.text(l10n.ancUpcoming), findsWidgets);
    expect(find.text(l10n.ancNext), findsOneWidget);
    expect(find.byType(TrendChart), findsOneWidget);
    expect(find.text(l10n.trendRising(l10n.visitBloodPressure)), findsOneWidget);
    expect(find.text(l10n.riskRulesPending(clinicalRules.version)), findsWidgets);

    await tap(tester, find.text(l10n.ttRecordButton(1)));
    await tap(tester, find.text('OK'));
    expect(find.text(l10n.ttGiven), findsOneWidget);
    expect(find.textContaining(l10n.ttDose(2)), findsWidgets);

    await tap(tester, find.text(l10n.answerYes).first);
    await tap(tester, find.text(l10n.answerNo).last);
    await tap(tester, find.text(l10n.supplementSave));
    expect(find.text(l10n.supplementAskAgain), findsOneWidget);
    expect(find.text('100%'), findsWidgets);
    expect(find.text('0%'), findsWidgets);

    await tap(tester, find.text(l10n.fieldWeight));
    expect(find.text(l10n.trendTooFew), findsOneWidget);

    await tap(tester, find.text(l10n.progressReportButton));
    expect(find.text(l10n.progressReportNeedsNetwork), findsOneWidget);
    expect(scanner.shared, isEmpty);
  });

  testWidgets('with a network the PDF report is made after a sync and shared (FE-3)', (tester) async {
    await pumpApp(tester);
    await openJourney(tester);
    await tap(tester, find.text(l10n.progressReportButton));
    expect(scanner.shared.single.$2, endsWith('.pdf'));
    final report = server.requests.indexWhere((r) => r.endsWith('/progress-report'));
    expect(report, greaterThan(server.requests.lastIndexOf('POST /sync/push')));
  });

  testWidgets('a printed report fills the form; the uncertain value must be confirmed before saving (FE-2)', (tester) async {
    await pumpApp(tester);
    await openJourney(tester);
    final now = DateTime.now();
    scanner.rows = [
      ...printed(['Report Date: ${now.day}-${now.month}-${now.year}', 'Haemoglobin 9.8 g/dL', 'Weight 61 kg']),
      ...printed(['BP 128/84 mmHg'], confidence: 0.4),
    ];
    await tap(tester, find.text(l10n.reportScanButton));
    await tap(tester, find.text(l10n.scanGallery));
    expect(find.text('9.8'), findsOneWidget);
    expect(find.text('61'), findsOneWidget);
    expect(find.text('128'), findsOneWidget);
    expect(find.text(l10n.scanSure), findsNWidgets(3), reason: 'the date, the haemoglobin and the weight');
    expect(find.textContaining(l10n.anaemiaLevelModerate), findsOneWidget);
    expect(find.text(l10n.scanImageEncrypted), findsOneWidget);

    await tap(tester, find.text(l10n.scanSave));
    expect(find.text(l10n.scanConfirmFirst), findsOneWidget);
    expect(await records(tester, FieldRecordStore.healthDocuments), isEmpty);
    await tap(tester, find.text(l10n.scanConfirmValue));
    await tap(tester, find.text(l10n.scanSave));

    expect(find.byType(ReportScanScreen), findsNothing);
    final saved = (await records(tester, FieldRecordStore.healthDocuments)).single;
    expect(saved['confidence'], {
      'measuredOn': 'high', 'haemoglobinGDl': 'high', 'weightKg': 'high',
      'systolicBpMmhg': 'uncertain', 'diastolicBpMmhg': 'uncertain',
    });
    expect(find.textContaining(l10n.anaemiaLevelModerate), findsOneWidget, reason: 'the flag shows on the journey');
  });

  testWidgets('a report that cannot be read, or no camera, leads to typing; unusual values are asked about (FE-2, LI-9)', (tester) async {
    await pumpApp(tester);
    await openJourney(tester);
    await tap(tester, find.text(l10n.reportScanButton));
    await tap(tester, find.text(l10n.scanCamera));
    expect(find.text(l10n.scanNoCamera), findsOneWidget);
    scanner.readingFails = true;
    await tap(tester, find.text(l10n.scanGallery));
    expect(find.text(l10n.scanNothingFound), findsOneWidget);

    await tap(tester, find.text(l10n.scanSave));
    expect(find.text(l10n.scanDateMissing), findsOneWidget);
    await tap(tester, find.text(l10n.referralPickDate));
    await tap(tester, find.text('OK'));
    await tester.enterText(find.descendant(of: find.byKey(const ValueKey('haemoglobinGDl')), matching: find.byType(TextFormField)), '30');
    await tap(tester, find.text(l10n.scanSave));
    expect(find.text(l10n.visitErrorNotPossible('1', '25')), findsOneWidget);
    await tester.enterText(find.descendant(of: find.byKey(const ValueKey('haemoglobinGDl')), matching: find.byType(TextFormField)), '19');
    await tap(tester, find.text(l10n.scanSave));
    expect(find.text(l10n.rangeCheckTitle), findsOneWidget);
    await tap(tester, find.text(l10n.rangeCheckConfirm));
    final saved = (await records(tester, FieldRecordStore.healthDocuments)).single;
    expect(saved['confidence'], {'measuredOn': 'typed', 'haemoglobinGDl': 'typed'});
  });

  testWidgets('a live birth makes a child record and closes the file; the child can be marked as deceased (FE-4)', (tester) async {
    await pumpApp(tester);
    await openJourney(tester);
    await tap(tester, find.text(l10n.outcomeButton));
    await tap(tester, find.text(l10n.outcomeSave));
    expect(find.text(l10n.outcomeMissing), findsOneWidget);
    await tap(tester, find.text(l10n.outcomeLiveBirth));
    await tap(tester, find.text(l10n.referralPickDate));
    await tap(tester, find.text('OK'));
    await tap(tester, find.text(l10n.outcomePlaceFacility));
    await tap(tester, find.text(l10n.polioFemale));
    await tap(tester, find.text(l10n.outcomeSave));
    expect(find.text(l10n.outcomeConfirmTitle), findsOneWidget);
    await tap(tester, find.descendant(of: find.byType(AlertDialog), matching: find.text(l10n.outcomeSave)));

    expect(find.byType(OutcomeScreen), findsNothing);
    expect(find.text(l10n.outcomeSection), findsOneWidget);
    expect(find.text(l10n.outcomeButton), findsNothing);
    expect(find.text(l10n.reportScanButton), findsNothing);
    final [child] = await records(tester, FieldRecordStore.children);
    expect((child['name'], child['source']), ('Baby of Synthetic Woman', 'outcome'));

    await tap(tester, find.text(l10n.childDeathButton));
    await tap(tester, find.text('OK'));
    await tap(tester, find.descendant(of: find.byType(AlertDialog), matching: find.text(l10n.childDeathButton)));
    expect(find.text(l10n.childDeceased), findsOneWidget);
  });

  testWidgets('a loss is a stillbirth from 28 weeks and makes no child record (FE-4)', (tester) async {
    await pumpApp(tester);
    await openJourney(tester);
    await tap(tester, find.text(l10n.outcomeButton));
    await tap(tester, find.text(l10n.outcomeLoss));
    await tap(tester, find.text(l10n.referralPickDate));
    await tap(tester, find.text('OK'));
    expect(find.text(l10n.outcomeLossRule(28)), findsOneWidget);
    await tap(tester, find.text(l10n.outcomePlaceHome));
    await tap(tester, find.text(l10n.outcomeSave));
    await tap(tester, find.descendant(of: find.byType(AlertDialog), matching: find.text(l10n.outcomeSave)));
    expect(await records(tester, FieldRecordStore.children), isEmpty);
    final saved = (await records(tester, FieldRecordStore.outcomes)).single;
    expect(saved['outcomeType'], (saved['gestationalAgeWeeks'] as int) >= 28 ? 'stillbirth' : 'miscarriage');
  });

  testWidgets('Home warns about a missed contact and opens the list and the file (SRS FR1.6)', (tester) async {
    await pumpApp(tester, visits: false);
    expect(find.text(l10n.ancMissedHome(1)), findsNothing);
    await tester.runAsync(() async {
      await services.autoSync.run();
      final [first, ...] = await services.db.fieldRecords.journey(FieldRecordStore.ancContacts, areaId: 'area-1');
      await services.db.fieldRecords.edit(FieldRecordStore.ancContacts, first.id,
          {...first.data, 'dueOn': '2026-01-01', 'completedVisitId': null});
      await services.autoSync.run();
    });
    await settle(tester);
    await tap(tester, find.text(l10n.ancMissedHome(1)));
    expect(find.text(l10n.ancMissedTitle), findsOneWidget);
    await tap(tester, find.text('Synthetic Woman').last);
    expect(find.byType(PatientFileScreen), findsOneWidget);
  });

  for (final locale in [AppSettings.urdu, AppSettings.english]) {
    testWidgets('every Module 6 screen fits a small phone in ${locale.languageCode}', (tester) async {
      await pumpApp(tester, locale: locale, size: const Size(320, 568));
      Future<void> scrollThrough() async {
        for (var i = 0; i < 14; i++) {
          await tester.drag(find.byType(Scrollable).last, const Offset(0, -400), warnIfMissed: false);
          await tester.pump(const Duration(milliseconds: 200));
        }
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }

      final navigator = tester.state<NavigatorState>(find.byType(Navigator).first);
      final (woman, pregnancy) = (await tester.runAsync(() async {
        final woman = (await services.patients.list()).single.woman;
        return (woman, (await services.patients.file(woman.id))!.pregnancy!);
      }))!;
      final edd = DateTime.now().add(const Duration(days: 30));
      scanner.rows = printed(['Haemoglobin 6.1', 'Glucose 140 mg/dL', 'Weight 61 kg'], confidence: 0.5);
      for (final screen in [
        JourneyScreen(services: services, womanId: woman.id, pregnancyId: pregnancy.id),
        ReportScanScreen(services: services, pregnancy: pregnancy, title: woman.name, rules: clinicalRules),
        OutcomeScreen(services: services, woman: woman, pregnancy: pregnancy, rules: clinicalRules, edd: edd),
      ]) {
        navigator.push(MaterialPageRoute<void>(builder: (_) => screen));
        await settle(tester);
        if (screen is ReportScanScreen) await tap(tester, find.text(l10n.scanGallery));
        if (screen is OutcomeScreen) {
          await tap(tester, find.text(l10n.outcomeLiveBirth));
          await tap(tester, find.text(l10n.outcomeAddBaby));
        }
        await scrollThrough();
        navigator.pop();
        await settle(tester);
      }
    });
  }
}
