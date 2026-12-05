import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mediqore/auth/local_account.dart';
import 'package:mediqore/data/app_database.dart';
import 'package:mediqore/data/household_repository.dart';
import 'package:mediqore/data/polio_repository.dart';
import 'package:mediqore/sync/sync_api.dart';
import 'package:mediqore/sync/sync_service.dart';

import '../support/fake_sync_server.dart';

const lhw = SessionUser(id: 'user-1', username: 'lhw.demo', role: 'lhw', fullName: 'Synthetic LHW', areaId: 'area-1');
final firstDay = DateTime.utc(2026, 12, 1);
final lastDay = DateTime.utc(2026, 12, 7);
final round = PolioRound(id: 'round-1', name: 'Synthetic round', startsOn: firstDay, endsOn: lastDay);

Future<LocalHousehold> home(AppDatabase db, {String areaId = 'area-1'}) =>
    HouseholdRepository(db).create(householdNumber: 'Synthetic home', village: 'Test village', areaId: areaId, createdBy: lhw.id);

Future<PolioChild> child(PolioRepository repository, LocalHousehold household, String name, {DateTime? dob}) =>
    repository.addChild(
      user: lhw,
      householdId: household.id,
      name: name,
      sex: ChildSex.female,
      dateOfBirth: dob ?? DateTime.utc(2024, 1, 1),
    );

PolioOutcome outcome(PolioChild child, PolioChildStatus status, {PolioRefusalReason? reason}) =>
    PolioOutcome(childId: child.id, status: status, reason: reason);

Future<void> configure(AppDatabase db) => db.writeState(SyncService.configKey, jsonEncode({
      'campaigns': [
        {'id': 'ended', 'name': 'Ended', 'startsOn': '2026-11-25', 'endsOn': '2026-11-30'},
        {'id': round.id, 'name': round.name, 'startsOn': '2026-12-01', 'endsOn': '2026-12-07'},
        {'id': 'future', 'name': 'Future', 'startsOn': '2026-12-08', 'endsOn': '2026-12-15'},
      ],
    }));

