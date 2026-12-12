import 'dart:convert';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mediqore/auth/local_account.dart';
import 'package:mediqore/data/app_database.dart';
import 'package:mediqore/data/household_repository.dart';
import 'package:mediqore/data/patient_repository.dart';

const lhw = SessionUser(
  id: 'user-1',
  username: 'lhw.demo',
  role: 'lhw',
  fullName: 'Demo LHW',
  lhwCode: 'LHW-DEMO-001',
  areaId: 'area-1',
  areaName: 'Demo Area 1',
);

RegistrationInput input({
  String name = 'Synthetic Woman',
  String? village = 'Dhok Syedan',
  String? householdId,
  String? husbandName,
  double? latitude = 33.6844,
  double? longitude = 73.0479,
}) =>
    RegistrationInput(
      name: name,
      age: 26,
      husbandName: husbandName,
      contactNumber: '03001234567',
      pregnancyMonth: 3,
      householdId: householdId,
      village: village,
      address: 'House 12',
      latitude: latitude,
      longitude: longitude,
      previousPregnancies: 2,
      previousCSections: 1,
      knownConditions: 'Asthma',
    );

void main() {
  late AppDatabase db;
  late PatientRepository patients;

  setUp(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    db = AppDatabase(NativeDatabase.memory());
    patients = PatientRepository(db, clock: () => DateTime(2026, 10, 4, 10, 30));
  });
  tearDown(() => db.close());

  Future<List<Map<String, dynamic>>> queued() async {
    final entries = await (db.select(db.outbox)..orderBy([(o) => OrderingTerm.asc(o.id)])).get();
    return [for (final e in entries) jsonDecode(e.payload) as Map<String, dynamic>];
  }

  group('register (M2 FE-1, FE-2, FE-3)', () {
    test('saves the household, woman, pregnancy file and history with their outbox entries, parents first', () async {
      final woman = await patients.register(input(), by: lhw);

      expect(woman.patientCode, 'LHW-DEMO-001-0001');
      final outbox = await queued();
      expect(outbox.map((p) => p['table']), ['households', 'women', 'pregnancies', 'obstetric_history']);
      expect(outbox.map((p) => p['areaId']).toSet(), {'area-1'}, reason: 'each record carries the area it was made in');
      final [household, womanPayload, pregnancy, history] = outbox;
      expect(household['data'], containsPair('village', 'Dhok Syedan'));
      expect(household['data'], containsPair('latitude', 33.6844));
      expect(womanPayload['data'], {
        'householdId': household['id'],
        'patientCode': 'LHW-DEMO-001-0001',
        'name': 'Synthetic Woman',
        'age': 26,
        'husbandName': null,
        'contactNumber': '03001234567',
      });
      expect(pregnancy['data'], {
        'womanId': woman.id,
        'registeredOn': '2026-10-04',
        'pregnancyMonthAtRegistration': 3,
        'status': 'active',
        'closedOn': null,
      });
      expect(history['data'], {
        'womanId': woman.id,
        'previousPregnancies': 2,
        'previousCSections': 1,
        'stillbirths': 0,
        'knownConditions': 'Asthma',
      });
      expect(await db.pendingCount(), 4);
    });

    test('counts registrations separately even when their writes have the same timestamp', () async {
      final first = await patients.register(input(), by: lhw);
      await patients.register(input(name: 'Second woman', householdId: first.householdId), by: lhw);
      expect(await db.pendingSaveCount(), 2);

      // Simulate the first upload accepting the registration but leaving its history pending.
      await (db.delete(db.outbox)
            ..where((row) => row.entityTable.isIn(['households', 'women', 'pregnancies'])))
          .go();
      expect(await db.pendingSaveCount(), 2);
    });

    test('groups a registration queued by an older app', () async {
      final first = await patients.register(input(), by: lhw);
      await patients.register(input(name: 'Second woman', householdId: first.householdId), by: lhw);
      await db.customStatement(r"UPDATE outbox SET payload = json_remove(payload, '$._localSaveGroup')");
      expect(await db.pendingCount(), 7);
      expect(await db.pendingSaveCount(), 2);
    });

    test('opens a later pregnancy for the same woman and updates her existing history once', () async {
      final woman = await patients.register(input(), by: lhw);
      final before = (await patients.file(woman.id))!;
      final later = PregnancyInput(pregnancyMonth: 2, previousPregnancies: 3, previousCSections: 1);

      await expectLater(patients.startPregnancy(woman.id, later, by: lhw), throwsStateError);
      await db.update(db.pregnancies).replace(before.pregnancy!.copyWith(status: 'closed'));
      await patients.startPregnancy(woman.id, later, by: lhw);
      await expectLater(patients.startPregnancy(woman.id, later, by: lhw), throwsStateError);

      final after = (await patients.file(woman.id))!;
      expect(after.woman, before.woman);
      expect(after.pregnancy!.id, isNot(before.pregnancy!.id));
      expect(after.pregnancy!.womanId, woman.id);
      expect(after.pregnancies.map((p) => p.id), [after.pregnancy!.id, before.pregnancy!.id]);
      expect(after.history!.id, before.history!.id);
      expect(after.history!.previousPregnancies, 3);
      expect((await db.select(db.pregnancies).get()).map((p) => p.status), ['closed', 'active']);
      expect((await db.select(db.obstetricHistory).get()).length, 1);
      expect((await queued()).where((p) => p['table'] == 'pregnancies').length, 2);
    });

    test('uses the accepted pregnancy when another device won the same active slot', () async {
      final woman = await patients.register(input(), by: lhw);
      final file = (await patients.file(woman.id))!;
      final local = file.pregnancy!;
      final accepted = local.copyWith(id: 'accepted-pregnancy', serverSeq: const Value(25));
      await db.into(db.pregnancies).insert(accepted);
      await (db.update(db.outbox)..where((row) => row.recordId.equals(local.id))).write(
        const OutboxCompanion(lastError: Value('ACTIVE_PREGNANCY_EXISTS')),
      );

      final updated = (await patients.file(woman.id))!;
      expect(updated.pregnancy!.id, accepted.id);
      expect(updated.syncStatus, SyncStatus.refused);
      expect((await patients.list()).single.pregnancy!.id, accepted.id);
      expect((await db.select(db.pregnancies).get()).length, 2, reason: 'do not discard the refused offline record');
    });

    test('rejects a stale Patient ID preview without writing a duplicate registration', () async {
      final preview = await patients.nextPatientCode(lhw);
      await patients.register(input(name: 'Other Woman'), by: lhw, expectedCode: preview);

      await expectLater(
        patients.register(input(), by: lhw, expectedCode: preview),
        throwsA(isA<PatientCodeChanged>().having((error) => error.code, 'code', 'LHW-DEMO-001-0002')),
      );
      expect(await db.pendingCount(), 4);
      expect(await patients.nextPatientCode(lhw), 'LHW-DEMO-001-0002');
    });

    test('refuses to link a registration to a household from another area', () async {
      final home = await HouseholdRepository(db).create(village: 'Different village', areaId: 'area-2');

      await expectLater(patients.register(input(householdId: home.id), by: lhw), throwsStateError);
      expect(await patients.list(), isEmpty);
      expect(await db.pendingCount(), 1);
    });

    test('numbers patients one after another on this phone', () async {
      final first = await patients.register(input(), by: lhw);
      final second = await patients.register(input(name: 'Second'), by: lhw);

      expect([first.patientCode, second.patientCode], ['LHW-DEMO-001-0001', 'LHW-DEMO-001-0002']);
    });

    test('continues after the highest number the server knows, and after any ID already on the phone', () async {
      await db.raisePatientCounter(41);
      expect((await patients.register(input(), by: lhw)).patientCode, 'LHW-DEMO-001-0042');

      // A pulled record from another phone of the same LHW with a higher number.
      await db.into(db.women).insert(WomenCompanion.insert(
            id: 'pulled',
            createdOnDevice: DateTime.utc(2026),
            householdId: 'h',
            patientCode: 'LHW-DEMO-001-0057',
            name: 'Pulled',
          ));
      // Another LHW's code that starts the same way does not count.
      await db.into(db.women).insert(WomenCompanion.insert(
            id: 'other',
            createdOnDevice: DateTime.utc(2026),
            householdId: 'h',
            patientCode: 'LHW-DEMO-0010-0999',
            name: 'Other',
          ));
      expect((await patients.register(input(), by: lhw)).patientCode, 'LHW-DEMO-001-0058');

      // A lower number from the server never lowers the counter.
      await db.raisePatientCounter(3);
      expect((await patients.register(input(), by: lhw)).patientCode, 'LHW-DEMO-001-0059');
    });

    test('puts a second woman in the home of one already registered', () async {
      final first = await patients.register(input(), by: lhw);

      final second = await patients.register(input(name: 'Sister-in-law', householdId: first.householdId, village: null), by: lhw);

      expect(second.householdId, first.householdId);
      expect(await HouseholdRepository(db).all(), hasLength(1));
      expect((await queued()).where((p) => p['table'] == 'households'), hasLength(1));
    });

    test('is only for an LHW, and saves nothing otherwise', () async {
      const supervisor = SessionUser(id: 's', username: 's', role: 'supervisor', fullName: 'S');

      await expectLater(patients.register(input(), by: supervisor), throwsStateError);

      expect(await queued(), isEmpty);
      expect(await db.select(db.women).get(), isEmpty);
    });
  });

  group('list (M2 FE-3: area search, sorted by village)', () {
    setUp(() async {
      await patients.register(input(name: 'Zainab', village: 'Chak Beli', husbandName: 'Imran'), by: lhw);
      await patients.register(input(name: 'Amina', village: 'Dhok Syedan'), by: lhw);
      await patients.register(input(name: 'Bushra', village: 'Chak Beli'), by: lhw);
      await patients.register(input(name: 'Kiran', village: null), by: lhw);
    });

    test('search results omit another area while preserving its local records for sync', () async {
      final woman = (await patients.list(search: 'Zainab')).single.woman;
      await db.update(db.women).replace(woman.copyWith(areaId: const Value('previous-area')));

      expect(await patients.list(search: 'Zainab', areaId: lhw.areaId), isEmpty);
      expect(await patients.sameWoman(name: 'Zainab', age: 26, areaId: lhw.areaId), isEmpty);
      expect(await patients.sameWoman(name: 'Zainab', age: 26, areaId: 'previous-area'), hasLength(1));
      expect(await patients.list(search: 'Zainab', areaId: 'previous-area'), hasLength(1));
    });

    test('sorts by village, then by name, with no village last', () async {
      final list = await patients.list();

      expect(list.map((p) => '${p.village}/${p.woman.name}'),
          ['Chak Beli/Bushra', 'Chak Beli/Zainab', 'Dhok Syedan/Amina', 'null/Kiran']);
      expect(list.first.pregnancy?.pregnancyMonthAtRegistration, 3);
      expect(list.map((p) => p.syncStatus).toSet(), {SyncStatus.waiting});
    });

    test('finds by part of a name, patient ID, husband or village, ignoring case', () async {
      Future<List<String>> names(String search) async => [for (final p in await patients.list(search: search)) p.woman.name];

      expect(await names('zAIN'), ['Zainab']);
      expect(await names('0002'), ['Amina']);
      expect(await names('imran'), ['Zainab']);
      expect(await names('chak'), ['Bushra', 'Zainab']);
      expect(await names('nobody'), isEmpty);
    });

    test('shows which women the server has, is waiting for, or refused', () async {
      final [bushra, zainab, ..._] = await patients.list();
      await (db.delete(db.outbox)..where((o) => o.recordId.isIn([bushra.woman.id, bushra.pregnancy!.id]))).go();
      await (db.update(db.outbox)..where((o) => o.recordId.equals(zainab.woman.id)))
          .write(const OutboxCompanion(lastError: Value('DUPLICATE_PATIENT_ID')));

      final statuses = {for (final p in await patients.list()) p.woman.name: p.syncStatus};

      expect(statuses['Bushra'], SyncStatus.synced);
      expect(statuses['Zainab'], SyncStatus.refused);
      expect(statuses['Amina'], SyncStatus.waiting);
    });
  });

  test('sorts by estimated distance from the LHW, nearest first, homes without GPS last (M2 FE-3)', () async {
    // About 1.1 km, 5.6 km and 11 km north of the LHW.
    await patients.register(input(name: 'Far', village: 'A', latitude: 33.70, longitude: 73.00), by: lhw);
    await patients.register(input(name: 'No GPS', village: 'A', latitude: null, longitude: null), by: lhw);
    await patients.register(input(name: 'Near', village: 'B', latitude: 33.61, longitude: 73.00), by: lhw);
    await patients.register(input(name: 'Middle', village: 'C', latitude: 33.65, longitude: 73.00), by: lhw);

    final list = await patients.list(near: (latitude: 33.60, longitude: 73.00));

    expect(list.map((p) => p.woman.name), ['Near', 'Middle', 'Far', 'No GPS']);
    expect(list[0].distanceKm, closeTo(1.11, 0.01));
    expect(list[2].distanceKm, closeTo(11.12, 0.02));
    expect(list[3].distanceKm, isNull);
    expect((await patients.list()).every((p) => p.distanceKm == null), isTrue, reason: 'only when sorted by distance');
  });

  test('file() returns the whole pregnancy file', () async {
    final woman = await patients.register(input(), by: lhw);

    final file = (await patients.file(woman.id))!;

    expect(file.woman.patientCode, 'LHW-DEMO-001-0001');
    expect(file.household?.village, 'Dhok Syedan');
    expect(file.pregnancy?.registeredOn, '2026-10-04');
    expect(file.history?.previousCSections, 1);
    expect(await patients.file('missing'), isNull);
  });

  test('recording the home location later queues the household again (M2 FE-3)', () async {
    final woman = await patients.register(input(latitude: null, longitude: null), by: lhw);
    await db.delete(db.outbox).go(); // already synced

    await HouseholdRepository(db).setLocation(woman.householdId, latitude: 33.7, longitude: 73.1);

    final [payload] = await queued();
    expect(payload['table'], 'households');
    expect(payload['areaId'], 'area-1');
    expect(payload['data'], containsPair('latitude', 33.7));
  });
}
