// M6 FE-1 to FE-4: the pregnancy journey on the phone, fully offline: the ANC
// contacts and which visit completed each, TT doses, iron and folic acid checks,
// verified health reports with their images, and how the pregnancy ended. Every
// write goes to its table and to the outbox in one transaction, and every
// clinical rule comes from the Clinical Rules Table.
import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../auth/local_account.dart';
import '../clinical/clinical_rules.dart';
import '../clinical/pregnancy_rules.dart';
import '../records/report_values.dart';
import 'app_database.dart';
import 'field_record_store.dart';
import 'patient_repository.dart';
import 'polio_models.dart';
import 'risk_repository.dart';

/// One ANC contact and its state today.
typedef AncContact = ({int week, DateTime dueOn, AncState state, DateTime? completedOn});

typedef TtDose = ({int number, DateTime? dueOn, DateTime? givenOn});

/// One point of a vital's graph: from a visit, or from a verified report.
typedef VitalPoint = ({DateTime on, num? value, bool fromReport});

/// A verified health report (M6 FE-2).
class HealthReport {
  HealthReport(ChildFieldRecord record)
    : id = record.id,
      values = ReportValues.fromJson(record.data['extractedValues'] as Map<String, dynamic>);

  final String id;
  final ReportValues values;
}

enum OutcomeType {
  liveBirth('live_birth'),
  stillbirth('stillbirth'),
  miscarriage('miscarriage'),
  maternalDeath('maternal_death'),
  movedOut('moved_out'),
  lostToFollowUp('lost_to_follow_up');

  const OutcomeType(this.code);
  final String code;

  /// The pregnancy ended, somewhere; otherwise only her file closes.
  bool get hasPlace => this != movedOut && this != lostToFollowUp;
}

enum BirthPlace {
  home('home'),
  facility('health_facility'),
  other('other');

  const BirthPlace(this.code);
  final String code;
}

typedef PregnancyOutcome = ({OutcomeType type, DateTime on, BirthPlace? place, int? weeks});

/// One baby of a live birth: twins give two.
typedef Baby = ({String name, ChildSex sex, double? birthWeightKg});

/// Everything the journey screen shows about one pregnancy.
class PregnancyJourney {
  const PregnancyJourney({
    required this.contacts,
    required this.doses,
    required this.ironPercent,
    required this.folicAcidPercent,
    required this.checkedToday,
    required this.compliance,
    required this.ancPercent,
    required this.reports,
    required this.series,
    required this.visits,
    required this.outcome,
    required this.children,
  });

  final List<AncContact> contacts;
  final List<TtDose> doses;

  /// The share of the checks at which she took it every day; null before the first check.
  final int? ironPercent;
  final int? folicAcidPercent;
  final bool checkedToday;
  final int? ancPercent;
  final int? compliance;

  /// The latest first.
  final List<HealthReport> reports;

  /// The vitals of the visits with the verified report values between them, by field.
  final Map<String, List<VitalPoint>> series;
  final int visits;
  final PregnancyOutcome? outcome;
  final List<PolioChild> children;

  HealthReport? get latestHaemoglobin => reports.where((r) => r.values.haemoglobinGDl != null).firstOrNull;
}

/// A woman whose last due contact has no visit yet (SRS FR1.6).
typedef MissedContact = ({LocalWoman woman, int week, DateTime dueOn});

class JourneyRepository {
  JourneyRepository(this._db, {this._uuid = const Uuid(), DateTime Function()? clock})
    : _clock = clock ?? DateTime.now,
      _risks = RiskRepository(_db, uuid: _uuid);

  final AppDatabase _db;
  final Uuid _uuid;
  final RiskRepository _risks;
  final DateTime Function() _clock;

  static const _contacts = FieldRecordStore.ancContacts;
  static const _doses = FieldRecordStore.ttDoses;