void main() {
  late AppDatabase db;
  late PolioRepository repository;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    repository = PolioRepository(db, clock: () => DateTime.utc(2026, 11, 30, 20));
    await configure(db);
  });

  tearDown(() async => db.close());

  test('uses Pakistan campaign dates and includes children from birth until their fifth birthday', () async {
    expect((await repository.activeRounds()).single.id, round.id);
    expect((await repository.activeRounds(on: lastDay)).single.vaccineType, 'OPV');
    expect((await repository.activeRounds(on: DateTime.utc(2026, 12, 8))).single.id, 'future');

    final household = await home(db);
    await home(db, areaId: 'area-2');
    final newborn = await child(repository, household, 'Synthetic Newborn', dob: firstDay);
    final ageLimit = await child(repository, household, 'Synthetic Five', dob: DateTime.utc(2021, 12, 1));
    expect(await repository.households(lhw.areaId!), hasLength(1));
    expect((await repository.eligibleChildren(household.id, lhw.areaId!)).map((item) => item.id), [newborn.id]);
    expect(await repository.eligibleChildren(household.id, 'area-2'), isEmpty);
    expect(newborn.ageInMonths(firstDay), 0);
    expect(ageLimit.ageInMonths(firstDay), 60);
  });

  test('saves per-child outcomes, follows up within the round and queues repeated submissions once', () async {
    final household = await home(db);
    final given = await child(repository, household, 'Synthetic Given');
    final refused = await child(repository, household, 'Synthetic Refused');
    final absent = await child(repository, household, 'Synthetic Absent');

    final initial = [
      outcome(given, PolioChildStatus.vaccinated),
      outcome(refused, PolioChildStatus.refused, reason: PolioRefusalReason.misinformation),
      outcome(absent, PolioChildStatus.notAvailable),
    ];
    final recorded = await repository.saveVisit(user: lhw, round: round, householdId: household.id, outcomes: initial);
    expect(recorded.status, PolioHouseholdStatus.partiallyCovered);
    expect(recorded.childrenUnder5, 3);
    expect(recorded.childrenVaccinated, 1);
    final followUps = await repository.revisits(round.id, lhw.areaId!);
    expect(followUps.map((item) => item.child.id), unorderedEquals([refused.id, absent.id]));
    expect(followUps.every((item) => item.dueOn == DateTime.utc(2026, 12, 2)), isTrue);

    final duplicate = await repository.saveVisit(
      user: lhw, round: round, householdId: household.id, outcomes: initial.reversed.toList(),
    );
    expect(duplicate.id, recorded.id);

    final finalVisit = await repository.saveVisit(
      user: lhw,
      round: round,
      householdId: household.id,
      visitedOn: lastDay,
      outcomes: [for (final item in [given, refused, absent]) outcome(item, PolioChildStatus.vaccinated)],
    );
    expect(finalVisit.status, PolioHouseholdStatus.allVaccinated);
    expect((await repository.latestVisit(round.id, household.id, lhw.areaId!))?.id, finalVisit.id);
    expect(await repository.revisits(round.id, lhw.areaId!), isEmpty);
    final queue = await db.select(db.outbox).get();
    expect(queue.map((entry) => entry.entityTable), [
      'households', 'children', 'children', 'children', 'campaign_household_status', 'campaign_household_status',
    ]);
    final wire = jsonDecode(queue[4].payload) as Map<String, dynamic>;
    expect(wire['data']['visitedOn'], '2026-12-01');
    final byChild = {for (final data in wire['data']['outcomes'] as List) data['childId']: data};
    expect(byChild[refused.id], {'childId': refused.id, 'status': 'refused', 'reason': 'misinformation'});
    expect(byChild[absent.id], {'childId': absent.id, 'status': 'not_available'});
    expect(wire['operationId'], isNotEmpty);
  });

  test('validates refusal details, all eligible children and campaign dates before writing a visit', () async {
    final household = await home(db);
    final registered = await child(repository, household, 'Synthetic Child');
    await expectLater(repository.saveVisit(
      user: lhw, round: round, householdId: household.id, outcomes: [outcome(registered, PolioChildStatus.refused)],
    ), throwsArgumentError);
    await expectLater(
      repository.saveVisit(user: lhw, round: round, householdId: household.id, outcomes: []), throwsArgumentError,
    );
    await expectLater(repository.saveVisit(
      user: lhw, round: round, householdId: household.id, visitedOn: DateTime.utc(2026, 11, 30), outcomes: [],
    ), throwsArgumentError);
    expect(await repository.latestVisit(round.id, household.id, lhw.areaId!), isNull);
    expect(await db.pendingCount(), 2);
  });

  test('requires a manual explanation for Other and preserves it in offline visits', () async {
    final house = await home(db);
    final person = await child(repository, house, 'Synthetic Other');
    Future<PolioVisit> save(String text) => repository.saveVisit(
      user: lhw, round: round, householdId: house.id, outcomes: [
        PolioOutcome(childId: person.id, status: PolioChildStatus.refused, reason: PolioRefusalReason.other, reasonText: text),
      ],
    );

    await expectLater(save('   '), throwsArgumentError);
    final visit = await save('  Family asked for another visit  ');
    expect(visit.outcomes.single.reasonText, 'Family asked for another visit');
    final revisit = (await repository.revisits(round.id, lhw.areaId!)).single;
    expect(revisit.reasonText, 'Family asked for another visit');
    final pulled = PolioOutcome.fromJson({...visit.outcomes.single.toJson(), 'reason': null});
    expect(pulled.reason, PolioRefusalReason.other);
    expect(pulled.reasonText, revisit.reasonText);
  });

  test('handles no eligible children and caps a last-day revisit at the round end', () async {
    final empty = await home(db);
    final latest = await repository.saveVisit(user: lhw, round: round, householdId: empty.id, outcomes: []);
    expect(latest.status, PolioHouseholdStatus.noEligibleChild);

    final household = await home(db);
    final absent = await child(repository, household, 'Synthetic Absent');
    final refused = await child(repository, household, 'Synthetic Refused');
    final visit = await repository.saveVisit(
      user: lhw,
      round: round,
      householdId: household.id,
      visitedOn: lastDay,
      outcomes: [
        outcome(absent, PolioChildStatus.notAvailable),
        outcome(refused, PolioChildStatus.refused, reason: PolioRefusalReason.pastReaction),
      ],
    );
    expect(visit.status, PolioHouseholdStatus.refusal);
    final followUps = await repository.revisits(round.id, lhw.areaId!);
    expect(followUps, hasLength(2));
    expect(followUps.every((item) => item.dueOn == lastDay), isTrue);
  });

  test('syncs field records and checks routine, legacy campaign and pending local OPV', () async {
    final household = await home(db);
    final campaign = await child(repository, household, 'Synthetic Campaign');
    final routine = await child(repository, household, 'Synthetic Routine');
    final legacy = await child(repository, household, 'Synthetic Legacy');
    final missing = await child(repository, household, 'Synthetic Missing');
    await repository.saveVisit(
      user: lhw,
      round: round,
      householdId: household.id,
      outcomes: [
        outcome(campaign, PolioChildStatus.vaccinated),
        outcome(routine, PolioChildStatus.notAvailable),
        outcome(legacy, PolioChildStatus.notAvailable),
        outcome(missing, PolioChildStatus.notAvailable),
      ],
    );
    expect((await repository.noOpvChildren(lhw.areaId!)).map((item) => item.id), unorderedEquals([routine.id, legacy.id, missing.id]));

    final fake = FakeSyncServer()..activate('device-1');
    final api = SyncApi(client: fake.client);
    final tokens = await api.login(fake.username, fake.password, deviceId: 'device-1');
    final sync = SyncService(db: db, api: api, deviceId: 'device-1');
    await sync.push(tokens.accessToken);
    expect(await db.pendingCount(), 0);
    expect(fake.pushedBatches.single.map((row) => row['table']), [
      'households', 'children', 'children', 'children', 'children', 'campaign_household_status',
    ]);

    fake.records['routine-dose'] = {
      'table': 'immunisations', 'id': 'routine-dose', 'areaId': lhw.areaId, 'serverSeq': 100, 'version': 1, 'deleted': false,
      'data': {'childId': routine.id, 'antigen': 'opv', 'doseNumber': 0, 'givenOn': '2026-11-25', 'scheduleVersion': 'test'},
    };
    fake.records['legacy-dose'] = {
      'table': 'campaign_child_doses', 'id': 'legacy-dose', 'areaId': lhw.areaId, 'serverSeq': 101, 'version': 1, 'deleted': false,
      'data': {'campaignId': 'legacy-round', 'childId': legacy.id, 'vaccineType': 'OPV', 'givenOn': '2026-11-25'},
    };
    await sync.pull(tokens.accessToken);
    expect((await repository.noOpvChildren(lhw.areaId!)).map((item) => item.id), [missing.id]);
    expect(await repository.noOpvChildren('other-area'), isEmpty);
  });

  test('offline records and revisits survive closing and reopening', () async {
    final folder = await Directory.systemTemp.createTemp('mediqore-polio');
    addTearDown(() => folder.delete(recursive: true));
    final file = File('${folder.path}/polio.sqlite');
    var database = AppDatabase(NativeDatabase(file));
    PolioRepository store() => PolioRepository(database, clock: () => firstDay);
    await configure(database);
    final household = await home(database);
    final registered = await child(store(), household, 'Synthetic Offline Child');
    await store().saveVisit(
      user: lhw, round: round, householdId: household.id, outcomes: [outcome(registered, PolioChildStatus.notAvailable)],
    );
    await database.close();

    database = AppDatabase(NativeDatabase(file));
    addTearDown(database.close);
    expect((await store().activeRounds()).single.id, round.id);
    expect((await store().revisits(round.id, lhw.areaId!)).single.child.id, registered.id);
    expect(await database.pendingCount(), 3);
    await database.clearAreaData();
    expect(await store().activeRounds(), isEmpty);
    expect((await store().eligibleChildren(household.id, lhw.areaId!)).single.id, registered.id);
    expect(await database.pendingCount(), 3);
  });
}
