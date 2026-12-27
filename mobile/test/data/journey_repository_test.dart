import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:mediqore/app_services.dart';
import 'package:mediqore/clinical/gestational_age.dart';
import 'package:mediqore/clinical/pregnancy_rules.dart';
import 'package:mediqore/data/app_database.dart';
import 'package:mediqore/data/field_record_store.dart';
import 'package:mediqore/data/journey_repository.dart';
import 'package:mediqore/data/patient_repository.dart';
import 'package:mediqore/data/polio_models.dart';
import 'package:mediqore/data/visit_repository.dart';
import 'package:mediqore/records/report_values.dart';

import '../helpers.dart';
import '../support/fake_alert_channels.dart';
import '../support/fake_report_scanner.dart';
import '../support/fake_sync_server.dart';

int _visitNumber(Map<String, dynamic> record) => (record['data'] as Map)['visitNumber'] as int? ?? 0;

/// M6 FE-1 to FE-4 on the phone, offline, with the sync of its records. All records are synthetic.
void main() {
  late FakeSyncServer server;
  late FakeAlertChannels phone;
  late AppServices services;
  late DateTime now;
  late LocalWoman woman;
  late LocalPregnancy pregnancy;

  JourneyRepository journeys() => services.data.journeys;
  Future<PregnancyJourney> journey() => journeys().of(pregnancy, clinicalRules);
  DateTime day(String text) => DateTime.parse('${text}T00:00:00Z');

  Future<void> register({String edd = '2027-02-23'}) async {
    woman = await services.patients.register(
      RegistrationInput(
        name: 'Synthetic Woman', age: 26, pregnancyMonth: 5, village: 'Test village',
        estimatedDeliveryDate: day(edd), eddBasis: EddBasis.edd, reportedEdd: day(edd),
      ),
      by: services.session.user!,
    );
    pregnancy = (await services.patients.file(woman.id))!.pregnancy!;
    await services.updateJourneys();
  }

  Future<LocalVisit> visit({int systolic = 118, double? sugar}) async {
    final saved = await services.visits.record(
      VisitInput(
        pregnancyId: pregnancy.id, systolicBpMmhg: systolic, diastolicBpMmhg: 76, pulseBpm: 80, bloodSugarValue: sugar,
        bloodSugarUnit: sugar == null ? null : 'mmol_l', bloodSugarMeasuredOn: sugar == null ? null : '2026-10-06',
        bloodSugarSource: sugar == null ? null : 'glucometer',
      ),
      by: services.session.user!,
      visitedAt: now,
    );
    await services.updateJourneys();
    return saved;
  }

  Future<List<Map<String, dynamic>>> queued(String table) async => [
    for (final row in await (services.db.select(services.db.outbox)..where((o) => o.entityTable.equals(table))).get())
      jsonDecode(row.payload) as Map<String, dynamic>,
  ]..sort((a, b) => _visitNumber(a).compareTo(_visitNumber(b)));

  setUp(() async {
    now = DateTime.utc(2026, 10, 6, 6); // 20 weeks before the delivery date
    server = FakeSyncServer();
    phone = FakeAlertChannels();
    services = testServices(server, null, null, null, null, () => now, null, null, phone);
    await activateApp(services, server);
  });
  tearDown(() => services.dispose());

  test('registration plans the ANC contacts and the first TT dose, once (FE-1)', () async {
    await register();
    await services.updateJourneys();
    final plan = await journey();
    expect([for (final c in plan.contacts) (c.week, c.dueOn)].take(2), [(20, day('2026-10-06')), (26, day('2026-11-17'))]);
    expect(plan.contacts, hasLength(7), reason: 'week 12 had passed');
    expect(plan.contacts.every((c) => c.state == AncState.upcoming), isTrue);
    expect(plan.doses, [(number: 1, dueOn: day('2026-10-06'), givenOn: null)]);
    expect(await queued('anc_schedule'), hasLength(7));
    expect((await queued('anc_schedule')).first['data'],
        {'pregnancyId': pregnancy.id, 'visitNumber': 2, 'dueOn': '2026-10-06', 'completedVisitId': null});
  });

  test('a visit completes its contact, a passed date is missed and is listed, longest overdue first (FE-1)', () async {
    await register();
    final first = await visit();
    expect((await journey()).contacts.first.state, AncState.completed);
    expect((await queued('anc_schedule')).first['data'], containsPair('completedVisitId', first.id));
    expect(await journeys().missed(clinicalRules, 'area-1'), isEmpty);

    now = DateTime.utc(2026, 11, 18, 6);
    expect((await journey()).contacts[1].state, AncState.missed);
    final missed = (await journeys().missed(clinicalRules, 'area-1')).single;
    expect((missed.woman.id, missed.week, missed.dueOn), (woman.id, 26, day('2026-11-17')));
    expect((await journey()).ancPercent, 50);

    await visit(); // late, but before the next contact's window
    expect((await journey()).contacts[1].state, AncState.completed);
    expect(await journeys().missed(clinicalRules, 'area-1'), isEmpty);
  });

  test('the phone reminds her two days before each contact, without a name, and stops when the file closes (FE-1)', () async {
    await register();
    await visit();
    expect(phone.reminders, hasLength(1), reason: 'only the next 60 days');
    final reminder = phone.reminders.first;
    expect((reminder.at.month, reminder.at.day, reminder.at.hour), (11, 15, 8));
    expect('${reminder.title} ${reminder.body}', isNot(contains('Synthetic')));
    await journeys().recordOutcome(pregnancy,
        type: OutcomeType.movedOut, on: now, woman: woman, rules: clinicalRules, by: services.session.user!);
    await services.updateJourneys();
    expect(phone.reminders, isEmpty);
  });

  test('a TT dose keeps the shortest interval and plans the next one (FE-1)', () async {
    await register();
    final by = services.session.user!;
    await journeys().recordDose(pregnancy, 1, now, rules: clinicalRules, by: by);
    expect((await journey()).doses, [
      (number: 1, dueOn: null, givenOn: day('2026-10-06')),
      (number: 2, dueOn: day('2026-11-03'), givenOn: null),
    ]);
    now = DateTime.utc(2026, 11, 4, 6);
    await expectLater(
        journeys().recordDose(pregnancy, 2, day('2026-11-02'), rules: clinicalRules, by: by), throwsArgumentError);
    await expectLater(
        journeys().recordDose(pregnancy, 2, day('2026-11-05'), rules: clinicalRules, by: by), throwsArgumentError);
    await journeys().recordDose(pregnancy, 2, day('2026-11-03'), rules: clinicalRules, by: by);
    expect((await journey()).doses.last, (number: 3, dueOn: day('2027-05-03'), givenOn: null));
  });

  test('supplement checks give the shares and the weighted score; asking again the same day corrects them (FE-1, FE-3)', () async {
    await register();
    final by = services.session.user!;
    expect((await journey()).compliance, isNull);
    await journeys().recordSupplements(pregnancy, iron: false, folicAcid: true, by: by);
    await journeys().recordSupplements(pregnancy, iron: true, folicAcid: true, by: by);
    expect(await queued('supplement_logs'), hasLength(2));
    now = now.add(const Duration(days: 1));
    await journeys().recordSupplements(pregnancy, iron: false, folicAcid: true, by: by);
    final result = await journey();
    expect((result.ironPercent, result.folicAcidPercent, result.ancPercent), (50, 100, 0), reason: 'the first contact passed');
    expect(result.compliance, 45, reason: '0.3 × 50 + 0.3 × 100 + 0.4 × 0');
  });

  test('a verified report is saved with its image and the anaemia flag, and its image follows the data (FE-2)', () async {
    await register();
    await visit(sugar: 5.1);
    final values = ReportValues(measuredOn: day('2026-10-06'), haemoglobinGDl: 9.8, bloodSugarValue: 140, bloodSugarUnit: 'mg_dl');
    await journeys().saveReport(
      pregnancy, values,
      {
        'measuredOn': EntryConfidence.typed, 'haemoglobinGDl': EntryConfidence.high,
        'bloodSugarValue': EntryConfidence.uncertain, 'bloodSugarUnit': EntryConfidence.uncertain,
      },
      image: syntheticPicture, rules: clinicalRules, by: services.session.user!,
    );
    final result = await journey();
    expect(result.latestHaemoglobin!.values.haemoglobinGDl, 9.8);
    expect([for (final p in result.series['bloodSugarMmolL']!) (p.value, p.fromReport)], [(5.1, false), (7.8, true)]);
    expect(result.series['systolicBpMmhg'], hasLength(1), reason: 'the report had no blood pressure');
    final flag = await services.db.select(services.db.riskFlags).getSingle();
    expect((flag.flagKey, flag.riskAssessmentId), ('anaemia_hb_moderate', null));

    final id = result.reports.single.id;
    final document = (await queued('health_documents')).single['data'] as Map<String, dynamic>;
    expect(document, allOf(containsPair('verifiedHbGDl', 9.8), containsPair('hbMeasuredOn', '2026-10-06')));
    final waiting = await services.db.pendingCount();

    server.failImages = true;
    await services.session.sync();
    expect(waiting, greaterThan(1));
    expect(await services.db.pendingCount(), 1, reason: 'only the image is left');
    expect(await services.db.pendingSaveCount(), 1);
    server.failImages = false;
    await services.session.sync();
    expect(server.images[id], syntheticPicture);
    expect(await services.db.pendingCount(), 0);
    expect(server.requests.indexWhere((r) => r.contains('/image')), greaterThan(server.requests.indexOf('POST /sync/push')));
    expect(await journeys().reportImage(id), syntheticPicture, reason: 'still on the phone');
  });

  test('twins of a live birth give two child records and close the file; nothing else stays planned (FE-4)', () async {
    await register();
    await visit();
    now = DateTime.utc(2027, 2, 21, 6);
    await journeys().recordOutcome(
      pregnancy, type: OutcomeType.liveBirth, on: day('2027-02-20'), place: BirthPlace.facility, weeks: 39,
      babies: [(name: 'Baby 1', sex: ChildSex.female, birthWeightKg: 2.6), (name: 'Baby 2', sex: ChildSex.male, birthWeightKg: null)],
      woman: woman, rules: clinicalRules, by: services.session.user!,
    );
    pregnancy = (await services.patients.file(woman.id))!.pregnancies.single;
    expect((pregnancy.status, pregnancy.closedOn), ('closed', '2027-02-20'));
    final result = await journey();
    expect([for (final c in result.children) (c.name, c.caregiverName, c.dateOfBirth)],
        [('Baby 1', 'Synthetic Woman', day('2027-02-20')), ('Baby 2', 'Synthetic Woman', day('2027-02-20'))]);
    expect(result.outcome!.type, OutcomeType.liveBirth);
    expect(result.contacts.every((c) => c.dueOn.isBefore(day('2027-02-20'))), isTrue);
    expect(result.doses, isEmpty);
    expect(await journeys().missed(clinicalRules, 'area-1'), isEmpty);
    await expectLater(
      journeys().recordOutcome(pregnancy, type: OutcomeType.movedOut, on: now, woman: woman, rules: clinicalRules, by: services.session.user!),
      throwsStateError,
    );

    // The next day one twin has died: no campaign dose is due any more, and the birth details stay.
    final twin = result.children.first;
    await expectLater(journeys().recordChildDeath(twin.id, day('2027-02-19')), throwsArgumentError);
    await journeys().recordChildDeath(twin.id, now);
    final after = (await journey()).children.first;
    expect((after.status, after.eligibleOn(now)), ('deceased', false));
    final pushed = (await queued('children')).firstWhere((c) => c['id'] == twin.id)['data'] as Map<String, dynamic>;
    expect(pushed, allOf(containsPair('birthWeightKg', 2.6), containsPair('deceasedOn', '2027-02-21'), containsPair('source', 'outcome')));
  });

  test('a stillbirth, miscarriage or maternal death makes no child record; a maternal death needs review (FE-4)', () async {
    for (final type in [OutcomeType.stillbirth, OutcomeType.miscarriage, OutcomeType.maternalDeath]) {
      await register();
      await journeys().recordOutcome(pregnancy,
          type: type, on: now, place: BirthPlace.home, weeks: 20, woman: woman, rules: clinicalRules, by: services.session.user!);
      expect((await journey()).children, isEmpty);
      final outcome = [for (final o in await queued('pregnancy_outcomes')) o['data'] as Map<String, dynamic>]
          .singleWhere((o) => o['pregnancyId'] == pregnancy.id);
      expect((outcome['outcomeType'], outcome['needsReview']), (type.code, type == OutcomeType.maternalDeath));
    }
    expect(await queued('children'), isEmpty);
  });

  test('a journey from another phone is pulled, not planned a second time (M3 FE-2)', () async {
    await register();
    await visit();
    await services.session.sync();
    final contacts = server.records.values.where((r) => r['table'] == 'anc_schedule').length;
    await services.db.clearAreaData();
    await services.session.sync();
    await services.updateJourneys(afterSync: true);
    pregnancy = (await services.patients.file(woman.id))!.pregnancy!;
    final result = await journey();
    expect(result.contacts, hasLength(contacts));
    expect(result.contacts.first.state, AncState.completed);
    expect(await services.db.pendingCount(), 0);
  });

  test('a pregnancy from before this version gets its plan after a full sync (FE-1)', () async {
    await register();
    await services.session.sync();
    server.records.removeWhere((_, r) => r['table'] == 'anc_schedule' || r['table'] == 'tt_doses');
    await services.db.clearAreaData();
    await services.session.sync();
    expect(await services.db.fieldRecords.journey(FieldRecordStore.ancContacts, areaId: 'area-1'), hasLength(7));
    expect(await services.db.pendingCount(), greaterThan(0), reason: 'the plan goes up with the next sync');
  });
}