  /// The vitals with a graph, in the order they are shown.
  static const vitals = ['systolicBpMmhg', 'diastolicBpMmhg', 'weightKg', 'temperatureC', 'pulseBpm', 'bloodSugarMmolL'];

  DateTime get today => pakistanDay(_clock());

  /// Makes the plan of each active pregnancy that has none, and sets which visit
  /// completed which contact. Safe to repeat. A pregnancy from the server gets a
  /// plan only [afterSync]: until then its contacts may still be on their way.
  Future<void> update(ClinicalRules rules, SessionUser by, {bool afterSync = false}) => _db.transaction(() async {
    final area = by.areaId;
    if (area == null || by.lhwCode == null) return;
    final pregnancies = await (_db.select(_db.pregnancies)
          ..where((p) => p.areaId.equals(area) & p.status.equals('active') & p.deletedAt.isNull() & p.conflictId.isNull()))
        .get();
    final contacts = _byPregnancy(await _db.fieldRecords.journey(_contacts, areaId: area));
    final visits = <String, List<LocalVisit>>{};
    for (final visit in await _orderedVisits(pregnancies.map((p) => p.id))) {
      visits.putIfAbsent(visit.pregnancyId, () => []).add(visit);
    }
    for (final pregnancy in pregnancies) {
      var planned = contacts[pregnancy.id];
      if (planned == null) {
        if (pregnancy.serverSeq != null && !afterSync) continue;
        planned = await _makePlan(pregnancy, rules, by);
      }
      await _complete(planned, visits[pregnancy.id] ?? const [], rules);
    }
  });

  Future<List<ChildFieldRecord>> _makePlan(LocalPregnancy pregnancy, ClinicalRules rules, SessionUser by) async {
    final plan = rules.pregnancy.plan(edd: _eddOf(pregnancy, rules), registeredOn: DateTime.parse(pregnancy.registeredOn));
    final made = [
      for (final contact in plan)
        await _add(_contacts, by, {
          'pregnancyId': pregnancy.id,
          'visitNumber': contact.number,
          'dueOn': polioDayText(contact.dueOn),
          'completedVisitId': null,
        }, saveGroup: pregnancy.womanId),
    ];
    // TT: dose 1 at the first contact, or the next one after her earlier pregnancies.
    final given = _givenDoses(await _womansDoses(pregnancy.womanId));
    final next = given.isEmpty ? 1 : given.keys.reduce((a, b) => a > b ? a : b) + 1;
    if (next <= rules.pregnancy.lastTtDose) {
      final registered = calendarDay(DateTime.parse(pregnancy.registeredOn));
      final due = next == 1 ? registered : rules.pregnancy.ttDueOn(next, given[next - 1]!);
      await _add(_doses, by, {
        'pregnancyId': pregnancy.id,
        'doseNumber': next,
        'dueOn': polioDayText(due.isBefore(registered) ? registered : due),
        'givenOn': null,
      }, saveGroup: pregnancy.womanId);
    }
    return made;
  }

  // A contact keeps the visit that completed it for as long as that visit exists.
  Future<void> _complete(List<ChildFieldRecord> contacts, List<LocalVisit> visits, ClinicalRules rules) async {
    final sorted = contacts.toList()..sort((a, b) => _number(a).compareTo(_number(b)));
    final results = rules.pregnancy.contacts(
      dueOn: [for (final contact in sorted) _day(contact.data['dueOn'])!],
      visits: [for (final visit in visits) pakistanDay(visit.visitedAt)],
      today: today,
    );
    for (final (i, contact) in sorted.indexed) {
      final current = contact.data['completedVisitId'] as String?;
      if (current != null && visits.any((v) => v.id == current)) continue;
      final visit = results[i].visit == null ? null : visits[results[i].visit!].id;
      if (visit != current) await _edit(_contacts, contact, {'completedVisitId': visit}, saveGroup: visit);
    }
  }

  static int _number(ChildFieldRecord contact) => contact.data['visitNumber'] as int;

