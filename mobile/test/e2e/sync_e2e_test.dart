// End-to-end check against a real API, using the app's own database, outbox,
// sign-in and sync code (P0-6, M1 FE-2). Skipped unless an API address is given:
//
//   flutter test test/e2e/sync_e2e_test.dart --dart-define=E2E_API_BASE_URL=http://localhost:3000/api/v1
//
// Needs the demo accounts (`npm run seed:demo` in db/). Set E2E_PASSWORD if the
// demo password was changed. Each run adds synthetic field records,
// a campaign round and activated test phones for lhw.demo.
import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mediqore/app_services.dart';
import 'package:mediqore/auth/secure_store.dart';
import 'package:mediqore/auth/session.dart';
import 'package:mediqore/clinical/clinical_rules.dart';
import 'package:mediqore/data/app_database.dart';
import 'package:mediqore/data/emergency_repository.dart';
import 'package:mediqore/data/household_repository.dart';
import 'package:mediqore/data/journey_repository.dart';
import 'package:mediqore/data/patient_repository.dart';
import 'package:mediqore/data/polio_repository.dart';
import 'package:mediqore/data/risk_repository.dart';
import 'package:mediqore/data/visit_repository.dart';
import 'package:mediqore/emergency/alert_channels.dart';
import 'package:mediqore/records/report_values.dart';
import 'package:mediqore/risk/risk_assessor.dart';
import 'package:mediqore/risk/risk_model.dart';
import 'package:mediqore/sync/background_sync.dart';
import 'package:mediqore/sync/sync_api.dart';
import 'package:mediqore/sync/sync_service.dart';
import 'package:mediqore/sync/sync_gate.dart';
import 'package:uuid/uuid.dart';

import '../helpers.dart' show clinicalRules;
import '../support/emergency_visit.dart';
import '../support/fake_alert_channels.dart';
import '../support/fake_report_scanner.dart';
import '../support/memory_database_opener.dart';
import '../support/risk_models.dart';

const String apiBaseUrl = String.fromEnvironment('E2E_API_BASE_URL');
const String password = String.fromEnvironment('E2E_PASSWORD', defaultValue: 'demo-password');
const bool polioDemo = bool.fromEnvironment('E2E_POLIO_DEMO');

Future<Map<String, dynamic>> send(String method, String path, {String? token, Object? body}) async {
  final request = http.Request(method, Uri.parse('$apiBaseUrl$path'))
    ..headers['Content-Type'] = 'application/json'
    ..headers['Accept'] = 'application/json';
  if (token != null) request.headers['Authorization'] = 'Bearer $token';
  if (body != null) request.body = jsonEncode(body);
  final response = await http.Response.fromStream(await request.send());
  expect(response.statusCode, inInclusiveRange(200, 299), reason: '$method $path: ${response.body}');
  return jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
}

/// The admin signed in on the portal (no phone needed).
Future<String> adminToken() async =>
    (await send('POST', '/auth/login', body: {'username': 'admin.demo', 'password': password}))['accessToken'] as String;

/// lhw.demo's account ID, as the admin sees it on the portal.
Future<String> demoLhwId() async {
  final lhws = (await send('GET', '/admin/lhws?search=LHW-DEMO-001', token: await adminToken()))['lhws'] as List;
  return (lhws.single as Map)['id'] as String;
}

/// What the admin does on the portal's LHW accounts page: New activation code
/// for lhw.demo (M1 FE-2).
Future<String> issueCodeAsAdmin() async => (await send(
  'POST',
  '/admin/lhws/${await demoLhwId()}/activation-code',
  token: await adminToken(),
))['activationCode'] as String;

/// Activates a new phone for lhw.demo with a code from the admin; the next
/// sign-in on the same phone needs only the password.
Future<String> signInNewPhone(SyncApi api, String deviceId) async {
  final tokens = await api.activate('lhw.demo', password, code: await issueCodeAsAdmin(), deviceId: deviceId);
  expect(tokens.user.areaName, isNotNull);
  expect(tokens.activationSecret, isNotNull);

  final again = await api.login('lhw.demo', password, deviceId: deviceId);
  return again.accessToken;
}

const String e2ePin = '135790';

AppServices newPhone() => AppServices(
  opener: MemoryDatabaseOpener(),
  api: SyncApi(baseUrl: apiBaseUrl),
  secureStore: MemorySecureStore(),
  pinIterations: 1000,
  autoSync: false,
  clinicalRules: clinicalRules, // bundled with the app
  alertChannels: FakeAlertChannels(),
);

