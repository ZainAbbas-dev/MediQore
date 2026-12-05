import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../auth/local_account.dart';
import 'app_database.dart';
import 'field_record_store.dart';
import 'polio_models.dart';

export 'polio_models.dart';

/// Module 7 campaign rounds, the shared child register and per-child outcomes.
class PolioRepository {
  PolioRepository(this._db, {DateTime Function()? clock, this._areaAvailable, this._uuid = const Uuid()})
    : _clock = clock ?? DateTime.now;

  final AppDatabase _db;
  final DateTime Function() _clock;
  final bool Function()? _areaAvailable;
  final Uuid _uuid;

  /// Campaign calendars use Pakistan time, including on devices set to UTC.
  DateTime get today => polioDay(_clock().toUtc().add(const Duration(hours: 5)));

  Future<List<PolioRound>> _rounds() async {
    if (_areaAvailable?.call() == false) return [];
    final saved = await _db.readState(AppDatabase.areaConfigKey);
    if (saved == null) return [];
    final config = jsonDecode(saved) as Map<String, dynamic>;
    return [
      for (final item in config['campaigns'] as List? ?? const [])
        PolioRound.fromJson(Map<String, dynamic>.from(item as Map)),
    ];
  }

  Future<List<PolioRound>> activeRounds({DateTime? on}) async =>
      (await _rounds()).where((round) => round.covers(on ?? today)).toList();

  Future<List<LocalHousehold>> _households(String areaId) =>
      (_db.select(_db.households)
            ..where((household) => household.areaId.equals(areaId) & household.deletedAt.isNull())
            ..orderBy([
              (household) => OrderingTerm.asc(household.village),
              (household) => OrderingTerm.asc(household.householdNumber),
              (household) => OrderingTerm.asc(household.id),
            ]))
          .get();

  Future<List<PolioHousehold>> households(String areaId) async {
    final homes = await _households(areaId);
    final women = await (_db.select(_db.women)
          ..where((woman) => woman.areaId.equals(areaId) & woman.deletedAt.isNull())
          ..orderBy([(woman) => OrderingTerm.asc(woman.createdOnDevice)]))
        .get();
    final names = <String, String>{};
    for (final woman in women) {
      names.putIfAbsent(woman.householdId, () => woman.name);
    }
    for (final child in await _children(areaId)) {
      final caregiver = child.caregiverName;
      if (caregiver != null) names.putIfAbsent(child.householdId, () => caregiver);
    }
    return [
      for (final home in homes) PolioHousehold(household: home, representativeName: names[home.id]),
    ];
  }

  Future<void> _requireHousehold(String id, String areaId) async {
    final home = await (_db.select(_db.households)
          ..where((household) => household.id.equals(id) & household.areaId.equals(areaId) & household.deletedAt.isNull()))
        .getSingleOrNull();
    if (home == null) throw ArgumentError('The household is not registered in this area');
  }

  Future<List<PolioChild>> _children(String areaId, {String? householdId}) async {
    final rows = await _db.fieldRecords.records(FieldRecordStore.children, areaId: areaId, householdId: householdId);
    return [
      for (final row in rows) PolioChild.fromRecord(row.id, row.data),
    ]..sort((left, right) => left.name.compareTo(right.name));
  }

  Future<List<PolioChild>> eligibleChildren(String householdId, String areaId, {DateTime? on}) async {
    final day = on ?? today;
    return (await _children(areaId, householdId: householdId)).where((child) => child.eligibleOn(day)).toList();
  }

  String _requireArea(SessionUser user) {
    final id = user.areaId;
    if (id == null || user.role != 'lhw' || _areaAvailable?.call() == false) {
      throw ArgumentError('The assigned area is unavailable');
    }
    return id;
  }

  Future<void> _save(
    String table,
    String id,
    String areaId,
    Map<String, Object?> data, {
    Map<String, Object?>? syncData,
  }) async {
    final now = _clock().toUtc();
    await _db.fieldRecords.save(table: table, id: id, areaId: areaId, createdOnDevice: now, data: data);
    await _db.enqueue(
      syncPayload(
        table: table, id: id, areaId: areaId, createdOnDevice: now, deletedAt: null, data: syncData ?? data,
      ),
      queuedAt: now,
    );
  }

