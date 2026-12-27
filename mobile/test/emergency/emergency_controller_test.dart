import 'package:flutter_test/flutter_test.dart';
import 'package:mediqore/app_services.dart';
import 'package:mediqore/clinical/risk_level.dart';
import 'package:mediqore/data/app_database.dart';
import 'package:mediqore/data/emergency_repository.dart';
import 'package:mediqore/data/risk_repository.dart';
import 'package:mediqore/data/visit_repository.dart';
import 'package:mediqore/emergency/alert_channels.dart';
import 'package:mediqore/emergency/emergency_controller.dart';
import 'package:mediqore/settings/app_settings.dart';

import '../helpers.dart';
import '../support/emergency_visit.dart';
import '../support/fake_alert_channels.dart';
import '../support/fake_dialer.dart';
import '../support/fake_sync_server.dart';

/// Module 5 on the phone without screens: detection, the three options, the
/// timer, the acknowledgement and the history that syncs (FE-2, FE-4, FE-5).
void main() {
  late FakeSyncServer server;
  late FakeAlertChannels phone;
  late FakeDialer dialer;
  late AppServices services;
  late DateTime now;
  late String pregnancyId;

  EmergencyController alerts() => services.emergencies;

  setUp(() async {
    server = FakeSyncServer()
      ..config = {
        'facilities': <Object>[],
        'escalationContact': {
          'supervisorPhone': '0000-5550001',
          'secondaryName': 'Synthetic DHQ',
          'secondaryPhone': '0000-5550002',
          'escalateAfterMinutes': 10,
        },
        'campaigns': <Object>[],
        'clinicalRules': null,
      };
    phone = FakeAlertChannels();
    dialer = FakeDialer();
    now = DateTime.utc(2026, 12, 27, 9, 30);
    services = testServices(server, AppSettings(), null, null, dialer, () => now, null, null, phone);
    await services.settings.setLocale(AppSettings.english);
    await activateApp(services, server);
    await services.autoSync.run(); // brings the escalation contact
    pregnancyId = await registerWoman(services);
  });
  tearDown(() => services.dispose());

  Future<EmergencyCase> emergency({bool gps = true}) async {
    final visit = await saveVisit(services, pregnancyId, severeHeadache: true, at: now);
    final id = await alerts().start(visit.id);
    return alerts().find(id!)!;
  }

  Future<List<LocalAlertAttempt>> attempts() => services.db.select(services.db.alertAttempts).get();
  Future<LocalEmergencyAlert> stored() => services.db.select(services.db.emergencyAlerts).getSingle();

  test('only a rule-based Emergency makes an alert, in the same step as its visit, and rings once', () async {
    final calm = await saveVisit(services, pregnancyId, systolic: 150, diastolic: 95, at: now);
    expect(await alerts().start(calm.id), isNull);
    expect(phone.alarms, 0);

    final open = await emergency();
    expect(phone.alarms, 1);
    expect((open.alert.raisedAt.toUtc(), open.alert.visitRecordedAt.toUtc()), (now, now));
    expect(open.isDelivered, isFalse);
    expect(phone.messages, isEmpty, reason: 'nothing is sent until she taps');
    expect(phone.calls, isEmpty);

    await services.db.customStatement('''
      CREATE TRIGGER reject_alert BEFORE INSERT ON emergency_alerts BEGIN SELECT RAISE(ABORT, 'full'); END
    ''');
    final visits = (await services.db.select(services.db.visits).get()).length;
    await expectLater(saveVisit(services, pregnancyId, at: now), throwsA(anything));
    expect(await services.db.select(services.db.visits).get(), hasLength(visits), reason: 'an Emergency never loses its alert');
  });

  test('Internet: the alert and its parents go before older records, and the receipt confirms the option', () async {
    for (var i = 0; i < 3; i++) {
      await services.households.create(village: 'Earlier $i');
    }
    final open = await emergency();
    server.pushedBatches.clear();
    now = now.add(const Duration(seconds: 40));
    await alerts().sendByInternet(open.alert.id);

    expect([for (final r in server.pushedBatches.first) r['table']], [
      'households', 'women', 'pregnancies', 'visits', 'risk_assessments', 'emergency_alerts',
    ]);
    expect(server.pushedBatches, hasLength(1), reason: 'the rest of the queue does not delay the alert');
    expect(server.raised, contains(open.alert.id));
    final [attempt] = await attempts();
    expect((attempt.channel, attempt.status, attempt.confirmation), ('internet', 'sent', 'automatic'));
    expect((await stored()).escalationSeconds, 40);
    expect(alerts().find(open.alert.id)!.isDelivered, isTrue);
  });

  test('her earlier visits that still wait go with the alert, so the trend keeps its order (LI-7)', () async {
    final earlier = await saveVisit(services, pregnancyId, systolic: 118, diastolic: 76, at: now);
    final open = await emergency();
    await alerts().sendByInternet(open.alert.id);
    expect(
      [for (final r in server.pushedBatches.last) if (r['table'] == 'visits') r['id']],
      [earlier.id, open.visit.id],
    );
  });

  test('Internet without a receipt is Failed, can be tried again, and never blocks SMS or Call', () async {
    final open = await emergency();
    server.offline = true;
    await alerts().sendByInternet(open.alert.id);
    expect((await attempts()).single.status, 'failed');
    expect(await alerts().sendBySms(open.alert.id), isNull);
    expect(await alerts().call(open.alert.id), isNull);
    expect(phone.messages.single.number, '00005550001');
    expect(phone.calls, ['00005550001']);
    server.offline = false;
    await alerts().sendByInternet(open.alert.id);
    expect(alerts().find(open.alert.id)!.last('internet')!.status, 'sent');
  });

  test('the SMS has the patient ID, LHW, area, signs and a map link, never her name', () async {
    final open = await emergency();
    await alerts().sendBySms(open.alert.id);
    final text = phone.messages.single.text;
    expect(text, contains(open.woman!.patientCode));
    expect(text, contains('Demo LHW, Demo Area 1'));
    expect(text, contains('Very high blood pressure: 170/112'));
    expect(text, contains('https://maps.google.com/?q=33.600000,73.000000'));
    expect(text, isNot(contains('Synthetic Woman')));
    expect(text.codeUnits.every((c) => c < 128), isTrue, reason: 'plain characters keep an English SMS short');
    await services.settings.setLocale(AppSettings.urdu);
    expect(await alerts().smsText(open), contains('خطرے کی علامات'));
  });

  test('without a saved home location the SMS uses the phone\'s GPS', () async {
    pregnancyId = await registerWoman(services, gps: false);
    final open = await emergency();
    await Future<void>.delayed(Duration.zero);
    expect(await alerts().smsText(open), contains('q=33.684412,73.047912'));
  });

  test('an SMS counts as delivered only after the phone\'s report; a failed one can be sent again', () async {
    final open = await emergency();
    final id = open.alert.id;
    await alerts().sendBySms(id);
    expect(alerts().find(id)!.isDelivered, isFalse);
    phone.report(SmsReport.failed);
    await pumpEventQueue();
    expect(alerts().find(id)!.last('sms')!.status, 'failed');

    await alerts().sendBySms(id);
    phone.report(SmsReport.sent);
    await pumpEventQueue();
    expect(alerts().find(id)!.isDelivered, isTrue);
    phone.report(SmsReport.delivered);
    await pumpEventQueue();
    final [first, second] = await attempts();
    expect((first.status, first.confirmation), ('failed', null));
    expect((second.status, second.confirmation), ('delivered', 'automatic'));
  });

  test('a report that comes while the app is locked is saved at the next unlock', () async {
    final open = await emergency();
    await alerts().sendBySms(open.alert.id);
    services.session.lock();
    await services.session.closed;
    phone.report(SmsReport.sent);
    await services.session.unlock(testPin);
    await alerts().refresh();
    expect(alerts().find(open.alert.id)!.last('sms')!.confirmation, 'automatic');
  });

  test('without the permissions the SMS app and the dialer open, and she confirms herself', () async {
    phone
      ..smsAllowed = false
      ..callAllowed = false;
    final open = await emergency();
    final id = open.alert.id;
    await alerts().sendBySms(id);
    final sms = alerts().find(id)!.last('sms')!;
    expect(alerts().isWaitingForReport(sms.id), isFalse);
    expect(alerts().find(id)!.isDelivered, isFalse);
    await alerts().confirmSms(sms.id);
    expect(alerts().find(id)!.last('sms')!.confirmation, 'manual');
    await alerts().call(id);
    expect(dialer.dialled, ['00005550001']);
  });

  test('Send all uses what is usable and marks the rest Not available', () async {
    final open = await emergency();
    phone.cellular = false;
    await alerts().sendAll(open.alert.id);
    await pumpEventQueue(times: 200);
    final found = alerts().find(open.alert.id)!;
    expect(found.last('sms')!.status, 'not_available');
    expect(found.last('call')!.status, 'not_available');
    expect([...phone.messages, ...phone.calls], isEmpty);

    phone.cellular = true;
    await alerts().sendAll(open.alert.id);
    expect(phone.messages, hasLength(1));
    expect(phone.calls, hasLength(1));
  });

  test('without a number the app says so instead of failing silently', () async {
    server.config = {...server.config, 'escalationContact': null};
    server.supervisors = [];
    await services.autoSync.run();
    final open = await emergency();
    expect(await alerts().call(open.alert.id), AlertProblem.noNumber);
    expect(await alerts().sendBySms(open.alert.id, to: AlertRecipient.secondary), AlertProblem.noNumber);
    expect(alerts().contacts.escalation.minutes, 15, reason: 'the default limit');
  });

  test('the timer runs from the alert, notifies at the limit and never contacts the secondary contact itself', () async {
    final open = await emergency();
    final id = open.alert.id;
    expect(phone.notifications.values.single.toUtc(), now.add(const Duration(minutes: 10)));
    expect(alerts().isOverdue(alerts().find(id)!), isFalse);

    now = now.add(const Duration(minutes: 12));
    await alerts().refresh();
    expect(alerts().isOverdue(alerts().find(id)!), isTrue);
    expect((await stored()).escalationPromptedAt, open.alert.raisedAt.add(const Duration(minutes: 10)));
    expect([...phone.messages, ...phone.calls], isEmpty);

    await alerts().sendBySms(id, to: AlertRecipient.secondary);
    await alerts().call(id, to: AlertRecipient.secondary);
    expect(phone.messages.single.number, '00005550002');
    expect(phone.calls, ['00005550002']);
    expect([for (final a in await attempts()) a.recipient], ['secondary', 'secondary']);
  });

  test('the supervisor\'s acknowledgement stops the timer; offline the last status stays', () async {
    final open = await emergency();
    final id = open.alert.id;
    await alerts().sendByInternet(id);
    server.offline = true;
    now = now.add(const Duration(seconds: 30));
    await alerts().checkNow();
    expect(alerts().find(id)!.alert.statusCheckedAt!.toUtc(), now.subtract(const Duration(seconds: 30)));
    server
      ..offline = false
      ..acknowledge(id);
    await alerts().checkNow();
    expect(alerts().find(id)!.acknowledgement!.method, 'dashboard');
    expect(phone.notifications, isEmpty);
    now = now.add(const Duration(minutes: 30));
    expect(alerts().isOverdue(alerts().find(id)!), isFalse);
    server.requests.clear();
    await alerts().checkNow();
    expect(server.requests, isEmpty, reason: 'nothing left to ask');
  });

  test('"Supervisor reached" is an acknowledgement and confirms the call', () async {
    final open = await emergency();
    final id = open.alert.id;
    await alerts().call(id);
    expect(alerts().find(id)!.isDelivered, isFalse);
    await alerts().supervisorReached(id);
    final found = alerts().find(id)!;
    expect(found.acknowledgement!.method, 'supervisor_reached');
    expect(found.last('call')!.confirmation, 'manual');
    expect(phone.notifications, isEmpty);
  });

  test('a corrected value runs the rules again: still an Emergency stays open, otherwise it closes with the reason', () async {
    final open = await emergency();
    final id = open.alert.id;
    expect(await alerts().correct(id, VisitInput.corrected(open.visit, systolicBpMmhg: 165), CloseReason.valueCorrected), isFalse);
    expect(alerts().find(id)!.visit.systolicBpMmhg, 165);

    final input = VisitInput.corrected(alerts().find(id)!.visit, systolicBpMmhg: 117, diastolicBpMmhg: 72);
    expect(await alerts().correct(id, input, CloseReason.valueCorrected), isTrue);
    expect(alerts().open, isEmpty);
    expect((await stored()).closeReason, 'value_corrected');
    expect(phone.notifications, isEmpty);
    final risk = (await services.data.risks.forVisit(open.visit.id))!;
    expect((risk.assessment.isEmergency, risk.assessment.level), (false, RiskLevel.green));
    expect(await services.db.select(services.db.riskAssessments).get(), hasLength(1), reason: 'the same record, edited');
  });

  test('an offline emergency syncs its full history afterwards', () async {
    server.offline = true;
    final open = await emergency();
    final id = open.alert.id;
    await alerts().sendBySms(id);
    phone.report(SmsReport.sent);
    await pumpEventQueue();
    await alerts().call(id, to: AlertRecipient.secondary);
    await alerts().close(id, CloseReason.supervisorReached);
    expect(alerts().open, isEmpty);

    server.offline = false;
    await services.updateJourneys(); // the ANC plan of the registration goes with it (M6)
    await services.autoSync.run();
    Map<String, dynamic> data(String table) =>
        server.records.values.firstWhere((r) => r['table'] == table)['data'] as Map<String, dynamic>;
    expect(data('emergency_alerts'), allOf(
      containsPair('closeReason', 'supervisor_reached'),
      containsPair('visitRecordedAt', open.visit.visitedAt.toUtc().toIso8601String()),
      containsPair('escalationSeconds', 0),
    ));
    expect(data('alert_acknowledgements')['method'], 'supervisor_reached');
    expect(server.records.values.where((r) => r['table'] == 'alert_attempts'), hasLength(2));
    expect(await services.db.pendingCount(), 0);

    // On a new phone it comes back as it was.
    await services.db.delete(services.db.alertAttempts).go();
    await services.db.delete(services.db.alertAcknowledgements).go();
    await services.db.delete(services.db.emergencyAlerts).go();
    await services.db.delete(services.db.syncState).go();
    await services.autoSync.run();
    expect((await stored()).closeReason, 'supervisor_reached');
    expect(await attempts(), hasLength(2));
  });
}