/// The app on a new phone, activated as lhw.demo with the code from the admin.
Future<AppServices> signedInNewPhone() async {
  final services = newPhone();
  expect(await services.session.activate('lhw.demo', password, await issueCodeAsAdmin()), SignInResult.activated);
  await services.session.completeActivation(e2ePin);
  expect(services.session.isUnlocked, isTrue);
  return services;
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test(
    'each worker gets only her assigned OPV demo and pending work in the offline store',
    () async {
      final token = await adminToken();
      final lhws = (await send('GET', '/admin/lhws', token: token))['lhws'] as List;
      const expected = [
        PolioHouseholdStatus.partiallyCovered,
        PolioHouseholdStatus.notAvailable,
        PolioHouseholdStatus.allVaccinated,
        PolioHouseholdStatus.refusal,
      ];
      for (final (index, status) in expected.indexed) {
        final suffix = (index + 1).toString().padLeft(3, '0');
        final username = 'syn.lhw.$suffix';
        final account = lhws.cast<Map>().singleWhere((row) => row['username'] == username);
        final code = await send('POST', '/admin/lhws/${account['id']}/activation-code', token: token);
        final phone = newPhone();
        addTearDown(phone.dispose);
        expect(
          await phone.session.activate(username, password, code['activationCode'] as String),
          SignInResult.activated,
        );
        await phone.session.completeActivation(e2ePin);
        await phone.session.sync();
        final worker = phone.session.user!;
        final areaId = worker.areaId!;
        final local = phone.session.data!.polio;
        final round = (await local.activeRounds()).singleWhere((round) => round.name == 'Synthetic OPV Field Demo');
        final houses = (await local.households(areaId)).map((item) => item.household).where(
          (household) => household.householdNumber?.startsWith('SYN-OPV-') ?? false,
        );
        expect(houses.map((home) => home.householdNumber), unorderedEquals(['SYN-OPV-$suffix-A', 'SYN-OPV-$suffix-B']));
        final visited = houses.singleWhere((home) => home.householdNumber == 'SYN-OPV-$suffix-A');
        final pending = houses.singleWhere((home) => home.householdNumber == 'SYN-OPV-$suffix-B');
        expect((await local.latestVisit(round.id, visited.id, areaId))?.status, status);
        expect(await local.latestVisit(round.id, pending.id, areaId), isNull);
        expect(await local.eligibleChildren(pending.id, areaId), hasLength(1));
        final revisits = await local.revisits(round.id, areaId);
        expect(revisits, hasLength(index == 2 ? 0 : 1));
        if (index == 3) {
          expect(revisits.single.reason, PolioRefusalReason.other);
          expect(revisits.single.reasonText, startsWith('Synthetic example'));
        }
      }
    },
    skip: apiBaseUrl.isEmpty || !polioDemo ? 'Run with the disposable API and E2E_POLIO_DEMO=true' : false,
  );

  test(
    'a polio visit saved offline reaches the supervisor and a revisit clears follow-up',
    () async {
      final phone = await signedInNewPhone();
      addTearDown(phone.dispose);
      final worker = phone.session.user!;
      final areaId = worker.areaId!;
      final local = phone.session.data!;
      final pakistanNow = DateTime.now().toUtc().add(const Duration(hours: 5));
      final today = DateTime.utc(pakistanNow.year, pakistanNow.month, pakistanNow.day);
      String date(DateTime day) => day.toIso8601String().substring(0, 10);
      final name = 'E2E Polio ${const Uuid().v4()}';
      final config = await send('POST', '/area-config/campaign-rounds', token: await adminToken(), body: {
        'name': name,
        'startsOn': date(today.subtract(const Duration(days: 1))),
        'endsOn': date(today.add(const Duration(days: 1))),
        'areaIds': [areaId],
      });
      final roundId = (config['round'] as Map)['id'] as String;
      await phone.session.sync();
      final round = (await local.polio.activeRounds()).singleWhere((round) => round.name == name);

      final household = await local.households.create(
        village: 'End-to-end village', areaId: areaId, createdBy: worker.id,
      );
      final childIds = <String>[];
      for (final name in ['E2E Vaccinated', 'E2E Refused', 'E2E Not available']) {
        final child = await local.polio.addChild(
          user: worker,
          householdId: household.id,
          name: name,
          dateOfBirth: today.subtract(const Duration(days: 365)),
          sex: ChildSex.female,
        );
        childIds.add(child.id);
      }
      final firstVisit = await local.polio.saveVisit(
        user: worker, round: round, householdId: household.id, outcomes: [
          PolioOutcome(childId: childIds[0], status: PolioChildStatus.vaccinated),
          PolioOutcome(childId: childIds[1], status: PolioChildStatus.refused, reason: PolioRefusalReason.misinformation),
          PolioOutcome(childId: childIds[2], status: PolioChildStatus.notAvailable),
        ],
      );
      expect(firstVisit.status, PolioHouseholdStatus.partiallyCovered);
      expect(await local.db.pendingCount(), 5);
      expect((await local.polio.revisits(round.id, areaId)).map((row) => row.child.id), unorderedEquals(childIds.skip(1)));
      final noOpv = (await local.polio.noOpvChildren(areaId)).map((child) => child.id).where(childIds.contains);
      expect(noOpv, unorderedEquals(childIds.skip(1)));

      final supervisor = (await send('POST', '/auth/login', body: {
        'username': 'supervisor.demo', 'password': password,
      }))['accessToken'] as String;
      Future<Map> portalSummary() async => (await send(
        'GET', '/child-analytics/polio?roundId=$roundId', token: supervisor,
      ))['summary'] as Map;
      Future<Iterable<Object?>> portalRevisitChildIds() async => ((await send(
        'GET', '/child-analytics/polio/follow-up?roundId=$roundId', token: supervisor,
      ))['children'] as List).cast<Map>().map((row) => row['childId']);

      final initial = await portalSummary();
      expect(initial['householdsVisited'], 0);
      expect((await phone.session.sync()).pushed, 5);
      final partial = await portalSummary();
      expect(partial['partialHouseholds'], 1);
      expect(partial['childrenEligible'], 3);
      expect(partial['childrenVaccinated'], 1);
      expect(await portalRevisitChildIds(), unorderedEquals(childIds.skip(1)));

      await local.polio.saveVisit(
        user: worker, round: round, householdId: household.id,
        outcomes: [for (final id in childIds) PolioOutcome(childId: id, status: PolioChildStatus.vaccinated)],
      );
      expect(await local.polio.revisits(round.id, areaId), isEmpty);
      expect((await phone.session.sync()).pushed, 1);
      expect((await phone.session.sync()).pushed, 0);
      expect(await local.db.pendingCount(), 0);
      final completed = await portalSummary();
      expect(completed['householdsVisited'], 1);
      expect(completed['allVaccinatedHouseholds'], 1);
      expect(completed['childrenVaccinated'], 3);
      expect(await portalRevisitChildIds(), isEmpty);
    },
    skip: apiBaseUrl.isEmpty ? 'Set --dart-define=E2E_API_BASE_URL to run against a real API' : false,
  );

  test(
    'a household created offline on one phone reaches the server and another phone',
    () async {
      final api = SyncApi(baseUrl: apiBaseUrl);
      final phone1Id = const Uuid().v4();
      final phone2Id = const Uuid().v4();

      // Phone 1: create the record with no connection involved, then sync.
      final phone1 = AppDatabase(NativeDatabase.memory());
      final created = await HouseholdRepository(phone1).create(
        householdNumber: 'E2E-${DateTime.now().millisecondsSinceEpoch}',
        village: 'End-to-end village',
        latitude: 33.6844,
        longitude: 73.0479,
      );
      expect(await phone1.pendingCount(), 1);

      final token1 = await signInNewPhone(api, phone1Id);
      final report = await SyncService(db: phone1, api: api, deviceId: phone1Id).syncNow(token1);
      expect(report.pushed, 1);
      expect(await phone1.pendingCount(), 0);
      final synced = (await HouseholdRepository(phone1).all()).singleWhere((h) => h.id == created.id);
      expect(synced.serverSeq, isNotNull);

      // Phone 2: a fresh install pulls everything in the area, including the new record.
      final phone2 = AppDatabase(NativeDatabase.memory());
      final token2 = await signInNewPhone(api, phone2Id);
      await SyncService(db: phone2, api: api, deviceId: phone2Id).syncNow(token2);
      final pulled = (await HouseholdRepository(phone2).all()).singleWhere((h) => h.id == created.id);
      expect(pulled.householdNumber, created.householdNumber);
      expect(pulled.serverSeq, synced.serverSeq);

      // A token only works from the phone it was issued to: phone 1's token
      // cannot push in phone 2's name. The server refuses before saving anything.
      final resend = {
        'table': 'households',
        'id': created.id,
        'createdOnDevice': created.createdOnDevice.toUtc().toIso8601String(),
        'data': {
          'householdNumber': created.householdNumber,
          'address': null,
          'village': created.village,
          'latitude': created.latitude,
          'longitude': created.longitude,
        },
      };
      await expectLater(
        api.push(token1, phone2Id, [resend]),
        throwsA(isA<ApiException>().having((e) => e.code, 'code', 'DEVICE_NOT_ALLOWED')),
      );

      // ignore: avoid_print
      print('E2E OK: ${created.householdNumber} has server number ${synced.serverSeq}');
      await phone1.close();
      await phone2.close();
    },
    skip: apiBaseUrl.isEmpty ? 'Set --dart-define=E2E_API_BASE_URL to run against a real API' : false,
  );

  test(
    "the app's activation on a new phone: code, PIN, area download, sync, PIN reset with the supervisor's reply code, sign-out (M1 FE-2)",
    () async {
      final services = newPhone();
      final session = services.session;

      expect(await session.activate('lhw.demo', password, 'AAAA-BBBB'), SignInResult.codeInvalid);
      expect(await session.activate('lhw.demo', password, await issueCodeAsAdmin()), SignInResult.activated);
      await session.completeActivation(e2ePin);

      expect(session.user!.lhwCode, isNotNull);
      expect(session.user!.areaName, 'Demo Area 1');
      expect(session.account!.supervisors.map((s) => s.name), isNotEmpty, reason: 'the emergency call has a number');
      expect(await services.households.all(), isNotEmpty, reason: 'the area was downloaded at activation');
      expect((await session.sync()).rejected, 0);

      // Locked, the PIN opens the app and the saved refresh token syncs.
      session.lock(null);
      await session.closed;
      expect((await session.unlock(e2ePin)).result, UnlockResult.unlocked);
      expect((await session.sync()).rejected, 0);

      // PIN reset: the supervisor's reply code from the real server is accepted.
      session.lock(null);
      await session.closed;
      final challenge = session.newResetChallenge();
      final supervisor = (await send(
        'POST',
        '/auth/login',
        body: {'username': 'supervisor.demo', 'password': password},
      ))['accessToken'] as String;
      final reply = (await send(
        'POST',
        '/pin-reset/reply-code',
        token: supervisor,
        body: {'lhwId': await demoLhwId(), 'challenge': challenge},
      ))['replyCode'] as String;
      expect(await session.checkResetReply(challenge, reply), isTrue);
      expect(await session.resetPin('246802'), isTrue);
      expect(session.isUnlocked, isTrue);

      expect(await session.signOut(), isTrue);
      expect(session.stage, SessionStage.activation);
      await services.dispose();
    },
    skip: apiBaseUrl.isEmpty ? 'Set --dart-define=E2E_API_BASE_URL to run against a real API' : false,
  );

  test(
    'a woman registered offline on one phone reaches the portal and the next phone, whose patient IDs carry its own activation number (M2)',
    () async {
      final phone1 = await signedInNewPhone();
      final woman = await phone1.patients.register(
        const RegistrationInput(
          name: 'E2E Synthetic Woman',
          age: 27,
          husbandName: 'E2E Synthetic Husband',
          contactNumber: '03001234567',
          pregnancyMonth: 4,
          village: 'End-to-end village',
          householdNumber: 'E2E-HH-01',
          address: 'House 1',
          latitude: 33.6844,
          longitude: 73.0479,
          previousPregnancies: 1,
          knownConditions: 'None (synthetic)',
        ),
        by: phone1.session.user!,
      );
      final report = await phone1.session.sync();
      expect(report.rejected, 0, reason: 'the real server accepts what the app sends');
      expect(report.pushed, 4);

      // The supervisor portal lists her with her history (M10 FE-1).
      final listed = await send('GET', '/women?search=${woman.patientCode}', token: await adminToken());
      final [row] = listed['women'] as List;
      expect(row, containsPair('name', 'E2E Synthetic Woman'));
      expect((row as Map)['obstetricHistory'], containsPair('previousPregnancies', 1));
      expect(row['household'], containsPair('village', 'End-to-end village'));

      // A new phone downloads her at sign-in, and its numbers continue after hers.
      final phone2 = await signedInNewPhone();
      final pulled = await phone2.patients.file(woman.id);
      expect(pulled?.woman.patientCode, woman.patientCode);
      expect(pulled?.pregnancy?.pregnancyMonthAtRegistration, 4);
      expect(pulled?.household?.householdNumber, 'E2E-HH-01');
      final original = pulled!.pregnancy!;
      // Model a recorded pregnancy outcome by closing the first file, then
      // open the next pregnancy from the app under the same woman and home.
      final closed = original.copyWith(status: 'closed');
      await phone2.db.transaction(() async {
        await phone2.db.update(phone2.db.pregnancies).replace(closed);
        await phone2.db.enqueue(PatientRepository.pregnancyPayload(closed), queuedAt: DateTime.now());
      });
      expect((await phone2.session.sync()).rejected, 0);
      await phone2.patients.startPregnancy(
        woman.id,
        const PregnancyInput(pregnancyMonth: 2, previousPregnancies: 2, knownConditions: 'None (synthetic)'),
        by: phone2.session.user!,
      );
      expect((await phone2.session.sync()).rejected, 0);
      await phone1.session.sync();
      final later = (await phone1.patients.file(woman.id))!;
      expect(later.woman.patientCode, woman.patientCode);
      expect(later.woman.householdId, woman.householdId);
      expect(later.pregnancy!.id, isNot(original.id));
      expect(later.history!.id, pulled.history!.id);
      expect(later.history!.previousPregnancies, 2);
      final next = await phone2.patients.register(
        const RegistrationInput(name: 'E2E Second Woman', age: 25, pregnancyMonth: 2, village: 'End-to-end village'),
        by: phone2.session.user!,
      );
      // Each phone's IDs carry its own activation number, so the two never clash before a sync (M2 FE-1).
      String activation(String code) => code.split('-').reversed.elementAt(1);
      expect(next.patientCode, startsWith(phone2.session.user!.patientCodePrefix!));
      expect(activation(next.patientCode), isNot(activation(woman.patientCode)));
      expect(next.patientCode, isNot(woman.patientCode));
      expect((await phone2.session.sync()).rejected, 0);

      // ignore: avoid_print
      print('E2E M2 OK: ${woman.patientCode} then ${next.patientCode}');
      for (final phone in [phone1, phone2]) {
        await phone.session.signOut();
        await phone.dispose();
      }
    },
    skip: apiBaseUrl.isEmpty ? 'Set --dart-define=E2E_API_BASE_URL to run against a real API' : false,
  );

  test('risk results made on the phone are accepted by the server and reach the next phone (M4)', () async {
    final rules = ClinicalRules.fromJson(
      jsonDecode(File(ClinicalRules.asset).readAsStringSync()) as Map<String, dynamic>,
    );
    final model = hasOnnxRuntime
        ? RiskAssessor(loadModel: () => RiskModel.load(bundle: FileBundle()))
        : fakeRiskAssessor(FakeRunner());
    final noModel = RiskAssessor(loadModel: () async => null);
    final phone1 = await signedInNewPhone();
    final woman = await phone1.patients.register(
      const RegistrationInput(
        name: 'E2E Risk Woman',
        age: 24,
        pregnancyMonth: 6,
        village: 'End-to-end village',
        previousPregnancies: 1,
        previousCSections: 1,
      ),
      by: phone1.session.user!,
    );
    final pregnancyId = (await phone1.patients.file(woman.id))!.pregnancy!.id;
    final profile = (await phone1.patients.riskProfile(pregnancyId))!;
    final today = PatientRepository.calendarDate(DateTime.now());

    Future<String> record(RiskAssessor assessor, {double? sugar, bool bleeding = false}) async {
      final input = VisitInput(
        pregnancyId: pregnancyId,
        systolicBpMmhg: 124,
        diastolicBpMmhg: 82,
        weightKg: 58.5,
        temperatureC: 37,
        pulseBpm: 80,
        bloodSugarValue: sugar,
        bloodSugarUnit: sugar == null ? null : 'mg_dl',
        bloodSugarMeasuredOn: sugar == null ? null : today,
        bloodSugarSource: sugar == null ? null : 'glucometer',
        bloodSugarFasting: sugar == null ? null : true,
        bleeding: bleeding,
        swelling: bleeding,
      );
      final now = DateTime.now();
      final risk = await assessor.assess(
        input,
        rules: rules,
        visitedAt: now,
        ageAtRegistration: profile.age,
        registeredAt: profile.registeredAt,
        history: profile.history,
      );
      return (await phone1.visits.record(input, by: phone1.session.user!, visitedAt: now, risk: risk)).id;
    }

    final visits = [
      await record(model),
      await record(model, sugar: 90),
      await record(noModel),
      await record(model, bleeding: true),
    ];
    await phone1.updateJourneys(); // the ANC plan (M6)
    final report = await phone1.session.sync();
    expect((report.rejected, report.held), (0, 0), reason: 'the server takes every result as the app sends it');
    // The first sync planned the women that earlier tests left without a plan (M6).
    await phone1.session.sync();
    expect(await phone1.db.pendingCount(), 0);

    final phone2 = await signedInNewPhone();
    final found = [for (final id in visits) (await phone2.session.data!.risks.forVisit(id))!];
    expect([for (final r in found) r.assessment.inputSet], ['five_feature', 'six_feature', null, 'five_feature']);
    expect([for (final r in found) r.assessment.finalLevel], ['green', 'green', 'green', 'red']);
    expect(found.last.assessment.isEmergency, isTrue);
    expect(found.last.assessment.triggeredRuleIds, ['vaginal_bleeding']);
    expect([for (final f in found.last.flags) f.key], ['previous_c_section', 'swelling']);
    expect(found.last.levels, hasLength(4));

    final dashboard = await send('GET', '/dashboard/maternal', token: await adminToken());
    expect((dashboard['riskDistribution'] as Map)['red'], greaterThanOrEqualTo(1));
  }, skip: apiBaseUrl.isEmpty ? 'Set --dart-define=E2E_API_BASE_URL to run against a real API' : false);

  test(
    'visits from two phones on the same day are both stored; an edit made on an older version waits for the supervisor, whose decision reaches the phone (M3)',
    () async {
      final phone1 = await signedInNewPhone();
      final woman = await phone1.patients.register(
        const RegistrationInput(name: 'E2E Visit Woman', age: 24, pregnancyMonth: 6, village: 'End-to-end village'),
        by: phone1.session.user!,
      );
      final file = (await phone1.patients.file(woman.id))!;
      final pregnancyId = file.pregnancy!.id;
      final householdId = file.household!.id;
      await phone1.visits.record(
        VisitInput(
          pregnancyId: pregnancyId,
          systolicBpMmhg: 118,
          diastolicBpMmhg: 76,
          weightKg: 58.5,
          temperatureC: 36.8,
          pulseBpm: 82,
          bloodSugarValue: 90,
          bloodSugarUnit: 'mg_dl',
          bloodSugarMeasuredOn: '2026-10-01',
          bloodSugarSource: 'glucometer',
          convulsions: false,
          severeHeadache: false,
          blurredVision: false,
          severeAbdominalPain: false,
          fastBreathing: false,
          feverWithWeakness: false,
        ),
        by: phone1.session.user!,
      );
      final first = await phone1.session.sync();
      expect((first.pushed, first.rejected, first.held), (5, 0, 0), reason: 'the real server takes the visit as the app sends it');

      // Another phone downloads her file and records a second visit the same day: both are stored.
      final phone2 = await signedInNewPhone();
      expect((await phone2.visits.forPregnancy(pregnancyId)).single.syncStatus, SyncStatus.synced);
      final second = await phone2.visits.record(
        VisitInput(pregnancyId: pregnancyId, systolicBpMmhg: 150, diastolicBpMmhg: 96, weightKg: 58.5, temperatureC: 37.9, pulseBpm: 104, bleeding: true),
        by: phone2.session.user!,
      );
      final report = await phone2.session.sync();
      expect((report.held, report.rejected), (0, 0));
      final visits = await phone2.visits.forPregnancy(pregnancyId);
      expect(visits.map((v) => v.syncStatus), [SyncStatus.synced, SyncStatus.synced]);
      expect(visits.first.visit.id, second.id, reason: 'numbered by the server after the first visit');

      // Both phones record the home's GPS; the second edit was made on the older version.
      await phone1.households.setLocation(householdId, latitude: 33.61, longitude: 73.01);
      expect((await phone1.session.sync()).held, 0);
      await phone2.households.setLocation(householdId, latitude: 33.62, longitude: 73.02);
      expect((await phone2.session.sync()).held, 1);

      // The supervisor portal's Conflict Review has both versions; the admin uses the phone's edit.
      final token = await adminToken();
      final pending = ((await send('GET', '/conflicts?status=pending', token: token))['conflicts'] as List).cast<Map>();
      final conflict = pending.singleWhere((c) => (c['incoming'] as Map)['id'] == householdId);
      expect(conflict['reason'], 'outdated_edit');
      expect(conflict['resolutions'], ['keep_server', 'use_device']);
      expect((conflict['incoming'] as Map)['data'], containsPair('latitude', 33.62));
      expect((conflict['existing'] as Map)['data'], containsPair('latitude', 33.61));
      final heldHome = (await phone2.households.all()).singleWhere((h) => h.id == householdId);
      expect((heldHome.latitude, heldHome.conflictId), (33.62, conflict['id']));
      await phone2.session.sync();
      expect((await phone2.households.all()).singleWhere((h) => h.id == householdId).conflictId, conflict['id']);
      await send('POST', '/conflicts/${conflict['id']}/resolve', token: token, body: {'resolution': 'use_device'});

      // The decision reaches both phones at their next sync.
      for (final phone in [phone2, phone1]) {
        await phone.session.sync();
        final home = (await phone.households.all()).singleWhere((h) => h.id == householdId);
        expect((home.latitude, home.conflictId), (33.62, null));
      }

      final summary = await send('GET', '/dashboard/summary', token: token);
      expect(summary['visitsThisWeek'], greaterThanOrEqualTo(2));

      // ignore: avoid_print
      print('E2E M3 OK: ${woman.patientCode}, conflict ${conflict['id']} used the phone\'s edit');
      for (final phone in [phone1, phone2]) {
        await phone.session.signOut();
        await phone.dispose();
      }
    },
    skip: apiBaseUrl.isEmpty ? 'Set --dart-define=E2E_API_BASE_URL to run against a real API' : false,
  );

  test('an emergency raised on the phone is acknowledged on the portal and its history syncs (M5)', () async {
    final phone = await signedInNewPhone();
    final channels = phone.alertChannels as FakeAlertChannels;
    final alerts = phone.emergencies;
    await phone.autoSync.run();
    final pregnancyId = await registerWoman(phone);
    await phone.updateJourneys(); // the registration screen plans her ANC contacts (M6 FE-1)
    final visit = await saveVisit(phone, pregnancyId);
    final id = (await alerts.start(visit.id))!;
    await alerts.sendByInternet(id);
    expect(alerts.find(id)!.last('internet')!.confirmation, 'automatic');

    final supervisor = (await send(
      'POST', '/auth/login', body: {'username': 'supervisor.demo', 'password': password},
    ))['accessToken'] as String;
    Future<Map> onPortal() async => ((await send('GET', '/alerts', token: supervisor))['alerts'] as List)
        .cast<Map>()
        .singleWhere((alert) => alert['id'] == id);
    expect((await onPortal())['status'], 'open');
    await send('POST', '/alerts/$id/acknowledge', token: supervisor);
    await alerts.checkNow();
    expect(alerts.find(id)!.acknowledgement!.method, 'dashboard');

    // The phone works on after the server changed the alert (its status).
    await alerts.sendBySms(id);
    channels.report(SmsReport.sent);
    await pumpEventQueue();
    final risk = (await phone.data.risks.forVisit(visit.id))!;
    final referral = await phone.data.referrals.refer(risk, by: phone.session.user!);
    await alerts.close(id, CloseReason.referralDone);
    await phone.data.referrals.recordOutcome(referral.id, attended: true, outcome: 'admitted');
    final report = await phone.session.sync();
    expect((report.rejected, report.held), (0, 0));
    expect(await phone.db.pendingCount(), 0);
    final closed = await onPortal();
    expect((closed['status'], closed['closeReason']), ('acknowledged', 'referral_done'));
    expect([for (final a in closed['attempts'] as List) (a as Map)['channel']], ['internet', 'sms']);
    final dashboard = await send('GET', '/dashboard/maternal', token: supervisor);
    expect((dashboard['recentReferrals'] as List).first, allOf(containsPair('id', referral.id), containsPair('outcome', 'admitted')));

    // A new phone gets the alert back as it was, closed.
    final next = await signedInNewPhone();
    await next.session.sync();
    expect([for (final each in await next.data.emergencies.open()) each.alert.id], isNot(contains(id)));
    final pulled = await (next.db.select(next.db.alertAttempts)..where((a) => a.alertId.equals(id))).get();
    expect(pulled, hasLength(2));

    // ignore: avoid_print
    print('E2E M5 OK: alert $id');
    for (final each in [phone, next]) {
      await each.session.signOut();
      await each.dispose();
    }
  }, skip: apiBaseUrl.isEmpty ? 'Set --dart-define=E2E_API_BASE_URL to run against a real API' : false);

  test('a pregnancy journey reaches the server with its image, report and outcome, and the next phone (M6)', () async {
    final phone = await signedInNewPhone();
    await phone.session.sync();
    final pregnancyId = await registerWoman(phone);
    await saveVisit(phone, pregnancyId, systolic: 118, diastolic: 76);
    await phone.updateJourneys();
    final womanId = (await phone.patients.womanIdOf(pregnancyId))!;
    final file = (await phone.patients.file(womanId))!;
    final pregnancy = file.pregnancy!;
    final by = phone.session.user!;
    final rules = phone.clinicalRules!;
    final journeys = phone.data.journeys;
    await journeys.recordDose(pregnancy, 1, journeys.today, rules: rules, by: by);
    await journeys.recordSupplements(pregnancy, iron: true, folicAcid: false, by: by);
    await journeys.saveReport(
      pregnancy, ReportValues(measuredOn: journeys.today, haemoglobinGDl: 9.8),
      {'measuredOn': EntryConfidence.typed, 'haemoglobinGDl': EntryConfidence.high},
      image: syntheticPicture, rules: rules, by: by,
    );
    final sent = await phone.session.sync();
    expect((sent.rejected, sent.held), (0, 0));
    expect(await phone.db.pendingCount(), 0, reason: 'the image has gone up too');
    final pdf = await phone.session.progressReport(pregnancyId);
    expect(ascii.decode(pdf.sublist(0, 5)), '%PDF-');

    await journeys.recordOutcome(
      pregnancy, type: OutcomeType.liveBirth, on: journeys.today, place: BirthPlace.home, weeks: 30,
      babies: [(name: 'E2E Twin 1', sex: ChildSex.female, birthWeightKg: 2.1), (name: 'E2E Twin 2', sex: ChildSex.male, birthWeightKg: 2.25)],
      woman: file.woman, rules: rules, by: by,
    );
    final closed = await phone.session.sync();
    expect((closed.rejected, closed.held), (0, 0));
    expect(await phone.db.pendingCount(), 0);

    final women = ((await send('GET', '/women?search=${file.woman.patientCode}', token: await adminToken()))['women'] as List).cast<Map>();
    final onPortal = women.single['pregnancy'] as Map;
    expect(onPortal['status'], 'closed');
    expect((onPortal['haemoglobin'] as Map)['anaemia'], 'moderate');
    expect(onPortal['outcome'], allOf(containsPair('type', 'live_birth'), containsPair('needsReview', false)));

    // A new phone gets the whole journey, and makes no second plan.
    final next = await signedInNewPhone();
    await next.session.sync();
    final pulled = await next.data.journeys.of((await next.patients.file(womanId))!.pregnancies.single, rules);
    final own = await journeys.of((await phone.patients.file(womanId))!.pregnancies.single, rules);
    expect(pulled.contacts, own.contacts);
    expect([for (final child in pulled.children) child.name], ['E2E Twin 1', 'E2E Twin 2']);
    expect(pulled.latestHaemoglobin!.values.haemoglobinGDl, 9.8);
    expect((pulled.ironPercent, pulled.folicAcidPercent), (100, 0));

    // ignore: avoid_print
    print('E2E M6 OK: ${file.woman.patientCode}');
    for (final each in [phone, next]) {
      await each.session.signOut();
      await each.dispose();
    }
  }, skip: apiBaseUrl.isEmpty ? 'Set --dart-define=E2E_API_BASE_URL to run against a real API' : false);

  test(
    'background sync sends a record saved before the app locked, and the app syncs on afterwards (M3 FE-2)',
    () async {
      final phone = await signedInNewPhone();
      final woman = await phone.patients.register(
        const RegistrationInput(name: 'E2E Background Woman', age: 27, pregnancyMonth: 5, village: 'End-to-end village'),
        by: phone.session.user!,
      );
      await phone.updateJourneys();
      phone.session.lock(null);
      await phone.session.closed;

      final result = await BackgroundSync(
        opener: phone.opener,
        secure: phone.secureStore,
        settings: phone.settings,
        api: phone.api,
        gate: MemorySyncGate(),
      ).run();

      expect(result, BackgroundSyncResult.done);
      expect(phone.settings.pendingRecords, 0);
      final token = await adminToken();
      final women = ((await send('GET', '/women?search=${woman.patientCode}', token: token))['women'] as List).cast<Map>();
      expect(women.single['patientCode'], woman.patientCode);

      // The refresh token background sync saved still works for the app.
      expect((await phone.session.unlock(e2ePin)).result, UnlockResult.unlocked);
      final report = await phone.session.sync();
      expect(report.pushed, 0);

      // ignore: avoid_print
      print('E2E background sync OK: ${woman.patientCode}');
      await phone.session.signOut();
      await phone.dispose();
    },
    skip: apiBaseUrl.isEmpty ? 'Set --dart-define=E2E_API_BASE_URL to run against a real API' : false,
  );
}