  /// Reads the journey of [pregnancy] for its screen.
  Future<PregnancyJourney> of(LocalPregnancy pregnancy, ClinicalRules rules) async {
    final store = _db.fieldRecords;
    final only = [pregnancy.id];
    final visits = await _orderedVisits(only);
    final contacts = await store.journey(_contacts, pregnancyIds: only)
      ..sort((a, b) => _number(a).compareTo(_number(b)));
    final edd = _eddOf(pregnancy, rules);
    final day = today;
    final anc = [
      for (final contact in contacts)
        if (_day(contact.data['dueOn'])! case final dueOn)
          if (visits.where((v) => v.id == contact.data['completedVisitId']).firstOrNull case final visit)
            (
              week: rules.gestationalAge.weeksOn(edd, dueOn).round(),
              dueOn: dueOn,
              state: visit != null
                  ? AncState.completed
                  : day.isAfter(dueOn)
                  ? AncState.missed
                  : AncState.upcoming,
              completedOn: visit == null ? null : pakistanDay(visit.visitedAt),
            ),
    ];
    final checks = await store.journey(FieldRecordStore.supplementLogs, pregnancyIds: only);
    int? taken(String supplement) {
      final asked = checks.where((c) => c.data['supplement'] == supplement).toList();
      return _percent(asked.where((c) => c.data['taken'] == true).length, asked.length);
    }

    final due = anc.where((c) => c.state != AncState.upcoming).toList();
    final ancPercent = _percent(due.where((c) => c.state == AncState.completed).length, due.length);
    final iron = taken('iron');
    final folic = taken('folic_acid');
    final reports = [
      for (final record in await store.journey(FieldRecordStore.healthDocuments, pregnancyIds: only)) HealthReport(record),
    ];
    final outcome = (await store.journey(FieldRecordStore.outcomes, pregnancyIds: only)).firstOrNull;
    final children = <PolioChild>[];
    if (outcome != null) {
      final area = pregnancy.areaId;
      if (area != null) {
        for (final record in await store.records(FieldRecordStore.children, areaId: area)) {
          if (record.data['pregnancyOutcomeId'] == outcome.id) children.add(PolioChild.fromRecord(record.id, record.data));
        }
      }
      children.sort((a, b) => a.name.compareTo(b.name));
    }
    final doses = await _womansDoses(pregnancy.womanId);
    final given = _givenDoses(doses);
    final pending = doses.where((d) => d.data['pregnancyId'] == pregnancy.id && d.data['givenOn'] == null);
    return PregnancyJourney(
      contacts: anc,
      doses: [
        for (final number in given.keys.toList()..sort()) (number: number, dueOn: null, givenOn: given[number]),
        for (final dose in pending)
          if (!given.containsKey(dose.data['doseNumber']))
            (number: dose.data['doseNumber'] as int, dueOn: _day(dose.data['dueOn']), givenOn: null),
      ],
      ironPercent: iron,
      folicAcidPercent: folic,
      checkedToday: checks.any((c) => c.data['logDate'] == polioDayText(day)),
      ancPercent: ancPercent,
      compliance: rules.pregnancy.treatmentCompliance((folicAcid: folic, iron: iron, ancAttendance: ancPercent)),
      reports: reports.reversed.toList(),
      series: _series(visits, reports, rules),
      visits: visits.length,
      outcome: outcome == null
          ? null
          : (
              type: OutcomeType.values.firstWhere((t) => t.code == outcome.data['outcomeType']),
              on: _day(outcome.data['outcomeOn'])!,
              place: BirthPlace.values.where((p) => p.code == outcome.data['place']).firstOrNull,
              weeks: outcome.data['gestationalAgeWeeks'] as int?,
            ),
      children: children,
    );
  }

  static int? _percent(int part, int whole) => whole == 0 ? null : (part / whole * 100).round();

