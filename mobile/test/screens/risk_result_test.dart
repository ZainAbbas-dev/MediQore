import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mediqore/app_services.dart';
import 'package:mediqore/data/patient_repository.dart';
import 'package:mediqore/data/risk_repository.dart';
import 'package:mediqore/data/visit_repository.dart';
import 'package:mediqore/l10n/app_localizations.dart';
import 'package:mediqore/risk/risk_model.dart';
import 'package:mediqore/screens/risk_result_screen.dart';
import 'package:mediqore/settings/app_settings.dart';
import 'package:mediqore/theme/app_theme.dart';
import 'package:mediqore/widgets/emergency_call_button.dart';
import 'package:mediqore/widgets/risk_chip.dart';

import '../helpers.dart';
import '../support/fake_sync_server.dart';
import '../support/risk_models.dart';

/// Module 4 on the phone, offline: the stored result and its screen (SRS FR4.1 to FR4.8).
void main() {
  late FakeSyncServer server;
  late FakeRunner model;
  late AppServices services;
  late String pregnancyId;

  const low = [0.9, 0.08, 0.02], mid = [0.1, 0.8, 0.1], high = [0.02, 0.08, 0.9];

  setUp(() {
    server = FakeSyncServer();
    model = FakeRunner();
    services = testServices(server, null, null, null, null, null, null, model);
  });
  tearDown(() => services.dispose());

  Future<void> register({int cSections = 1}) async {
    await activateApp(services, server);
    final woman = await services.patients.register(
      RegistrationInput(
        name: 'Synthetic Woman',
        age: 26,
        pregnancyMonth: 7,
        village: 'Test village',
        previousPregnancies: 2,
        previousCSections: cSections,
      ),
      by: services.session.user!,
    );
    pregnancyId = (await services.patients.file(woman.id))!.pregnancy!.id;
  }

  // Assesses and saves a visit as the form does.
  Future<String> record(
    List<double> probabilities, {
    int systolic = 124,
    int? pulse = 80,
    bool bleeding = false,
    bool swelling = false,
    String anaemia = 'none',
  }) async {
    model.probabilities = probabilities;
    final input = VisitInput(
      pregnancyId: pregnancyId,
      systolicBpMmhg: systolic,
      diastolicBpMmhg: 82,
      temperatureC: 37,
      pulseBpm: pulse,
      bleeding: bleeding,
      swelling: swelling,
      anaemiaSigns: anaemia,
    );
    final profile = (await services.patients.riskProfile(pregnancyId))!;
    final now = DateTime.now();
    final risk = await services.risk.assess(
      input,
      rules: clinicalRules,
      visitedAt: now,
      ageAtRegistration: profile.age,
      registeredAt: profile.registeredAt,
      history: profile.history,
    );
    return (await services.visits.record(input, by: services.session.user!, visitedAt: now, risk: risk)).id;
  }

  Future<void> show(
    WidgetTester tester,
    String visitId, {
    Locale locale = AppSettings.english,
    Size size = const Size(400, 2400),
    VoidCallback? onRefer,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(urdu: locale == AppSettings.urdu),
        locale: locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: RiskResultScreen(services: services, visitId: visitId, title: 'Synthetic Woman · LHW-1-1-1', onRefer: onRefer),
      ),
    );
    for (var i = 0; i < 4; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
      await tester.pumpAndSettle();
    }
  }

  final en = lookupAppLocalizations(AppSettings.english);

  testWidgets('a model result: level, source, phrase with the reading, flags, notice and versions', (tester) async {
    final id = (await tester.runAsync(() async {
      await register();
      return record(high, pulse: 145, swelling: true, anaemia: 'present');
    }))!;
    await show(tester, id);
    expect(tester.widget<RiskChip>(find.byType(RiskChip)).level, RiskLevel.red);
    final stored = (await tester.runAsync(() => services.session.data!.risks.forVisit(id)))!;
    expect(stored.assessment.explanationKey, startsWith('high.'));
    expect(find.text('Pulse \u2066145\u2069: the model links a high value with high risk.'), findsOneWidget);
    expect(find.textContaining('{'), findsNothing, reason: 'every reading is filled in');
    expect(find.text(en.flagPreviousCSection), findsOneWidget);
    expect(find.text(en.riskFlagAnaemiaPresent), findsOneWidget);
    expect(find.text(en.fieldSwelling), findsOneWidget);
    expect(find.text(en.riskFlagsNote), findsOneWidget);
    expect(find.text(en.riskDecisionNote), findsOneWidget);
    expect(find.textContaining(en.riskFiveInputs), findsOneWidget);
    expect(find.textContaining('pending clinical review'), findsOneWidget);
    // Red from the model alone: refer, but no emergency (M4 FE-4).
    expect(find.text(en.riskReferNotice), findsOneWidget);
    expect(find.text(en.riskEmergencyNotice), findsNothing);
    expect(find.byType(EmergencyCallButton), findsNothing);
    expect(find.text(en.riskReferButton), findsNothing, reason: 'the form comes with M5 FE-1');
  });

  testWidgets('a danger sign is an Emergency, whatever the model says, and names the rule', (tester) async {
    final id = (await tester.runAsync(() async {
      await register();
      return record(low, bleeding: true, systolic: 142);
    }))!;
    await show(tester, id);
    expect(tester.widget<RiskChip>(find.byType(RiskChip)).level, RiskLevel.red);
    expect(find.text(en.riskSourceRule), findsOneWidget);
    expect(find.text(en.ruleVaginalBleeding), findsOneWidget);
    expect(find.text(en.ruleRaisedBp), findsNothing, reason: 'it did not make this an Emergency');
    expect(find.text(en.riskEmergencyNotice), findsOneWidget);
    expect(find.byType(EmergencyCallButton), findsOneWidget);
  });

  testWidgets('without the model the rules decide and the screen says so', (tester) async {
    final id = (await tester.runAsync(() async {
      await register();
      return record(high, pulse: null);
    }))!;
    await show(tester, id);
    expect(find.text(en.riskModelUnavailable), findsOneWidget);
    expect(find.text(en.riskNoDangerSign), findsOneWidget);
    expect(tester.widget<RiskChip>(find.byType(RiskChip)).level, RiskLevel.green);
    expect(find.textContaining(en.riskFiveInputs), findsNothing);
  });

  testWidgets('the trend counts the visits up to this one and warns of a slow rise (M4 FE-3)', (tester) async {
    final (first, second, third) = (await tester.runAsync(() async {
      await register();
      return (await record(low), await record(mid), await record(mid));
    }))!;
    await show(tester, first);
    expect(find.text(en.riskTrendFirst), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await show(tester, second);
    expect(find.text(en.riskTrendIncreasing), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await show(tester, third);
    expect(find.text(en.riskTrendIncreasing), findsOneWidget);
    expect(find.text(en.riskTrendWarning), findsOneWidget);
  });

  testWidgets('the referral button shows on Red only, once there is a form (SRS FR4.8)', (tester) async {
    final (green, red) = (await tester.runAsync(() async {
      await register();
      return (await record(low), await record(high));
    }))!;
    var opened = 0;
    await show(tester, green, onRefer: () => opened++);
    expect(find.text(en.riskReferButton), findsNothing);
    await tester.pumpWidget(const SizedBox());
    await show(tester, red, onRefer: () => opened++);
    await tester.tap(find.text(en.riskReferButton));
    expect(opened, 1);
  });

  for (final locale in [AppSettings.urdu, AppSettings.english]) {
    testWidgets('no overflow on a small phone in ${locale.languageCode}', (tester) async {
      final ids = (await tester.runAsync(() async {
        await register();
        return [await record(low), await record(mid, swelling: true, anaemia: 'severe', systolic: 165), await record(high)];
      }))!;
      for (final id in ids) {
        await show(tester, id, locale: locale, size: const Size(320, 568), onRefer: () {});
        final list = find.byType(Scrollable).first;
        for (var i = 0; i < 12; i++) {
          await tester.drag(list, const Offset(0, -250));
          await tester.pump();
        }
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox());
      }
    });
  }

  test('the visit, its result and its flags go out together, the parents first, and come back on another phone', () async {
    await register();
    await services.autoSync.run();
    await record(mid, swelling: true);
    server.offline = false;
    await services.autoSync.run();
    final sent = server.pushedBatches.last;
    expect([for (final r in sent) r['table']], ['visits', 'risk_assessments', 'risk_flags', 'risk_flags']);
    final data = sent[1]['data'] as Map;
    expect(data['visitId'], sent.first['id']);
    expect(data['modelProbabilities'], {'low': 0.1, 'mid': 0.8, 'high': 0.1});
    expect((data['modelLevel'], data['finalLevel'], data['ruleResult']), ('mid', 'yellow', 'none'));
    expect(data['inputSet'], InputSet.five.id);
    expect((sent[2]['data'] as Map)['riskAssessmentId'], sent[1]['id']);
    expect(await services.db.pendingCount(), 0);
    final [row] = await services.db.select(services.db.riskAssessments).get();
    expect(row.serverSeq, isNotNull);

    // Pulled again from the start, as on a new phone.
    await services.db.delete(services.db.riskFlags).go();
    await services.db.delete(services.db.riskAssessments).go();
    await services.db.delete(services.db.syncState).go();
    await services.autoSync.run();
    final [pulled] = await services.db.select(services.db.riskAssessments).get();
    expect((pulled.id, pulled.level, pulled.modelProbabilities), (row.id, RiskLevel.yellow, row.modelProbabilities));
    expect(await services.db.select(services.db.riskFlags).get(), hasLength(2));
  });

  test('a result that cannot be saved takes its visit back with it', () async {
    await register();
    await services.db.customStatement('''
      CREATE TRIGGER reject_risk BEFORE INSERT ON risk_assessments BEGIN SELECT RAISE(ABORT, 'full'); END
    ''');
    await expectLater(record(low), throwsA(anything));
    expect(await services.db.select(services.db.visits).get(), isEmpty);
  });
}
