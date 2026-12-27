import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mediqore/app.dart';
import 'package:mediqore/app_services.dart';
import 'package:mediqore/data/app_database.dart';
import 'package:mediqore/l10n/app_localizations.dart';
import 'package:mediqore/screens/emergency_screen.dart';
import 'package:mediqore/screens/home_screen.dart';
import 'package:mediqore/screens/referral_screen.dart';
import 'package:mediqore/screens/risk_result_screen.dart';
import 'package:mediqore/settings/app_settings.dart';

import '../helpers.dart';
import '../support/emergency_visit.dart';
import '../support/fake_alert_channels.dart';
import '../support/fake_dialer.dart';
import '../support/fake_sync_server.dart';

/// Module 5 in the whole app, offline unless said: the banner, the emergency
/// screen (SRS FR5.1 to FR5.12) and the referral with its outcome (FE-1, FE-3).
void main() {
  late FakeSyncServer server;
  late FakeAlertChannels phone;
  late FakeDialer dialer;
  late AppServices services;
  late AppLocalizations l10n;
  late DateTime now;

  setUp(() {
    server = FakeSyncServer()
      ..config = {
        'facilities': [
          {'id': 'far', 'kind': 'hospital', 'name': 'A Far THQ', 'type': 'THQ', 'phone': '0000-1', 'latitude': 34.6, 'longitude': 73.0},
          {'id': 'near', 'kind': 'hospital', 'name': 'Synthetic DHQ', 'type': 'DHQ', 'phone': '0000-2222222', 'latitude': 33.65, 'longitude': 73.0},
          {'id': 'food', 'kind': 'referral_centre', 'name': 'Nutrition centre', 'latitude': 33.6, 'longitude': 73.0},
        ],
        'escalationContact': {
          'supervisorPhone': '0000-5550001', 'secondaryName': 'Synthetic DHQ', 'secondaryPhone': '0000-5550002', 'escalateAfterMinutes': 15,
        },
        'campaigns': <Object>[],
        'clinicalRules': null,
      };
    phone = FakeAlertChannels();
    dialer = FakeDialer();
    now = DateTime.now().toUtc();
    services = testServices(server, null, null, null, dialer, () => now, null, null, phone);
  });
  tearDown(() => services.dispose());

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 3; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 40)));
      await tester.pumpAndSettle();
    }
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder.first);
    await tester.pumpAndSettle();
    await tester.runAsync(() => tester.tap(finder.first));
    await settle(tester);
  }

  // The app on Home with an open emergency, as after minimising it.
  Future<LocalVisit> pumpWithEmergency(
    WidgetTester tester, {
    Locale locale = AppSettings.english,
    Size size = const Size(420, 2600),
    bool bleeding = false,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    l10n = lookupAppLocalizations(locale);
    final visit = (await tester.runAsync(() async {
      await services.settings.setLocale(locale);
      await activateApp(services, server);
      await services.autoSync.run();
      final pregnancyId = await registerWoman(services);
      server.offline = true;
      final visit = await saveVisit(services, pregnancyId, bleeding: bleeding, at: now);
      await services.emergencies.start(visit.id);
      return visit;
    }))!;
    await tester.pumpWidget(MediQoreApp(services: services));
    await settle(tester);
    return visit;
  }

  Finder banner() => find.byWidgetPredicate((w) => w.key is ValueKey<String> && (w.key! as ValueKey<String>).value.startsWith('emergency-banner-'));
  Future<void> openScreen(WidgetTester tester) async {
    await tap(tester, banner());
    expect(find.byType(EmergencyScreen), findsOneWidget);
  }

  testWidgets('the banner stays on Home with the status and time, opens the screen, and hides while it shows', (tester) async {
    await pumpWithEmergency(tester);
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.descendant(of: banner(), matching: find.text(l10n.emergencyWaiting)), findsOneWidget);
    expect(phone.ringing, isTrue);
    await openScreen(tester);
    expect(banner(), findsNothing);
    expect(find.textContaining('Very high blood pressure: \u2066170/112\u2069'), findsOneWidget);
    expect(find.textContaining('Synthetic Woman'), findsOneWidget);
    expect(find.text(l10n.emergencyNotDelivered), findsOneWidget);

    // Back only minimises it.
    await tap(tester, find.byTooltip(l10n.emergencyMinimise));
    expect(phone.ringing, isFalse, reason: 'a touch stops the alarm');
    expect(find.byType(EmergencyScreen), findsNothing);
    expect(banner(), findsOneWidget);
  });

  testWidgets('SMS and Call work with one tap offline, with their status, and "Supervisor reached" answers it', (tester) async {
    await pumpWithEmergency(tester);
    await openScreen(tester);
    expect(find.text(l10n.emergencyConfirmReached), findsNothing);
    await tap(tester, find.text(l10n.emergencySms));
    expect(phone.messages, hasLength(1));
    expect(find.text(l10n.emergencyUnconfirmed), findsOneWidget);
    await tap(tester, find.text(l10n.emergencyCall));
    expect(phone.calls, ['00005550001']);
    await tap(tester, find.text(l10n.emergencyConfirmReached));
    expect(find.text(l10n.emergencyNotDelivered), findsNothing);
    expect(find.textContaining('Supervisor reached at'), findsOneWidget);
  });

  testWidgets('with neither internet nor coverage she is told to go to the hospital', (tester) async {
    phone.cellular = false;
    await pumpWithEmergency(tester);
    await tester.runAsync(services.autoSync.run);
    await openScreen(tester);
    expect(find.text(l10n.emergencyNoCoverage), findsOneWidget);
    expect(find.text(l10n.emergencyNotAvailable), findsNWidgets(3));
  });

  testWidgets('after the limit the screen says so and reaches the secondary contact only on a tap', (tester) async {
    await pumpWithEmergency(tester);
    await openScreen(tester);
    now = now.add(const Duration(minutes: 16));
    await tester.runAsync(services.emergencies.refresh);
    await settle(tester);
    expect(find.text(l10n.emergencyNotAcknowledged), findsOneWidget);
    expect(find.text(l10n.emergencyLimitPassed(15)), findsOneWidget);
    expect(find.textContaining('0000-5550002'), findsOneWidget);
    expect(phone.calls, isEmpty);
    await tap(tester, find.text(l10n.emergencyCallSecondary));
    expect(phone.calls, ['00005550002']);
  });

  testWidgets('the check bar: Correct hides it; Edit runs the rules again and shows the new result', (tester) async {
    await pumpWithEmergency(tester);
    await openScreen(tester);
    expect(find.text(l10n.emergencyCheckBp('\u2066170/112\u2069')), findsOneWidget);
    await tap(tester, find.text(l10n.emergencyCheckEdit));
    final fields = find.descendant(of: find.byType(AlertDialog), matching: find.byType(TextFormField));
    await tester.enterText(fields.first, '70');
    await tap(tester, find.text(l10n.emergencyRecheckSave));
    expect(find.text(l10n.visitErrorDiastolic), findsOneWidget);
    await tester.enterText(fields.first, '117');
    await tester.enterText(fields.last, '72');
    await tap(tester, find.text(l10n.emergencyRecheckSave));
    expect(find.byType(EmergencyScreen), findsNothing);
    expect(find.byType(RiskResultScreen), findsOneWidget);
    expect(find.text(l10n.riskGreenName), findsWidgets);
    expect(banner(), findsNothing);
    final alert = (await tester.runAsync(() => services.db.select(services.db.emergencyAlerts).getSingle()))!;
    expect(alert.closeReason, 'value_corrected');
  });

  testWidgets('"False alarm" closes only when the checked values are no longer an emergency', (tester) async {
    await pumpWithEmergency(tester, bleeding: true);
    await openScreen(tester);
    Future<void> falseAlarm({required bool clearBleeding}) async {
      await tap(tester, find.text(l10n.emergencyClose));
      await tap(tester, find.text(l10n.emergencyCloseFalseAlarm));
      final fields = find.descendant(of: find.byType(AlertDialog), matching: find.byType(TextFormField));
      await tester.enterText(fields.first, '117');
      await tester.enterText(fields.last, '72');
      if (clearBleeding) await tap(tester, find.descendant(of: find.byType(AlertDialog), matching: find.byType(Checkbox)));
      await tap(tester, find.text(l10n.emergencyRecheckSave));
    }

    await falseAlarm(clearBleeding: false);
    expect(find.text(l10n.emergencyStillEmergency), findsOneWidget);
    expect(find.byType(EmergencyScreen), findsOneWidget);
    // Bleeding is what is left; the pressure is no longer among the signs.
    await tap(tester, find.text(l10n.emergencyClose));
    await tap(tester, find.text(l10n.emergencyCloseFalseAlarm));
    expect(find.descendant(of: find.byType(AlertDialog), matching: find.byType(TextFormField)), findsNothing);
    await tap(tester, find.descendant(of: find.byType(AlertDialog), matching: find.byType(Checkbox)));
    await tap(tester, find.text(l10n.emergencyRecheckSave));
    expect(find.byType(EmergencyScreen), findsNothing);
    final alert = (await tester.runAsync(() => services.db.select(services.db.emergencyAlerts).getSingle()))!;
    expect(alert.closeReason, 'false_alarm');
  });

  testWidgets('"Referral done" makes the pre-filled referral, closes, and its outcome is recorded later', (tester) async {
    final visit = await pumpWithEmergency(tester);
    await openScreen(tester);
    await tap(tester, find.text(l10n.emergencyClose));
    await tap(tester, find.text(l10n.emergencyCloseReferral));
    expect(find.byType(ReferralScreen), findsOneWidget);
    expect(find.text('Synthetic Woman'), findsOneWidget);
    expect(find.text('• ${l10n.ruleSevereHypertension}'), findsOneWidget);
    expect(find.textContaining('Synthetic DHQ'), findsWidgets, reason: 'the nearest hospital, not the nutrition centre');
    expect(find.text(l10n.referralNearest('\u20665.6\u2069')), findsOneWidget);
    await tap(tester, find.text(l10n.referralCallHospital));
    expect(dialer.dialled, ['0000-2222222']);
    await tap(tester, find.text(l10n.referralSave));
    expect(find.byType(EmergencyScreen), findsNothing);
    expect(banner(), findsNothing);
    final (alert, referral) = (await tester.runAsync(() async => (
      await services.db.select(services.db.emergencyAlerts).getSingle(),
      await services.db.select(services.db.referrals).getSingle(),
    )))!;
    expect(alert.closeReason, 'referral_done');
    expect((referral.hospitalId, referral.visitId, referral.attended), ('near', visit.id, null));

    await tap(tester, find.text(l10n.homePatientsButton));
    await tap(tester, find.text('Synthetic Woman'));
    expect(find.text(l10n.referralWaiting), findsOneWidget);
    await tap(tester, find.text(l10n.referralOutcomeButton));
    await tap(tester, find.text(l10n.answerYes));
    await tap(tester, find.text(l10n.referralOutcomeAdmitted));
    await tap(tester, find.text(l10n.referralOutcomeSave));
    expect(find.text(l10n.referralOutcomeAdmitted), findsOneWidget);

    await tester.runAsync(() async {
      server.offline = false;
      await services.autoSync.run();
    });
    final sent = server.records[referral.id]!['data'] as Map;
    expect((sent['attended'], sent['outcome'], sent['hospitalId']), (true, 'admitted', 'near'));
    expect(sent['riskFactors'], contains('severe_hypertension'));
  });

  testWidgets('Home asks for the SMS, call and notification permissions before the first emergency', (tester) async {
    phone.ready = false;
    await pumpWithEmergency(tester);
    await tap(tester, find.text(l10n.emergencyPermissionsButton));
    expect(phone.asked, 1);
    expect(find.text(l10n.emergencyPermissionsNotice), findsNothing);
  });

  for (final locale in [AppSettings.urdu, AppSettings.english]) {
    testWidgets('no overflow on a small phone in ${locale.languageCode}', (tester) async {
      await pumpWithEmergency(tester, locale: locale, size: const Size(320, 568), bleeding: true);
      Future<void> scroll() async {
        final list = find.byType(Scrollable).last;
        for (var i = 0; i < 10; i++) {
          await tester.drag(list, const Offset(0, -250), warnIfMissed: false);
          await tester.pump();
        }
        expect(tester.takeException(), isNull);
      }

      await scroll();
      await openScreen(tester);
      await tester.runAsync(() async {
        phone.smsAllowed = false;
        await services.emergencies.sendBySms(services.emergencies.open.single.alert.id);
        await services.emergencies.sendByInternet(services.emergencies.open.single.alert.id);
        now = now.add(const Duration(hours: 2));
        await services.emergencies.refresh();
      });
      await settle(tester);
      expect(find.text(l10n.emergencyConfirmSms), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tap(tester, find.text(l10n.emergencyCheckEdit));
      expect(tester.takeException(), isNull);
      await tap(tester, find.byType(TextButton).at(tester.widgetList(find.byType(TextButton)).length - 2));
      await tester.scrollUntilVisible(find.text(l10n.emergencyClose), 250, scrollable: find.byType(Scrollable).last);
      await tap(tester, find.text(l10n.emergencyClose));
      expect(tester.takeException(), isNull);
      await tap(tester, find.text(l10n.emergencyCloseReferral));
      expect(find.byType(ReferralScreen), findsOneWidget);
      await scroll();
      await tap(tester, find.text(l10n.referralSave));
      expect(tester.takeException(), isNull);
    });
  }
}