  // The visits in the server's order (LI-7). A report has only the date printed
  // on it, so its values go in after the last visit made up to that day.
  static Map<String, List<VitalPoint>> _series(List<LocalVisit> visits, List<HealthReport> reports, ClinicalRules rules) {
    num? mmol(num? value, String? unit) =>
        value == null || unit != 'mg_dl' ? value : rules.visitRanges.mmolLFromMgDl(value);
    final entries = <({DateTime on, bool fromReport, Map<String, num?> values})>[
      for (final v in visits)
        (
          on: pakistanDay(v.visitedAt),
          fromReport: false,
          values: {
            'systolicBpMmhg': v.systolicBpMmhg,
            'diastolicBpMmhg': v.diastolicBpMmhg,
            'weightKg': v.weightKg,
            'temperatureC': v.temperatureC,
            'pulseBpm': v.pulseBpm,
            'bloodSugarMmolL': mmol(v.bloodSugarValue, v.bloodSugarUnit),
          },
        ),
    ];
    for (final report in reports) {
      final v = report.values;
      final values = {
        'systolicBpMmhg': v.systolicBpMmhg,
        'diastolicBpMmhg': v.diastolicBpMmhg,
        'weightKg': v.weightKg,
        'temperatureC': v.temperatureC,
        'bloodSugarMmolL': mmol(v.bloodSugarValue, v.bloodSugarUnit),
      };
      if (values.values.every((value) => value == null)) continue;
      final after = entries.lastIndexWhere((e) => !e.on.isAfter(v.measuredOn));
      entries.insert(after + 1, (on: v.measuredOn, fromReport: true, values: values));
    }
    return {
      for (final vital in vitals)
        vital: [
          for (final entry in entries)
            // A report without this vital says nothing about its trend.
            if (!entry.fromReport || entry.values[vital] != null)
              (on: entry.on, value: entry.values[vital], fromReport: entry.fromReport),
        ],
    };
  }

  /// The women whose last due contact has no visit, the longest overdue first.
  Future<List<MissedContact>> missed(ClinicalRules rules, String areaId) async {
    final day = today;
    final contacts = _byPregnancy(await _db.fieldRecords.journey(_contacts, areaId: areaId));
    final active = await (_db.select(_db.pregnancies).join([
      innerJoin(_db.women, _db.women.id.equalsExp(_db.pregnancies.womanId)),
    ])..where(_db.pregnancies.areaId.equals(areaId) & _db.pregnancies.status.equals('active') &
              _db.pregnancies.deletedAt.isNull() & _db.women.deletedAt.isNull()))
        .get();
    final result = <MissedContact>[];
    for (final row in active) {
      final pregnancy = row.readTable(_db.pregnancies);
      final past = [
        for (final contact in contacts[pregnancy.id] ?? const <ChildFieldRecord>[])
          if (day.isAfter(_day(contact.data['dueOn'])!)) contact,
      ]..sort((a, b) => _number(a).compareTo(_number(b)));
      if (past.isEmpty || past.last.data['completedVisitId'] != null) continue;
      final dueOn = _day(past.last.data['dueOn'])!;
      result.add((
        woman: row.readTable(_db.women),
        week: rules.gestationalAge.weeksOn(_eddOf(pregnancy, rules), dueOn).round(),
        dueOn: dueOn,
      ));
    }
    return result..sort((a, b) => a.dueOn.compareTo(b.dueOn));
  }

  /// The days on which contacts without a visit are due, from today on, with how many.
  Future<Map<DateTime, int>> upcoming(String areaId) async {
    final active = {
      for (final p in await (_db.select(_db.pregnancies)
            ..where((p) => p.areaId.equals(areaId) & p.status.equals('active') & p.deletedAt.isNull()))
          .get())
        p.id,
    };
    final days = <DateTime, int>{};
    for (final contact in await _db.fieldRecords.journey(_contacts, areaId: areaId)) {
      final dueOn = _day(contact.data['dueOn'])!;
      if (contact.data['completedVisitId'] != null || dueOn.isBefore(today)) continue;
      if (active.contains(contact.data['pregnancyId'])) days[dueOn] = (days[dueOn] ?? 0) + 1;
    }
    return days;
  }