  Future<PolioChild> addChild({
    required SessionUser user,
    required String householdId,
    required String name,
    required DateTime dateOfBirth,
    required ChildSex sex,
    String? caregiverName,
  }) => _db.transaction(() async {
    final areaId = _requireArea(user);
    await _requireHousehold(householdId, areaId);
    final childName = name.trim();
    final birth = polioDay(dateOfBirth);
    if (childName.isEmpty || childName.length > 150 || birth.isAfter(today)) {
      throw ArgumentError('Enter a name and a date of birth on or before today');
    }
    final caregiver = caregiverName?.trim();
    if (caregiver != null && caregiver.length > 150) throw ArgumentError('The caregiver name is too long');
    final child = PolioChild(
      id: _uuid.v4(),
      householdId: householdId,
      name: childName,
      dateOfBirth: birth,
      sex: sex,
      caregiverName: caregiver == '' ? null : caregiver,
    );
    await _save(FieldRecordStore.children, child.id, areaId, child.toJson());
    return child;
  });

  Future<List<PolioVisit>> _visits(String areaId, {String? campaignId, String? householdId, DateTime? through}) async {
    final rows = await _db.fieldRecords.records(
      FieldRecordStore.visits,
      areaId: areaId,
      campaignId: campaignId,
      householdId: householdId,
      through: through == null ? null : polioDayText(through),
    );
    return [for (final row in rows) PolioVisit.fromRecord(row.id, row.data)];
  }

  Future<Set<String>> _campaignVaccinations(String areaId, {String? campaignId, DateTime? through}) async {
    final doses = await _db.fieldRecords.records(
      FieldRecordStore.campaignDoses,
      areaId: areaId,
      campaignId: campaignId,
      through: through == null ? null : polioDayText(through),
    );
    return {
      for (final dose in doses)
        if (dose.data['vaccineType'] == 'OPV') dose.data['childId'] as String,
    };
  }

  Iterable<String> _vaccinatedIn(Iterable<PolioVisit> visits) sync* {
    for (final visit in visits) {
      for (final outcome in visit.outcomes) {
        if (outcome.status == PolioChildStatus.vaccinated) yield outcome.childId;
      }
    }
  }

  Future<PolioVisit?> latestVisit(String campaignId, String householdId, String areaId) async {
    final visits = await _visits(areaId, campaignId: campaignId, householdId: householdId);
    if (visits.isEmpty) return null;
    final visit = visits.first;
    final vaccinated = {...await _campaignVaccinations(areaId, campaignId: campaignId), ..._vaccinatedIn(visits)};
    final outcomes = <String, PolioOutcome>{};
    for (final observedVisit in visits) {
      for (final outcome in observedVisit.outcomes) {
        outcomes.putIfAbsent(outcome.childId, () => outcome);
      }
    }
    for (final child in await _children(areaId, householdId: householdId)) {
      if (vaccinated.contains(child.id)) {
        outcomes[child.id] = PolioOutcome(childId: child.id, status: PolioChildStatus.vaccinated);
      }
    }
    return PolioVisit(
      id: visit.id,
      campaignId: campaignId,
      householdId: householdId,
      visitedOn: visit.visitedOn,
      status: outcomes.isEmpty ? visit.status : polioHouseholdStatus(outcomes.values),
      childrenUnder5: outcomes.isEmpty ? visit.childrenUnder5 : outcomes.length,
      childrenVaccinated: outcomes.isEmpty
          ? visit.childrenVaccinated
          : outcomes.values.where((outcome) => outcome.status == PolioChildStatus.vaccinated).length,
      outcomes: outcomes.values.toList(),
    );
  }

