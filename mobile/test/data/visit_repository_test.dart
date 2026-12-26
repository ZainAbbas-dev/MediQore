import 'dart:convert';

import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mediqore/auth/local_account.dart';
import 'package:mediqore/data/app_database.dart';
import 'package:mediqore/data/patient_repository.dart';
import 'package:mediqore/data/visit_repository.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  const lhw = SessionUser(
      id: 'user-1', username: 'lhw.demo', role: 'lhw', fullName: 'Demo LHW', lhwCode: 'LHW-DEMO-001', areaId: 'area-1');
  late AppDatabase db;
  late VisitRepository visits;
  var now = DateTime.utc(2026, 10, 4, 9, 15, 30, 250);

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    visits = VisitRepository(db, clock: () => now);
  });
  tearDown(() => db.close());

  test('an outbox write failure rolls back the visit and a later retry saves exactly once', () async {
    await db.customStatement('''
      CREATE TRIGGER reject_visit_outbox BEFORE INSERT ON outbox
      WHEN NEW.entity_table = 'visits'
      BEGIN SELECT RAISE(ABORT, 'simulated outbox write failure'); END
    ''');
    const input = VisitInput(pregnancyId: 'pregnancy-1', pulseBpm: 84);
    await expectLater(visits.record(input, by: lhw), throwsException);
    expect(await db.select(db.visits).get(), isEmpty);
    expect(await db.select(db.outbox).get(), isEmpty);

    await db.customStatement('DROP TRIGGER reject_visit_outbox');
    final saved = await visits.record(input, by: lhw);
    expect((await db.select(db.visits).getSingle()).id, saved.id);
    expect((await db.select(db.outbox).getSingle()).recordId, saved.id);
  });

  test('a visit is saved with its outbox entry, in the units and field names the server takes (M3 FE-1)', () async {
    final visit = await visits.record(
      const VisitInput(
        pregnancyId: 'pregnancy-1',
        systolicBpMmhg: 128,
        diastolicBpMmhg: 84,
        weightKg: 62.5,
        temperatureC: 37.2,
        pulseBpm: 88,
        bloodSugarValue: 97,
        bloodSugarUnit: 'mg_dl',
        bloodSugarMeasuredOn: '2026-10-03',
        bloodSugarSource: 'lab_report',
        bloodSugarFasting: true,
        fetalMovement: 'reduced',
        swelling: true,
        anaemiaSigns: 'severe',
        convulsions: false,
        severeHeadache: true,
        blurredVision: false,
        severeAbdominalPain: false,
        fastBreathing: false,
        feverWithWeakness: false,
      ),
      by: lhw,
    );

    final entry = await db.select(db.outbox).getSingle();
    expect((entry.entityTable, entry.recordId), ('visits', visit.id));
    final payload = jsonDecode(entry.payload) as Map<String, dynamic>;
    expect(payload, containsPair('areaId', 'area-1'));
    expect(payload['data'], {
      'pregnancyId': 'pregnancy-1',
      'visitedAt': '2026-10-04T09:15:30.000Z',
      'systolicBpMmhg': 128,
      'diastolicBpMmhg': 84,
      'weightKg': 62.5,
      'temperatureC': 37.2,
      'pulseBpm': 88,
      'bloodSugarValue': 97,
      'bloodSugarUnit': 'mg_dl',
      'bloodSugarMeasuredOn': '2026-10-03',
      'bloodSugarSource': 'lab_report',
      'bloodSugarFasting': true,
      'fetalMovement': 'reduced',
      'swelling': true,
      'bleeding': false,
      'fever': false,
      'anaemiaSigns': 'severe',
      'urineSymptoms': false,
      'convulsions': false,
      'severeHeadache': true,
      'blurredVision': false,
      'severeAbdominalPain': false,
      'fastBreathing': false,
      'feverWithWeakness': false,
    });
    expect(visit.createdBy, 'user-1');
    expect(visit.visitedAt, DateTime.utc(2026, 10, 4, 9, 15, 30), reason: 'whole seconds, as it reads back');
  });

  test('optional vitals are sent as null and the symptoms default to none', () async {
    await visits.record(const VisitInput(pregnancyId: 'pregnancy-1', systolicBpMmhg: 110, diastolicBpMmhg: 70), by: lhw);

    final data = (jsonDecode((await db.select(db.outbox).getSingle()).payload) as Map<String, dynamic>)['data'] as Map;
    expect(data['bloodSugarMmolL'], isNull);
    expect(data['fetalMovement'], isNull);
    expect(data['anaemiaSigns'], 'none');
    expect(data['convulsions'], isNull, reason: 'a question not asked');
  });

  test('blood sugar details are dropped without a blood sugar value', () async {
    await visits.record(
      const VisitInput(
        pregnancyId: 'pregnancy-1',
        bloodSugarUnit: 'mmol_l',
        bloodSugarMeasuredOn: '2026-10-03',
        bloodSugarSource: 'glucometer',
      ),
      by: lhw,
    );

    final data = (jsonDecode((await db.select(db.outbox).getSingle()).payload) as Map<String, dynamic>)['data'] as Map;
    expect([data['bloodSugarUnit'], data['bloodSugarMeasuredOn'], data['bloodSugarSource']], [null, null, null]);
  });

  test('lists the latest visit first by server number, never by the phone clock (LI-7), with each sync state', () async {
    // Saved with the phone clock going backwards: the order must not follow it.
    final waiting = await visits.record(const VisitInput(pregnancyId: 'p-1', systolicBpMmhg: 110, diastolicBpMmhg: 70), by: lhw);
    now = now.subtract(const Duration(days: 3));
    final refused = await visits.record(const VisitInput(pregnancyId: 'p-1', systolicBpMmhg: 112, diastolicBpMmhg: 70), by: lhw);
    final held = await visits.record(const VisitInput(pregnancyId: 'p-1', systolicBpMmhg: 114, diastolicBpMmhg: 70), by: lhw);
    await visits.record(const VisitInput(pregnancyId: 'other', systolicBpMmhg: 116, diastolicBpMmhg: 70), by: lhw);

    // A visit from another phone, numbered by the server.
    await db.into(db.visits).insert(LocalVisit(
          id: 'pulled',
          serverSeq: 7,
          createdOnDevice: now.add(const Duration(days: 30)),
          pregnancyId: 'p-1',
          visitedAt: now.add(const Duration(days: 30)),
          swelling: false,
          bleeding: false,
          fever: false,
          anaemiaSigns: 'none',
          urineSymptoms: false,
        ));
    await (db.update(db.outbox)..where((o) => o.recordId.equals(refused.id)))
        .write(const OutboxCompanion(lastError: Value('OUT_OF_AREA')));
    await (db.delete(db.outbox)..where((o) => o.recordId.equals(held.id))).go();
    await (db.update(db.visits)..where((v) => v.id.equals(held.id))).write(const VisitsCompanion(conflictId: Value('c-1')));

    final listed = await visits.forPregnancy('p-1');

    expect(listed.map((s) => s.visit.id), [held.id, refused.id, waiting.id, 'pulled']);
    expect(listed.map((s) => s.syncStatus), [SyncStatus.held, SyncStatus.refused, SyncStatus.waiting, SyncStatus.synced]);
  });

  test('recent() lists the latest visits on the phone with their woman, never by the phone clock (LI-7)', () async {
    final patients = PatientRepository(db);
    final woman = await patients.register(const RegistrationInput(name: 'Synthetic Woman', age: 26, pregnancyMonth: 3), by: lhw);
    final pregnancy = (await patients.file(woman.id))!.pregnancy!;
    LocalVisit pulled(String id, int seq) => LocalVisit(
          id: id,
          serverSeq: seq,
          createdOnDevice: now,
          pregnancyId: pregnancy.id,
          visitedAt: now.add(Duration(days: seq)),
          swelling: false,
          bleeding: false,
          fever: false,
          anaemiaSigns: 'none',
          urineSymptoms: false,
        );
    await db.into(db.visits).insert(pulled('older', 3));
    await db.into(db.visits).insert(pulled('newer', 9));
    final first = await visits.record(VisitInput(pregnancyId: pregnancy.id, systolicBpMmhg: 110, diastolicBpMmhg: 70), by: lhw);
    now = now.subtract(const Duration(days: 5)); // the clock goes back
    final second = await visits.record(VisitInput(pregnancyId: pregnancy.id, systolicBpMmhg: 112, diastolicBpMmhg: 70), by: lhw);

    final recent = await visits.recent(limit: 3);

    expect(recent.map((r) => r.summary.visit.id), [second.id, first.id, 'newer']);
    expect(recent.map((r) => r.woman?.name).toSet(), {'Synthetic Woman'});
    expect(recent.first.summary.syncStatus, SyncStatus.waiting);
    expect(recent.last.summary.syncStatus, SyncStatus.synced);
  });
}