  /// The first day the pending dose may be given: her last dose plus the interval.
  Future<DateTime?> earliestDose(LocalPregnancy pregnancy, int number, ClinicalRules rules) async {
    final previous = _givenDoses(await _womansDoses(pregnancy.womanId))[number - 1];
    return previous == null ? null : rules.pregnancy.ttDueOn(number, previous);
  }

  /// Records that the pending dose [number] was given, and plans the next one.
  Future<void> recordDose(
    LocalPregnancy pregnancy,
    int number,
    DateTime givenOn, {
    required ClinicalRules rules,
    required SessionUser by,
  }) => _db.transaction(() async {
    final day = calendarDay(givenOn);
    final earliest = await earliestDose(pregnancy, number, rules);
    if (day.isAfter(today) || (earliest != null && day.isBefore(earliest))) {
      throw ArgumentError('The date is before the shortest interval or in the future');
    }
    final pending = (await _womansDoses(pregnancy.womanId))
        .where((d) => d.data['pregnancyId'] == pregnancy.id && d.data['doseNumber'] == number && d.data['givenOn'] == null)
        .firstOrNull;
    if (pending == null) throw StateError('This dose is not pending');
    await _edit(_doses, pending, {'givenOn': polioDayText(day)}, saveGroup: pending.id);
    if (number < rules.pregnancy.lastTtDose) {
      await _add(_doses, by, {
        'pregnancyId': pregnancy.id,
        'doseNumber': number + 1,
        'dueOn': polioDayText(rules.pregnancy.ttDueOn(number + 1, day)),
        'givenOn': null,
      }, saveGroup: pending.id);
    }
  });

  /// Saves today's answers about iron and folic acid; asking again today corrects them.
  Future<void> recordSupplements(
    LocalPregnancy pregnancy, {
    required bool iron,
    required bool folicAcid,
    required SessionUser by,
  }) => _db.transaction(() async {
    final day = polioDayText(today);
    final earlier = (await _db.fieldRecords.journey(FieldRecordStore.supplementLogs, pregnancyIds: [pregnancy.id]))
        .where((c) => c.data['logDate'] == day);
    final group = _uuid.v4();
    for (final (supplement, taken) in [('iron', iron), ('folic_acid', folicAcid)]) {
      final existing = earlier.where((c) => c.data['supplement'] == supplement).firstOrNull;
      if (existing != null) {
        await _edit(FieldRecordStore.supplementLogs, existing, {'taken': taken}, saveGroup: group);
      } else {
        await _add(FieldRecordStore.supplementLogs, by, {
          'pregnancyId': pregnancy.id,
          'supplement': supplement,
          'logDate': day,
          'taken': taken,
        }, saveGroup: group);
      }
    }
  });

  /// Saves a verified report with its [image] and, for a low haemoglobin, the
  /// anaemia flag of the Clinical Rules Table (M6 FE-2).
  Future<void> saveReport(
    LocalPregnancy pregnancy,
    ReportValues values,
    Map<String, EntryConfidence> confidence, {
    required Uint8List? image,
    required ClinicalRules rules,
    required SessionUser by,
  }) => _db.transaction(() async {
    final now = _seconds(_clock());
    final id = _uuid.v4();
    final hb = values.haemoglobinGDl;
    await _add(FieldRecordStore.healthDocuments, by, {
      'womanId': pregnancy.womanId,
      'pregnancyId': pregnancy.id,
      'capturedAt': now.toIso8601String(),
      'extractedValues': values.toJson(),
      'confidence': {for (final MapEntry(:key, :value) in confidence.entries) key: value.name},
      'verifiedAt': now.toIso8601String(),
      'verifiedHbGDl': hb,
      'hbMeasuredOn': hb == null ? null : polioDayText(values.measuredOn),
    }, id: id, saveGroup: id);
    if (image != null) {
      await _db.into(_db.reportImages).insert(ReportImagesCompanion.insert(documentId: id, jpeg: image));
    }
    final level = hb == null ? AnaemiaLevel.none : rules.pregnancy.anaemia(hb);
    if (level != AnaemiaLevel.none) {
      await _risks.addReportFlag(
        documentId: id, pregnancyId: pregnancy.id, flagKey: 'anaemia_hb_${level.name}', rulesVersion: rules.version,
        areaId: by.areaId, createdBy: by.id, at: now,
      );
    }
  });