  Future<PolioVisit> saveVisit({
    required SessionUser user,
    required PolioRound round,
    required String householdId,
    required List<PolioOutcome> outcomes,
    DateTime? visitedOn,
  }) => _db.transaction(() async {
    final areaId = _requireArea(user);
    final day = polioDay(visitedOn ?? today);
    final configured = (await _rounds()).where((item) => item.id == round.id).firstOrNull;
    if (configured == null || !configured.covers(day)) {
      throw ArgumentError('The visit date must be inside a campaign round for this area');
    }
    await _requireHousehold(householdId, areaId);
    final ids = outcomes.map((outcome) => outcome.childId).toSet();
    final eligible = await eligibleChildren(householdId, areaId, on: day);
    if (ids.length != outcomes.length || eligible.length != ids.length || eligible.any((child) => !ids.contains(child.id))) {
      throw ArgumentError('Record one outcome for every eligible child in the household');
    }
    if (outcomes.any((outcome) => (outcome.status == PolioChildStatus.refused) != (outcome.reason != null))) {
      throw ArgumentError('A refusal requires a reason');
    }
    if (outcomes.any((outcome) => outcome.reason == PolioRefusalReason.other && !outcome.hasOtherReasonText)) {
      throw ArgumentError('Enter a short explanation for Other');
    }
    final visits = await _visits(areaId, campaignId: round.id, householdId: householdId);
    final vaccinated = {...await _campaignVaccinations(areaId, campaignId: round.id), ..._vaccinatedIn(visits)};
    if (outcomes.any((outcome) => outcome.status != PolioChildStatus.vaccinated && vaccinated.contains(outcome.childId))) {
      throw ArgumentError('Keep vaccinations already recorded for the round');
    }

    final sorted = outcomes.toList()..sort((left, right) => left.childId.compareTo(right.childId));
    final wireOutcomes = [for (final outcome in sorted) outcome.toJson()];
    // A repeated tap or a concurrent submission of the same observation
    // returns the first record and leaves the outbox operation unchanged.
    final latest = visits.firstOrNull;
    if (latest != null && latest.visitedOn == day) {
      final previous = latest.outcomes.toList()..sort((left, right) => left.childId.compareTo(right.childId));
      if (jsonEncode(previous.map((outcome) => outcome.toJson()).toList()) == jsonEncode(wireOutcomes)) return latest;
    }

    final id = _uuid.v4();
    final status = polioHouseholdStatus(sorted);
    final counts = {
      'status': status.code,
      'childrenUnder5': sorted.length,
      'childrenVaccinated': sorted.where((item) => item.status == PolioChildStatus.vaccinated).length,
    };
    final wire = {
      'campaignId': round.id,
      'householdId': householdId,
      'visitedOn': polioDayText(day),
      'outcomes': wireOutcomes,
    };
    final local = {
      ...wire,
      ...counts,
      'outcomes': [
        for (final outcome in sorted)
          {
            ...outcome.toJson(),
            if (outcome.status != PolioChildStatus.vaccinated)
              'revisitOn': polioDayText(configured.revisitAfter(day)),
          },
      ],
    };
    await _save(FieldRecordStore.visits, id, areaId, local, syncData: wire);
    return PolioVisit.fromRecord(id, local);
  });

  Future<List<PolioRevisit>> revisits(String campaignId, String areaId) async {
    final round = (await _rounds()).where((item) => item.id == campaignId).firstOrNull;
    if (round == null || !round.covers(today)) return [];
    final children = {for (final child in await _children(areaId)) child.id: child};
    final homes = {for (final home in await _households(areaId)) home.id: home};
    final visits = await _visits(areaId, campaignId: campaignId);
    final vaccinated = {...await _campaignVaccinations(areaId, campaignId: campaignId), ..._vaccinatedIn(visits)};
    final seen = <String>{};
    final result = <PolioRevisit>[];
    for (final visit in visits) {
      final home = homes[visit.householdId];
      if (home == null) continue;
      for (final outcome in visit.outcomes) {
        final child = children[outcome.childId];
        if (child == null || child.householdId != home.id || !seen.add(child.id) || vaccinated.contains(child.id)) continue;
        final due = outcome.revisitOn ?? round.revisitAfter(visit.visitedOn);
        final followUpDay = due.isAfter(today) ? due : today;
        if (child.eligibleOn(followUpDay)) {
          result.add(PolioRevisit(
            child: child, household: home, dueOn: due, status: outcome.status,
            reason: outcome.reason, reasonText: outcome.reasonText,
          ));
        }
      }
    }
    return result..sort((left, right) => left.dueOn.compareTo(right.dueOn));
  }

  Future<List<PolioChild>> noOpvChildren(String areaId, {DateTime? on}) async {
    final day = on ?? today;
    final visits = await _visits(areaId, through: day);
    final routine = await _db.fieldRecords.records(FieldRecordStore.routineDoses, areaId: areaId, through: polioDayText(day));
    final vaccinated = {
      ...await _campaignVaccinations(areaId, through: day),
      ..._vaccinatedIn(visits),
      for (final dose in routine)
        if ((dose.data['antigen'] as String).trim().toUpperCase() == 'OPV') dose.data['childId'] as String,
    };
    return (await _children(areaId)).where((child) => child.eligibleOn(day) && !vaccinated.contains(child.id)).toList();
  }
}
