import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mediqore/app.dart';
import 'package:mediqore/app_services.dart';
import 'package:mediqore/data/app_database.dart';
import 'package:mediqore/data/patient_repository.dart';
import 'package:mediqore/l10n/app_localizations.dart';
import 'package:mediqore/screens/emergency_screen.dart';
import 'package:mediqore/screens/patient_file_screen.dart';
import 'package:mediqore/screens/pulse_counter_screen.dart';
import 'package:mediqore/screens/risk_result_screen.dart';
import 'package:mediqore/screens/visit_screen.dart';
import 'package:mediqore/theme/app_colors.dart';
import 'package:mediqore/settings/app_settings.dart';
import 'package:mediqore/widgets/form_fields.dart';

import '../helpers.dart';
import '../support/fake_sync_server.dart';

/// Module 3 in the whole app, offline: a visit from the woman's file, with the
/// range checks (FE-1) and its sync state (FE-2).
void main() {
  final ur = lookupAppLocalizations(AppSettings.urdu);
  late FakeSyncServer server;
  late AppServices services;

  setUp(() {
    server = FakeSyncServer();
    services = testServices(server);
  });
  tearDown(() => services.dispose());

  // Drift, the fake HTTP client and the config file finish outside the test clock.
  Future<void> settle(WidgetTester tester) async {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
    await tester.pumpAndSettle();
  }

  Future<void> tapAndWait(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      await tester.tap(finder);
      await Future<void>.delayed(const Duration(milliseconds: 200));
    });
    await tester.pumpAndSettle();
    await settle(tester);
  }

  // Signed in, a woman registered, offline, on the home screen.
  // Month 8 by default: past the gestational age at which fetal movement is asked.
  Future<void> pumpHome(WidgetTester tester, {int month = 8, bool atMovementThreshold = false, bool online = false}) async {
    tester.view.physicalSize = const Size(1080, 4000);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await tester.runAsync(() async {
      await activateApp(services, server);
      final rules = services.clinicalRules!;
      final daysLeft = (rules.gestationalAge.fullTermWeeks - rules.fetalMovementFromWeeks) * 7;
      await services.patients.register(
        RegistrationInput(
          name: 'Synthetic Woman',
          age: 26,
          pregnancyMonth: month,
          village: 'Dhok Syedan',
          estimatedDeliveryDate: atMovementThreshold ? DateTime.now().add(Duration(days: daysLeft)) : null,
        ),
        by: services.session.user!,
      );
      server.offline = !online;
      if (online) await services.updateJourneys(); // the ANC plan (M6) goes with the registration
      await services.autoSync.run();
    });
    await tester.pumpWidget(MediQoreApp(services: services));
    await settle(tester);
  }

  // Then her file and the visit form.
  Future<void> openVisitForm(WidgetTester tester, {AppLocalizations? l10n, int month = 8, bool atMovementThreshold = false, bool online = false}) async {
    l10n ??= ur;
    await pumpHome(tester, month: month, atMovementThreshold: atMovementThreshold, online: online);
    await tapAndWait(tester, find.text(l10n.homePatientsButton));
    await tapAndWait(tester, find.text('Synthetic Woman'));
    expect(find.byType(PatientFileScreen), findsOneWidget);
    expect(find.text(l10n.fileNoVisits), findsOneWidget);
    await tapAndWait(tester, find.text(l10n.fileNewVisitButton));
    expect(find.byType(VisitScreen), findsOneWidget);
  }

  Finder vital(String label) =>
      find.descendant(of: find.byWidgetPredicate((w) => w is VitalField && w.label == label), matching: find.byType(TextFormField));

  Future<void> enter(WidgetTester tester, String label, String text) async {
    await tester.ensureVisible(vital(label));
    await tester.enterText(vital(label), text);
  }

  Future<void> fillVitals(WidgetTester tester, AppLocalizations l10n, {String systolic = '118'}) async {
    await enter(tester, l10n.fieldSystolicBp, systolic);
    await enter(tester, l10n.fieldDiastolicBp, '76');
    await enter(tester, l10n.fieldWeight, '61.5');
    await enter(tester, l10n.fieldTemperature, '36.9');
    await enter(tester, l10n.fieldPulse, '84');
  }

  Future<List<LocalVisit>> savedVisits(WidgetTester tester) async =>
      (await tester.runAsync(() => services.db.select(services.db.visits).get()))!;

  Future<void> next(WidgetTester tester, String label) => tapAndWait(tester, find.text(label));

  // Step 3: answers every danger sign "no", or "yes" for those in [yes].
  Future<void> answerDangerSigns(WidgetTester tester, {Set<String> yes = const {}}) async {
    for (final sign in dangerSigns) {
      final (label, _) = dangerSignLabel(ur, sign);
      final card = find.ancestor(of: find.text('$label *'), matching: find.byType(Card)).first;
      final button = find.descendant(of: card, matching: find.text(yes.contains(sign) ? ur.answerYes : ur.answerNo));
      await tester.ensureVisible(button);
      await tester.tap(button);
      await tester.pumpAndSettle();
    }
  }

  // A danger sign opens the emergency screen over the result (M5 FE-2).
  Future<void> minimiseEmergency(WidgetTester tester) async {
    expect(find.byType(EmergencyScreen), findsOneWidget);
    await tapAndWait(tester, find.byTooltip(ur.emergencyMinimise));
    expect(find.byType(EmergencyScreen), findsNothing);
  }

  // Saving leads to the risk result (M4); from there back to the file.
  Future<void> backToFile(WidgetTester tester) async {
    expect(find.byType(RiskResultScreen), findsOneWidget);
    await tapAndWait(tester, find.text(ur.riskBackToFile));
    expect(find.byType(RiskResultScreen), findsNothing);
  }

  // A whole visit with normal values: step 1, step 2 as it is, step 3 all "no".
  Future<void> recordNormalVisit(WidgetTester tester) async {
    await fillVitals(tester, ur);
    await next(tester, ur.visitNextSigns);
    await next(tester, ur.visitNextDanger);
    await answerDangerSigns(tester);
    await tapAndWait(tester, find.text(ur.visitSaveButton));
  }

  testWidgets('Back resumes the second and third visit steps and saves the restored answers once', (tester) async {
    await openVisitForm(tester);
    await fillVitals(tester, ur);
    await tapAndWait(tester, find.widgetWithText(OutlinedButton, '°F'));
    await enter(tester, ur.fieldTemperature, '98.6');
    await next(tester, ur.visitNextSigns);
    final swelling = find.ancestor(of: find.text(ur.fieldSwelling), matching: find.byType(Card)).first;
    await tapAndWait(tester, find.descendant(of: swelling, matching: find.text(ur.answerYes)));

    Future<void> reopen(int step) async {
      await tester.binding.handlePopRoute();
      await settle(tester);
      expect(await savedVisits(tester), isEmpty);
      await tapAndWait(tester, find.text(ur.fileNewVisitButton));
      expect(find.text(ur.visitDraftStep(step, 3)), findsOneWidget);
      final resume = find.widgetWithText(FilledButton, ur.visitDraftResume);
      final startNew = find.descendant(of: find.byType(AlertDialog), matching: find.widgetWithText(FilledButton, ur.visitTitle));
      expect(tester.getCenter(resume).dx, lessThan(tester.getCenter(startNew).dx));
      expect(tester.getSize(resume), tester.getSize(startNew));
      await tapAndWait(tester, resume);
    }

    await reopen(2);
    expect(find.text(ur.stepOf(2, 3, ur.visitSymptomsSection)), findsOneWidget);
    await next(tester, ur.visitNextDanger);
    await answerDangerSigns(tester, yes: {'severeHeadache'});
    await reopen(3);
    expect(find.text(ur.stepOf(3, 3, ur.visitStepDanger)), findsOneWidget);
    await tapAndWait(tester, find.text(ur.visitSaveButton));

    final visit = (await savedVisits(tester)).single;
    expect(visit.temperatureC, 37);
    expect(visit.swelling, isTrue);
    expect(visit.severeHeadache, isTrue);
    await backToFile(tester);
    await tapAndWait(tester, find.text(ur.fileNewVisitButton));
    expect(find.text(ur.visitDraftTitle), findsNothing);
    expect(find.text(ur.stepOf(1, 3, ur.visitVitalsSection)), findsOneWidget);
  });

  testWidgets('starting over discards the visit only after confirmation', (tester) async {
    await openVisitForm(tester);
    await fillVitals(tester, ur);
    await next(tester, ur.visitNextSigns);
    await tester.binding.handlePopRoute();
    await settle(tester);

    final startNew = find.descendant(of: find.byType(AlertDialog), matching: find.widgetWithText(FilledButton, ur.visitTitle));
    await tapAndWait(tester, find.text(ur.fileNewVisitButton));
    await tapAndWait(tester, startNew);
    await tapAndWait(tester, find.text(ur.actionCancel));
    await tapAndWait(tester, find.text(ur.fileNewVisitButton));
    expect(find.text(ur.visitDraftStep(2, 3)), findsOneWidget);
    await tapAndWait(tester, startNew);
    await tapAndWait(tester, find.text(ur.regDraftDiscard));

    expect(find.text(ur.stepOf(1, 3, ur.visitVitalsSection)), findsOneWidget);
    expect(tester.widget<TextFormField>(vital(ur.fieldSystolicBp)).controller?.text, isEmpty);
    expect(await savedVisits(tester), isEmpty);
  });

  testWidgets('a failed local visit save keeps the form open and allows retry', (tester) async {
    await openVisitForm(tester);
    await tester.runAsync(() => services.db.customStatement('''
      CREATE TRIGGER reject_visit_outbox BEFORE INSERT ON outbox
      WHEN NEW.entity_table = 'visits'
      BEGIN SELECT RAISE(ABORT, 'simulated outbox write failure'); END
    '''));

    await recordNormalVisit(tester);
    expect(find.byType(VisitScreen), findsOneWidget);
    expect(find.text(ur.visitSaveFailed), findsOneWidget);
    expect(find.text(ur.visitSaved), findsNothing);
    expect(await savedVisits(tester), isEmpty);

    await tester.runAsync(() => services.db.customStatement('DROP TRIGGER reject_visit_outbox'));
    final retry = find.widgetWithText(FilledButton, ur.visitSaveButton).hitTestable();
    expect(retry, findsOneWidget);
    await tapAndWait(tester, retry);
    expect(await savedVisits(tester), hasLength(1));
    await backToFile(tester);
    expect(find.byType(PatientFileScreen), findsOneWidget);
    expect(find.text(ur.visitSaveFailed), findsNothing);
  });

  testWidgets('records a visit offline in three steps and lists it as not sent yet (M3 FE-1, FE-2)', (tester) async {
    await openVisitForm(tester);
    final [patient] = (await tester.runAsync(services.patients.list))!;
    final pregnancy = patient.pregnancy!;
    final gestation = services.clinicalRules!.gestationalAge;
    final edd = gestation.eddOf(
      estimatedDeliveryDate: pregnancy.estimatedDeliveryDate,
      registeredOn: pregnancy.registeredOn,
      month: pregnancy.pregnancyMonthAtRegistration,
    );
    final weeks = gestation.completedWeeksOn(edd, DateTime.now());
    expect(find.textContaining(patient.woman.patientCode), findsOneWidget);
    expect(find.textContaining(ur.visitGestationWeeks(weeks)), findsOneWidget);
    expect(find.text(ur.stepOf(1, 3, ur.visitVitalsSection)), findsOneWidget);
    await fillVitals(tester, ur);
    // A blood sugar typed in mg/dL, from a lab report.
    await tester.tap(find.widgetWithText(OutlinedButton, ur.unitMgDl));
    await tester.pumpAndSettle();
    await enter(tester, ur.fieldBloodSugar, '140');
    await tester.pumpAndSettle();
    await tester.tap(find.text(ur.sugarSourceLab));
    await tester.pumpAndSettle();
    await next(tester, ur.visitNextSigns);

    expect(find.text(ur.stepOf(2, 3, ur.visitSymptomsSection)), findsOneWidget);
    await tester.tap(find.text(ur.fetalMovementReduced));
    await tester.pumpAndSettle();
    final swelling = find.ancestor(of: find.text(ur.fieldSwelling), matching: find.byType(Card)).first;
    await tester.tap(find.descendant(of: swelling, matching: find.text(ur.answerYes)));
    await tester.pumpAndSettle();
    await next(tester, ur.visitNextDanger);

    expect(find.text(ur.stepOf(3, 3, ur.visitStepDanger)), findsOneWidget);
    expect(find.text(ur.decisionSupportNote), findsOneWidget, reason: 'LI-5');
    await answerDangerSigns(tester, yes: {'severeHeadache'});
    await tapAndWait(tester, find.text(ur.visitSaveButton));

    expect(find.text(ur.syncSavedForLater), findsOneWidget);
    expect(tester.widget<Material>(find.byKey(const ValueKey('sync-feedback'))).color, AppColors.statusPendingBackground);
    await minimiseEmergency(tester);
    await backToFile(tester);
    expect(find.byType(PatientFileScreen), findsOneWidget);
    expect(find.text('118/76 ${ur.unitMmHg}'), findsOneWidget);
    expect(find.textContaining(ur.fieldSwelling), findsOneWidget);
    expect(find.textContaining(ur.dangerSevereHeadache), findsOneWidget);
    expect(find.text(ur.syncWaiting), findsWidgets);
    final [visit] = await savedVisits(tester);
    expect(
      (visit.systolicBpMmhg, visit.diastolicBpMmhg, visit.weightKg, visit.temperatureC, visit.pulseBpm),
      (118, 76, 61.5, 36.9, 84),
    );
    expect(
      (visit.bloodSugarValue, visit.bloodSugarUnit, visit.bloodSugarSource, visit.bloodSugarMeasuredOn),
      (140.0, 'mg_dl', 'lab_report', PatientRepository.calendarDate(DateTime.now())),
      reason: '140 mg/dL is stored as 140 in the unit it was recorded in (M3 FE-1)',
    );
    expect((visit.fetalMovement, visit.swelling, visit.bleeding), ('reduced', true, false));
    expect((visit.convulsions, visit.severeHeadache, visit.feverWithWeakness), (false, true, false));
    final plan = 1 + (await tester.runAsync(() => services.db.fieldRecords.journey('anc_schedule')))!.length;
    expect(await tester.runAsync(services.db.pendingCount), 8 + plan,
        reason: 'the registration with its ANC and TT plan (M6), the visit, its risk result, the swelling flag and the alert wait for sync');
  });

  testWidgets('a vital outside its normal range is highlighted, without stopping the form (SRS FR3.3)', (tester) async {
    await openVisitForm(tester);
    await fillVitals(tester, ur, systolic: '150');
    await tester.pumpAndSettle();

    expect(find.text(ur.vitalAboveNormal), findsOneWidget, reason: 'BP from 140 is outside the normal range of the table');
    await enter(tester, ur.fieldSystolicBp, '118');
    await tester.pumpAndSettle();
    expect(find.text(ur.vitalAboveNormal), findsNothing);
    await enter(tester, ur.fieldPulse, '52');
    await tester.pumpAndSettle();
    expect(find.text(ur.vitalBelowNormal), findsOneWidget);
  });

  testWidgets('early in pregnancy, fetal movement is "not applicable yet" and nothing is recorded (M3 FE-1)', (tester) async {
    await openVisitForm(tester, month: 4);
    await fillVitals(tester, ur);
    await next(tester, ur.visitNextSigns);

    final weeks = services.clinicalRules!.fetalMovementFromWeeks;
    expect(find.text(ur.fetalMovementNotYet(weeks)), findsOneWidget);
    expect(find.text(ur.fetalMovementReduced), findsNothing);
    await next(tester, ur.visitNextDanger);
    await answerDangerSigns(tester);
    await tapAndWait(tester, find.text(ur.visitSaveButton));

    final [visit] = await savedVisits(tester);
    expect(visit.fetalMovement, isNull);
  });

  testWidgets('fetal movement is available at the exact threshold in the Clinical Rules Table', (tester) async {
    await openVisitForm(tester, atMovementThreshold: true);
    final weeks = services.clinicalRules!.fetalMovementFromWeeks;
    expect(find.textContaining(ur.visitGestationWeeks(weeks)), findsOneWidget);
    await fillVitals(tester, ur);
    await next(tester, ur.visitNextSigns);
    expect(find.text(ur.fetalMovementNotYet(weeks)), findsNothing);
    expect(find.text(ur.fetalMovementReduced), findsOneWidget);
  });

  testWidgets('step 1 refuses missing and impossible values with the reason, and does not move on', (tester) async {
    await openVisitForm(tester);

    for (final label in [ur.fieldSystolicBp, ur.fieldDiastolicBp, ur.fieldWeight, ur.fieldTemperature, ur.fieldPulse]) {
      expect(find.text('$label *'), findsOneWidget);
    }
    expect(find.text(ur.fieldBloodSugar), findsOneWidget);
    expect(find.text('${ur.fieldBloodSugar} *'), findsNothing);

    await next(tester, ur.visitNextSigns);
    expect(find.text(ur.regErrorRequired), findsNWidgets(5), reason: 'every vital, pulse included, but blood sugar');

    await fillVitals(tester, ur);
    await enter(tester, ur.fieldTemperature, '98.6'); // Fahrenheit: impossible in °C
    await enter(tester, ur.fieldDiastolicBp, '130');
    await enter(tester, ur.fieldBloodSugar, '6.1');
    await tester.pumpAndSettle();
    await next(tester, ur.visitNextSigns);

    expect(find.text(ur.visitErrorNotPossible('25', '45')), findsOneWidget);
    expect(find.text(ur.visitErrorDiastolic), findsOneWidget);
    expect(find.text(ur.sugarErrorSource), findsOneWidget, reason: 'a blood sugar needs its source');
    expect(find.text(ur.stepOf(1, 3, ur.visitVitalsSection)), findsOneWidget);
    expect(await savedVisits(tester), isEmpty);
  });

  testWidgets('Fahrenheit uses its own ranges and saves and syncs in Celsius', (tester) async {
    await openVisitForm(tester);
    await fillVitals(tester, ur);
    await tapAndWait(tester, find.widgetWithText(OutlinedButton, '°F'));
    expect(tester.widget<TextFormField>(vital(ur.fieldTemperature)).controller!.text, '98.4');

    await enter(tester, ur.fieldTemperature, '113.1');
    await next(tester, ur.visitNextSigns);
    expect(find.text(ur.visitErrorNotPossible('77', '113')), findsOneWidget);

    await enter(tester, ur.fieldTemperature, '107.7');
    await next(tester, ur.visitNextSigns);
    expect(find.text(ur.rangeCheckTitle), findsOneWidget);
    expect(find.text('107.7 °F'), findsOneWidget);
    expect(find.text('93.2–107.6 °F'), findsOneWidget);
    await tapAndWait(tester, find.text(ur.rangeCheckCorrect));

    await enter(tester, ur.fieldTemperature, '98.6');
    await next(tester, ur.visitNextSigns);
    expect(find.text(ur.rangeCheckTitle), findsNothing);
    await next(tester, ur.visitNextDanger);
    await answerDangerSigns(tester);
    await tapAndWait(tester, find.text(ur.visitSaveButton));

    final visit = (await savedVisits(tester)).single;
    expect(visit.temperatureC, 37.0);
    server.offline = false;
    await tester.runAsync(services.autoSync.run);
    final payload = server.pushedBatches.expand((batch) => batch).singleWhere((record) => record['id'] == visit.id);
    expect((payload['data'] as Map)['temperatureC'], 37.0);
  });

  testWidgets('step 3 needs an answer to every danger sign; a yes turns its card red', (tester) async {
    await openVisitForm(tester);
    await fillVitals(tester, ur);
    await next(tester, ur.visitNextSigns);
    await next(tester, ur.visitNextDanger);

    await tapAndWait(tester, find.text(ur.visitSaveButton));
    expect(find.text(ur.dangerUnanswered), findsNWidgets(6));
    expect(await savedVisits(tester), isEmpty);

    final card = find.ancestor(of: find.text('${ur.dangerConvulsions} *'), matching: find.byType(Card)).first;
    await tester.tap(find.descendant(of: card, matching: find.text(ur.answerYes)));
    await tester.pumpAndSettle();
    expect(tester.widget<Card>(card).color, AppColors.statusProblemBackground);
    expect(find.text(ur.dangerUnanswered), findsNWidgets(5));
  });

  testWidgets('the 30-second counter fills in the pulse (M3 FE-1)', (tester) async {
    await openVisitForm(tester);
    await tester.tap(find.text(ur.pulseCountButton(30)));
    await tester.pumpAndSettle();
    expect(find.byType(PulseCounterScreen), findsOneWidget);
    expect(tester.widget<FilledButton>(find.widgetWithText(FilledButton, ur.pulseUse)).onPressed, isNull);

    for (var i = 0; i < 41; i++) {
      await tester.tap(find.text(ur.pulseTapButton));
      await tester.pump(const Duration(milliseconds: 500));
    }
    await tester.pump(const Duration(seconds: 15));
    expect(find.text(ur.pulseDone(30)), findsOneWidget);
    expect(find.text('41 × 2 = 82 ${ur.unitPerMinute}'), findsOneWidget);

    await tester.tap(find.text(ur.pulseUse));
    await tester.pumpAndSettle();
    expect(find.byType(VisitScreen), findsOneWidget);
    expect(tester.widget<TextFormField>(vital(ur.fieldPulse)).controller!.text, '82');
  });

  testWidgets('a value outside the usual range asks for confirmation: correct it, or confirm and go on (M3 FE-1)', (
    tester,
  ) async {
    await openVisitForm(tester);
    await fillVitals(tester, ur, systolic: '255');

    await next(tester, ur.visitNextSigns);
    expect(find.text(ur.rangeCheckTitle), findsOneWidget);
    expect(find.text('255 ${ur.unitMmHg}'), findsOneWidget);
    expect(find.text('60–250 ${ur.unitMmHg}'), findsOneWidget, reason: 'the roadmap example: systolic BP 60–250');

    await tapAndWait(tester, find.text(ur.rangeCheckCorrect));
    expect(find.text(ur.stepOf(1, 3, ur.visitVitalsSection)), findsOneWidget);

    await next(tester, ur.visitNextSigns);
    await tapAndWait(tester, find.text(ur.rangeCheckConfirm));
    await next(tester, ur.visitNextDanger);
    await answerDangerSigns(tester);
    await tapAndWait(tester, find.text(ur.visitSaveButton));
    await minimiseEmergency(tester);
    expect(find.byType(RiskResultScreen), findsOneWidget);
    expect((await savedVisits(tester)).single.systolicBpMmhg, 255);
  });

  testWidgets('a saved visit changes to Sent on the open patient file after sync', (tester) async {
    await openVisitForm(tester);
    await recordNormalVisit(tester);
    await backToFile(tester);
    final file = find.byType(PatientFileScreen);
    Finder status(String label) => find.descendant(of: file, matching: find.text(label));
    expect(find.text('118/76 ${ur.unitMmHg}'), findsOneWidget);
    expect(status(ur.syncWaiting), findsWidgets);

    await tester.runAsync(services.autoSync.run);
    await settle(tester);
    expect(status(ur.syncWaiting), findsWidgets, reason: 'the server is offline');

    server.offline = false;
    final outcome = (await tester.runAsync(services.autoSync.run))!;
    expect(outcome.report?.pushed, greaterThan(0));
    await settle(tester);
    expect(file, findsOneWidget);
    expect(status(ur.syncSent), findsNWidgets(2), reason: 'the patient and the visit were both sent');
    expect(status(ur.syncWaiting), findsNothing);
  });

  testWidgets('an online visit shows Sent only after server acceptance', (tester) async {
    await openVisitForm(tester, online: true);
    await recordNormalVisit(tester);
    final feedback = find.byKey(const ValueKey('sync-feedback'));
    await backToFile(tester);
    expect(find.byType(PatientFileScreen), findsOneWidget);
    expect(find.text(ur.syncSavedForLater), findsNothing);
    expect(feedback, findsNothing);

    final outcome = await tester.runAsync(services.autoSync.run);
    expect(outcome?.report?.pushed, 2, reason: 'the visit and its risk result');
    await settle(tester);
    expect(find.descendant(of: feedback, matching: find.text(ur.syncSent)), findsOneWidget);
  });

  testWidgets('a visit the server holds for the supervisor says so in the file (M3 FE-2)', (tester) async {
    await openVisitForm(tester);
    await recordNormalVisit(tester);
    await backToFile(tester);
    final [visit] = await savedVisits(tester);
    server
      ..offline = false
      ..holdIds.add(visit.id);

    final outcome = (await tester.runAsync(services.autoSync.run))!;
    expect(outcome.report?.held, 1);
    await settle(tester);

    expect(find.text(ur.syncHeld), findsOneWidget);
  });
}