  Future<Uint8List?> reportImage(String documentId) async =>
      (await (_db.select(_db.reportImages)..where((i) => i.documentId.equals(documentId))).getSingleOrNull())?.jpeg;

  /// Records how the pregnancy ended and closes its file (M6 FE-4). A live
  /// birth makes one child record per baby; what was still planned is removed.
  Future<void> recordOutcome(
    LocalPregnancy pregnancy, {
    required OutcomeType type,
    required DateTime on,
    BirthPlace? place,
    int? weeks,
    List<Baby> babies = const [],
    required LocalWoman woman,
    required ClinicalRules rules,
    required SessionUser by,
  }) => _db.transaction(() async {
    final day = calendarDay(on);
    final stored = await (_db.select(_db.pregnancies)..where((p) => p.id.equals(pregnancy.id))).getSingle();
    if (stored.status != 'active') throw StateError('The pregnancy is already closed');
    if (day.isAfter(today)) throw ArgumentError('The date is in the future');
    if ((type == OutcomeType.liveBirth) != babies.isNotEmpty) throw ArgumentError('A live birth has at least one baby');
    final now = _clock();
    final outcomeId = _uuid.v4();

    final closed = stored.copyWith(status: 'closed', closedOn: Value(polioDayText(day)));
    await _db.update(_db.pregnancies).replace(closed);
    await _db.enqueue(PatientRepository.pregnancyPayload(closed), queuedAt: now, saveGroup: outcomeId);
    await _add(FieldRecordStore.outcomes, by, {
      'pregnancyId': pregnancy.id,
      'outcomeType': type.code,
      'outcomeOn': polioDayText(day),
      'place': type.hasPlace ? place!.code : null,
      'gestationalAgeWeeks': weeks,
      // A maternal death is always reviewed by the supervisor.
      'needsReview': type == OutcomeType.maternalDeath,
      'rulesVersion': rules.version,
    }, id: outcomeId, saveGroup: outcomeId);
    for (final baby in babies) {
      await _add(FieldRecordStore.children, by, {
        'householdId': woman.householdId,
        'pregnancyId': pregnancy.id,
        'pregnancyOutcomeId': outcomeId,
        'name': baby.name.trim(),
        'dateOfBirth': polioDayText(day),
        'sex': baby.sex.name,
        'caregiverName': woman.name,
        'birthWeightKg': baby.birthWeightKg,
        'source': 'outcome',
        'status': 'active',
        'deceasedOn': null,
      }, saveGroup: outcomeId);
    }

    for (final table in [_contacts, _doses]) {
      for (final record in await _db.fieldRecords.journey(table, pregnancyIds: [pregnancy.id])) {
        final open = table == _contacts
            ? record.data['completedVisitId'] == null && !_day(record.data['dueOn'])!.isBefore(day)
            : record.data['givenOn'] == null;
        if (open) await _edit(table, record, const {}, deleted: true, saveGroup: outcomeId);
      }
    }
  });

  /// Marks a child as deceased; the record stays for the reports (M6 FE-4).
  Future<void> recordChildDeath(String childId, DateTime on) => _db.transaction(() async {
    final record = await _db.fieldRecords.byId(FieldRecordStore.children, childId);
    if (record == null) throw StateError('The child is not on this phone');
    final day = calendarDay(on);
    if (day.isAfter(today) || day.isBefore(_day(record.data['dateOfBirth'])!)) {
      throw ArgumentError('The date is before the birth or in the future');
    }
    await _edit(FieldRecordStore.children, record, {'status': 'deceased', 'deceasedOn': polioDayText(day)});
  });

  Future<List<LocalVisit>> _orderedVisits(Iterable<String> pregnancyIds) =>
      (_db.select(_db.visits)
            ..where((v) => v.pregnancyId.isIn(pregnancyIds) & v.deletedAt.isNull())
            ..orderBy([
              (v) => OrderingTerm.asc(v.serverSeq.isNull()),
              (v) => OrderingTerm.asc(v.serverSeq),
              (v) => OrderingTerm.asc(v.rowId),
            ]))
          .get();

  // TT protection lasts, so the doses of all her pregnancies count.
  Future<List<ChildFieldRecord>> _womansDoses(String womanId) async {
    final pregnancies = await (_db.select(_db.pregnancies)
          ..where((p) => p.womanId.equals(womanId) & p.deletedAt.isNull()))
        .get();
    return _db.fieldRecords.journey(_doses, pregnancyIds: pregnancies.map((p) => p.id));
  }

  static Map<int, DateTime> _givenDoses(List<ChildFieldRecord> doses) => {
    for (final dose in doses) dose.data['doseNumber'] as int: ?_day(dose.data['givenOn']),
  };

  static Map<String, List<ChildFieldRecord>> _byPregnancy(List<ChildFieldRecord> records) {
    final result = <String, List<ChildFieldRecord>>{};
    for (final record in records) {
      result.putIfAbsent(record.data['pregnancyId'] as String, () => []).add(record);
    }
    return result;
  }

  static DateTime _eddOf(LocalPregnancy p, ClinicalRules rules) => calendarDay(rules.gestationalAge.eddOf(
    estimatedDeliveryDate: p.estimatedDeliveryDate,
    registeredOn: p.registeredOn,
    month: p.pregnancyMonthAtRegistration,
  ));

  static DateTime? _day(Object? text) => text == null ? null : parsePolioDay(text as String);

  // Whole seconds, so a time reads back exactly as it was pushed.
  static DateTime _seconds(DateTime time) =>
      DateTime.fromMillisecondsSinceEpoch(time.millisecondsSinceEpoch ~/ 1000 * 1000, isUtc: true);

  Future<ChildFieldRecord> _add(
    String table,
    SessionUser by,
    Map<String, Object?> data, {
    String? id,
    String? saveGroup,
  }) async {
    final now = _seconds(_clock());
    final record = ChildFieldRecord(id ?? _uuid.v4(), data, areaId: by.areaId, createdOnDevice: now);
    await _db.fieldRecords.save(table: table, id: record.id, areaId: by.areaId, createdOnDevice: now, data: data);
    await _enqueue(table, record, data, saveGroup: saveGroup);
    return record;
  }

  Future<void> _edit(
    String table,
    ChildFieldRecord record,
    Map<String, Object?> changes, {
    bool deleted = false,
    String? saveGroup,
  }) async {
    final data = {...record.data, ...changes};
    await _db.fieldRecords.edit(table, record.id, data, deleted: deleted);
    await _enqueue(table, record, data, deleted: deleted, saveGroup: saveGroup);
  }

  Future<void> _enqueue(
    String table,
    ChildFieldRecord record,
    Map<String, Object?> data, {
    bool deleted = false,
    String? saveGroup,
  }) => _db.enqueue(
    syncPayload(
      table: table,
      id: record.id,
      areaId: record.areaId,
      createdOnDevice: record.createdOnDevice!,
      deletedAt: deleted ? _clock() : null,
      data: data,
    ),
    queuedAt: _clock(),
    saveGroup: saveGroup,
  );
}
