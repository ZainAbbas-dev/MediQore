import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import 'field_record_store.dart';

part 'app_database.g.dart';

// Every synced table carries the same base columns as on the server (roadmap,
// Data model): `id` is a UUID v4 made on this device, `serverSeq` is filled in
// once the server has accepted the record, `areaId` is the area the record was
// made in (M1 FE-3) and `createdBy` the user who made it. `version` is the
// server's version the local copy is based on (null until the server has it);
// an edit is sent with it, and an edit made on an older version than the
// server's waits for the supervisor (M3 FE-2). `conflictId` marks a record the
// server holds for review. `createdOnDevice` is the device clock: shown to the
// user, never used to order records (LI-7).

/// Household with GPS (M2 FE-3), reused later by the polio and child modules.
/// The registration form's village and address are stored here.
@DataClassName('LocalHousehold')
class Households extends Table {
  TextColumn get id => text()();
  IntColumn get serverSeq => integer().nullable()();
  TextColumn get householdNumber => text().nullable()();
  TextColumn get address => text().nullable()();
  TextColumn get village => text().nullable()();
  RealColumn get latitude => real().nullable()();
  RealColumn get longitude => real().nullable()();
  DateTimeColumn get createdOnDevice => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();
  IntColumn get version => integer().nullable()();
  TextColumn get conflictId => text().nullable()();
  TextColumn get areaId => text().nullable()();
  TextColumn get createdBy => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// A registered woman (M2 FE-1). The patient ID is the LHW code plus a counter
/// kept on this phone, so it is unique without a connection.
@DataClassName('LocalWoman')
class Women extends Table {
  TextColumn get id => text()();
  IntColumn get serverSeq => integer().nullable()();
  TextColumn get areaId => text().nullable()();
  TextColumn get createdBy => text().nullable()();
  DateTimeColumn get createdOnDevice => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();
  IntColumn get version => integer().nullable()();
  TextColumn get conflictId => text().nullable()();

  /// No foreign key: a pulled woman can arrive before her household.
  TextColumn get householdId => text()();
  TextColumn get patientCode => text()();
  TextColumn get name => text()();
  IntColumn get age => integer().nullable()();
  TextColumn get husbandName => text().nullable()();
  TextColumn get contactNumber => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// The pregnancy file (M2 FE-1). A woman can have several pregnancies over
/// time, but only one active at a time.
@DataClassName('LocalPregnancy')
class Pregnancies extends Table {
  TextColumn get id => text()();
  IntColumn get serverSeq => integer().nullable()();
  TextColumn get areaId => text().nullable()();
  TextColumn get createdBy => text().nullable()();
  DateTimeColumn get createdOnDevice => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();
  IntColumn get version => integer().nullable()();
  TextColumn get conflictId => text().nullable()();
  TextColumn get womanId => text()();

  /// A calendar date, YYYY-MM-DD, as the server stores it.
  TextColumn get registeredOn => text()();
  IntColumn get pregnancyMonthAtRegistration => integer()();
  TextColumn get status => text().withDefault(const Constant('active'))();
  TextColumn get closedOn => text().nullable()();

  /// M2 FE-1: the estimated delivery date (YYYY-MM-DD) and what it came from
  /// (lmp, edd or month), with the LMP date or the known EDD. Null on a
  /// pregnancy saved before 22 Oct 2026 until the server's copy arrives;
  /// GestationalAge estimates it from the month meanwhile.
  TextColumn get lmpDate => text().nullable()();
  TextColumn get reportedEdd => text().nullable()();
  TextColumn get estimatedDeliveryDate => text().nullable()();
  TextColumn get eddBasis => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Obstetric history captured at registration: the baseline risk profile (M2 FE-2).
@DataClassName('LocalObstetricHistory')
class ObstetricHistory extends Table {
  TextColumn get id => text()();
  IntColumn get serverSeq => integer().nullable()();
  TextColumn get areaId => text().nullable()();
  TextColumn get createdBy => text().nullable()();
  DateTimeColumn get createdOnDevice => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();
  IntColumn get version => integer().nullable()();
  TextColumn get conflictId => text().nullable()();
  TextColumn get womanId => text()();
  IntColumn get previousPregnancies => integer().withDefault(const Constant(0))();
  IntColumn get previousCSections => integer().withDefault(const Constant(0))();
  IntColumn get stillbirths => integer().withDefault(const Constant(0))();
  TextColumn get knownConditions => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// One home visit with its vitals and symptoms (M3 FE-1). Units are in the
/// names and never converted in storage: BP in mmHg, weight in kg, temperature
/// in °C, pulse in beats per minute, blood sugar in mmol/L.
@DataClassName('LocalVisit')
class Visits extends Table {
  TextColumn get id => text()();
  IntColumn get serverSeq => integer().nullable()();
  TextColumn get areaId => text().nullable()();
  TextColumn get createdBy => text().nullable()();
  DateTimeColumn get createdOnDevice => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();
  IntColumn get version => integer().nullable()();
  TextColumn get pregnancyId => text()();

  /// Device clock: shown and counted, never used to order or resolve records (LI-7).
  DateTimeColumn get visitedAt => dateTime()();
  IntColumn get systolicBpMmhg => integer().nullable()();
  IntColumn get diastolicBpMmhg => integer().nullable()();
  RealColumn get weightKg => real().nullable()();
  RealColumn get temperatureC => real().nullable()();
  IntColumn get pulseBpm => integer().nullable()();

  /// Blood sugar in the unit it was recorded in (M3 FE-1): the value, its unit
  /// (mmol_l or mg_dl), the day it was measured (YYYY-MM-DD) and its source
  /// (glucometer or lab_report); the details are set only with a value.
  RealColumn get bloodSugarValue => real().nullable()();
  TextColumn get bloodSugarUnit => text().nullable()();
  TextColumn get bloodSugarMeasuredOn => text().nullable()();
  TextColumn get bloodSugarSource => text().nullable()();

  /// Whether the reading was taken fasting; null when not asked or not known.
  /// The six-feature model reads fasting readings only (M4 FE-1).
  BoolColumn get bloodSugarFasting => boolean().nullable()();

  /// normal, reduced or absent; null when not assessed, or not yet applicable
  /// (before the gestational age in the Clinical Rules Table).
  TextColumn get fetalMovement => text().nullable()();
  BoolColumn get swelling => boolean().withDefault(const Constant(false))();
  BoolColumn get bleeding => boolean().withDefault(const Constant(false))();
  BoolColumn get fever => boolean().withDefault(const Constant(false))();

  /// none, present or severe.
  TextColumn get anaemiaSigns => text().withDefault(const Constant('none'))();
  BoolColumn get urineSymptoms => boolean().withDefault(const Constant(false))();

  /// The danger-sign checklist (M3 FE-1, M4 FE-4): yes or no; null means not
  /// asked (visits recorded before the checklist existed).
  BoolColumn get convulsions => boolean().nullable()();
  BoolColumn get severeHeadache => boolean().nullable()();
  BoolColumn get blurredVision => boolean().nullable()();
  BoolColumn get severeAbdominalPain => boolean().nullable()();
  BoolColumn get fastBreathing => boolean().nullable()();
  BoolColumn get feverWithWeakness => boolean().nullable()();

  /// Set when the server holds this visit for supervisor review (M3 FE-2).
  /// Cleared when the supervisor's decision arrives by pull.
  TextColumn get conflictId => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// The risk result of one visit (M4 FE-1, FE-4), with the input set, model
/// version and rules version it came from. The model columns are all null when
/// only the danger-sign rules could run.
@DataClassName('LocalRiskAssessment')
class RiskAssessments extends Table {
  TextColumn get id => text()();
  IntColumn get serverSeq => integer().nullable()();
  TextColumn get areaId => text().nullable()();
  TextColumn get createdBy => text().nullable()();
  DateTimeColumn get createdOnDevice => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();
  IntColumn get version => integer().nullable()();
  TextColumn get conflictId => text().nullable()();
  TextColumn get visitId => text()();
  TextColumn get pregnancyId => text()();

  /// low, mid or high.
  TextColumn get modelLevel => text().nullable()();

  /// JSON: the probability of low, mid and high.
  TextColumn get modelProbabilities => text().nullable()();
  TextColumn get modelVersion => text().nullable()();

  /// five_feature or six_feature.
  TextColumn get inputSet => text().nullable()();

  /// none, yellow or emergency.
  TextColumn get ruleResult => text()();

  /// JSON: the IDs of the rules that fired.
  TextColumn get triggeredRules => text()();
  TextColumn get rulesVersion => text()();

  /// green, yellow or red: the higher of the model and the rules.
  TextColumn get finalLevel => text()();
  BoolColumn get isEmergency => boolean()();

  /// The phrase of the explanation lookup, when the model set the level (M4 FE-2).
  TextColumn get explanationKey => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// A flag shown beside a risk result, which it does not change (SRS FR4.5).
@DataClassName('LocalRiskFlag')
class RiskFlags extends Table {
  TextColumn get id => text()();
  IntColumn get serverSeq => integer().nullable()();
  TextColumn get areaId => text().nullable()();
  TextColumn get createdBy => text().nullable()();
  DateTimeColumn get createdOnDevice => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();
  IntColumn get version => integer().nullable()();
  TextColumn get conflictId => text().nullable()();

  /// Null for the anaemia flag of a verified haemoglobin value, which belongs
  /// to [healthDocumentId] instead (M6 FE-2).
  TextColumn get riskAssessmentId => text().nullable()();
  TextColumn get visitId => text().nullable()();
  TextColumn get healthDocumentId => text().nullable()();
  TextColumn get pregnancyId => text()();

  /// obstetric, anaemia or swelling.
  TextColumn get flagType => text()();
  TextColumn get flagKey => text()();
  TextColumn get rulesVersion => text()();

  @override
  Set<Column> get primaryKey => {id};
}

/// M6 FE-2, LI-8: the image of a health report. It is kept only here: this
/// database is encrypted with AES-256 under the random key that the Android
/// Keystore wraps, so the image never lies readable on the phone or in its
/// gallery. It is uploaded after the report's data.
class ReportImages extends Table {
  TextColumn get documentId => text()();
  BlobColumn get jpeg => blob()();
  BoolColumn get uploaded => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {documentId};
}

/// The one-tap referral of a Red result (M5 FE-1) and its outcome (M5 FE-3).
@DataClassName('LocalReferral')
class Referrals extends Table {
  TextColumn get id => text()();
  IntColumn get serverSeq => integer().nullable()();
  TextColumn get areaId => text().nullable()();
  TextColumn get createdBy => text().nullable()();
  DateTimeColumn get createdOnDevice => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();
  IntColumn get version => integer().nullable()();
  TextColumn get conflictId => text().nullable()();
  TextColumn get pregnancyId => text()();
  TextColumn get visitId => text()();
  TextColumn get riskAssessmentId => text()();

  /// Null when no facility is registered for the area.
  TextColumn get hospitalId => text().nullable()();

  /// JSON: the IDs of the rules, model phrase and flags behind the result.
  TextColumn get riskFactors => text()();
  DateTimeColumn get referredAt => dateTime()();

  /// YYYY-MM-DD: when the LHW wants to check on her again.
  TextColumn get followUpDueOn => text().nullable()();

  /// Null until the outcome is recorded.
  BoolColumn get attended => boolean().nullable()();

  /// treated_sent_home, admitted, referred_onward or other.
  TextColumn get outcome => text().nullable()();
  TextColumn get outcomeNote => text().nullable()();
  DateTimeColumn get outcomeRecordedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// The alert of one rule-based Emergency (M5 FE-2, FE-4, FE-5), saved with its
/// visit. It is open until [closedAt].
@DataClassName('LocalEmergencyAlert')
class EmergencyAlerts extends Table {
  TextColumn get id => text()();
  IntColumn get serverSeq => integer().nullable()();
  TextColumn get areaId => text().nullable()();
  TextColumn get createdBy => text().nullable()();
  DateTimeColumn get createdOnDevice => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();
  IntColumn get version => integer().nullable()();
  TextColumn get conflictId => text().nullable()();
  TextColumn get pregnancyId => text()();
  TextColumn get visitId => text()();
  TextColumn get riskAssessmentId => text()();
  DateTimeColumn get visitRecordedAt => dateTime()();

  /// The escalation timer runs from here.
  DateTimeColumn get raisedAt => dateTime()();

  /// Seconds from [raisedAt] to the first attempt.
  IntColumn get escalationSeconds => integer().nullable()();
  DateTimeColumn get escalationPromptedAt => dateTime().nullable()();
  DateTimeColumn get closedAt => dateTime().nullable()();

  /// referral_done, supervisor_reached, false_alarm or value_corrected.
  TextColumn get closeReason => text().nullable()();

  /// Only on this phone: the server's receipt for the Internet option, when the
  /// status was last checked, and whether the LHW said the typed values are right.
  DateTimeColumn get receivedAt => dateTime().nullable()();
  DateTimeColumn get statusCheckedAt => dateTime().nullable()();
  BoolColumn get valuesConfirmed => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

/// One attempt on one option of an alert (M5 FE-2, FE-4 d).
@DataClassName('LocalAlertAttempt')
class AlertAttempts extends Table {
  TextColumn get id => text()();
  IntColumn get serverSeq => integer().nullable()();
  TextColumn get areaId => text().nullable()();
  TextColumn get createdBy => text().nullable()();
  DateTimeColumn get createdOnDevice => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();
  IntColumn get version => integer().nullable()();
  TextColumn get conflictId => text().nullable()();
  TextColumn get alertId => text()();

  /// internet, sms or call.
  TextColumn get channel => text()();

  /// supervisor or secondary.
  TextColumn get recipient => text()();

  /// sent, delivered, failed or not_available.
  TextColumn get status => text()();

  /// automatic (a receipt or SMS report), manual (the LHW said so) or null.
  TextColumn get confirmation => text().nullable()();
  DateTimeColumn get attemptedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// A supervisor's acknowledgement, or "supervisor reached" (M5 FE-5).
@DataClassName('LocalAlertAcknowledgement')
class AlertAcknowledgements extends Table {
  TextColumn get id => text()();
  IntColumn get serverSeq => integer().nullable()();
  TextColumn get areaId => text().nullable()();
  TextColumn get createdBy => text().nullable()();
  DateTimeColumn get createdOnDevice => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();
  IntColumn get version => integer().nullable()();
  TextColumn get conflictId => text().nullable()();
  TextColumn get alertId => text()();

  /// dashboard, app or supervisor_reached.
  TextColumn get method => text()();
  DateTimeColumn get acknowledgedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Records waiting to be pushed (roadmap, Offline sync). Every local write adds
/// or replaces the record's entry in the same transaction, so only the latest
/// version of each record is queued.
@DataClassName('OutboxEntry')
class Outbox extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// Server table name, for example `households`.
  TextColumn get entityTable => text()();
  TextColumn get recordId => text()();

  /// The record as it is pushed (JSON), see `docs/openapi.yaml` SyncPushRequest.
  TextColumn get payload => text()();

  /// Higher goes first: an emergency alert and the records it needs (M5 FE-4).
  IntColumn get priority => integer().withDefault(const Constant(0))();
  IntColumn get attempts => integer().withDefault(const Constant(0))();

  /// Set when the server refused the record; it is then no longer pushed.
  TextColumn get lastError => text().nullable()();
  DateTimeColumn get queuedAt => dateTime()();

  @override
  List<Set<Column>> get uniqueKeys => [
        {entityTable, recordId},
      ];
}

/// Small key/value store for sync bookkeeping: the last server sequence number
/// pulled and the patient counter.
class SyncState extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}

/// The record as `/sync/push` takes it (docs/openapi.yaml, SyncPushRequest).
Map<String, Object?> syncPayload({
  required String table,
  required String id,
  required String? areaId,
  required DateTime createdOnDevice,
  required DateTime? deletedAt,
  required Map<String, Object?> data,
}) =>
    {
      'table': table,
      'id': id,
      'areaId': ?areaId,
      'createdOnDevice': createdOnDevice.toUtc().toIso8601String(),
      'deleted': deletedAt != null,
      'data': data,
    };

/// The phone's local database (Drift + SQLite), encrypted with AES-256 and the
/// key derived from the LHW's password (M3 FE-2, M1 FE-2, LI-8). The encryption
/// lives in how it is opened (database_opener.dart), not in the tables.
@DriftDatabase(tables: [
  Households, Women, Pregnancies, ObstetricHistory, Visits, RiskAssessments, RiskFlags, //
  Referrals, EmergencyAlerts, AlertAttempts, AlertAcknowledgements, ReportImages, Outbox, SyncState,
])
class AppDatabase extends _$AppDatabase {
  /// On the phone, open it through EncryptedDatabaseOpener (M3 FE-2), never
  /// directly: the file is only readable with the key from the password.
  AppDatabase(super.executor);

  late final fieldRecords = FieldRecordStore(this);

  /// 1: households (P0-6). 2: women, pregnancies, obstetric history (M2) and the
  /// area and creator of every record (M1 FE-3). 3: visits (M3). 4: blood sugar
  /// details and the danger-sign checklist. 5: record versions and held
  /// records on every table, the estimated delivery date, and blood sugar in
  /// the unit it was recorded in (roadmap of 22 Oct 2026). 6: the child
  /// register, polio visits and the separate vaccination histories (M7). 7: the
  /// risk results with their flags, and whether a blood sugar was fasting (M4).
  /// 8: referrals and emergency alerts (M5).
  /// 9: the pregnancy journey and the images of health reports (M6).
  @override
  int get schemaVersion => 9;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await fieldRecords.create();
    },
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.addColumn(households, households.areaId);
        await m.addColumn(households, households.createdBy);
        await m.addColumn(households, households.version);
        await m.addColumn(households, households.conflictId);
        await m.createTable(women);
        await m.createTable(pregnancies);
        await m.createTable(obstetricHistory);
      }
      if (from < 2) {
        // created above with every column of the current version
      } else if (from < 5) {
        for (final (TableInfo table, List<GeneratedColumn> columns) in [
          (households, [households.version, households.conflictId]),
          (women, [women.version, women.conflictId]),
          (obstetricHistory, [obstetricHistory.version, obstetricHistory.conflictId]),
          (
            pregnancies,
            [
              pregnancies.version,
              pregnancies.conflictId,
              pregnancies.lmpDate,
              pregnancies.reportedEdd,
              pregnancies.estimatedDeliveryDate,
              pregnancies.eddBasis,
            ],
          ),
        ]) {
          for (final column in columns) {
            await m.addColumn(table, column);
          }
        }
      }
      if (from < 3) {
        await m.createTable(visits); // with every column of the current version
      } else if (from < 4) {
        // Version 3 to 5: the checklist, the blood sugar details and the version.
        await m.alterTable(TableMigration(visits, newColumns: [
          visits.bloodSugarValue,
          visits.bloodSugarUnit,
          visits.bloodSugarMeasuredOn,
          visits.bloodSugarSource,
          visits.convulsions,
          visits.severeHeadache,
          visits.blurredVision,
          visits.severeAbdominalPain,
          visits.fastBreathing,
          visits.feverWithWeakness,
          visits.version,
          visits.bloodSugarFasting,
        ], columnTransformer: {
          visits.bloodSugarValue: const CustomExpression<double>('blood_sugar_mmol_l'),
          visits.bloodSugarUnit: const CustomExpression<String>(
            "CASE WHEN blood_sugar_mmol_l IS NULL THEN NULL ELSE 'mmol_l' END",
          ),
        }));
      } else if (from < 5) {
        // A mg/dL reading was kept in mmol/L: give it back its own unit.
        await m.alterTable(TableMigration(visits, newColumns: [
          visits.bloodSugarValue,
          visits.bloodSugarUnit,
          visits.version,
          visits.bloodSugarFasting,
        ], columnTransformer: {
          visits.bloodSugarValue: CustomExpression<double>(
            "CASE WHEN blood_sugar_entered_unit = 'mg_dl' THEN round(blood_sugar_mmol_l * $_mgDlPerMmolL) "
            'ELSE blood_sugar_mmol_l END',
          ),
          visits.bloodSugarUnit: const CustomExpression<String>(
            "CASE WHEN blood_sugar_mmol_l IS NULL THEN NULL ELSE coalesce(blood_sugar_entered_unit, 'mmol_l') END",
          ),
        }));
      }
      if (from == 5 || from == 6) await m.addColumn(visits, visits.bloodSugarFasting);
      if (from >= 3 && from < 5) await _upgradeQueuedVisits();
      if (from < 6) {
        await fieldRecords.create();
      } else if (from < 9) {
        await fieldRecords.upgrade();
      }
      if (from < 7) {
        await m.createTable(riskAssessments);
        await m.createTable(riskFlags);
      } else if (from < 9) {
        await m.alterTable(TableMigration(riskFlags, newColumns: [riskFlags.healthDocumentId]));
      }
      if (from < 8) {
        await m.createTable(referrals);
        await m.createTable(emergencyAlerts);
        await m.createTable(alertAttempts);
        await m.createTable(alertAcknowledgements);
      }
      if (from < 9) {
        await m.createTable(reportImages);
        // Older clients skipped the records of newer modules while advancing
        // the pull cursor. Replay the area's records once without replacing
        // local edits.
        await deleteState(lastServerSeqKey);
      }
    },
  );

  // The factor of the Clinical Rules Table when version 5 came (blood_sugar_conversion).
  static const double _mgDlPerMmolL = 18.0;

  /// Visits queued before version 5 still carry the old blood sugar fields; the
  /// server takes the value in its recorded unit now (docs/openapi.yaml, VisitData).
  Future<void> _upgradeQueuedVisits() async {
    final rows = await customSelect("SELECT id, payload FROM outbox WHERE entity_table = 'visits'").get();
    for (final row in rows) {
      final payload = jsonDecode(row.read<String>('payload')) as Map<String, dynamic>;
      final data = Map<String, dynamic>.from(payload['data'] as Map);
      final mmol = (data.remove('bloodSugarMmolL') as num?)?.toDouble();
      final unit = data.remove('bloodSugarEnteredUnit') as String?;
      data['bloodSugarValue'] = mmol == null ? null : (unit == 'mg_dl' ? (mmol * _mgDlPerMmolL).roundToDouble() : mmol);
      data['bloodSugarUnit'] = mmol == null ? null : (unit ?? 'mmol_l');
      payload['data'] = data;
      await customStatement('UPDATE outbox SET payload = ? WHERE id = ?', [jsonEncode(payload), row.read<int>('id')]);
    }
  }

  /// The synced tables by server name, parents before children: the order the
  /// outbox fills when a whole registration is saved at once.
  static const List<String> _generatedSyncedTables = [
    'households', 'women', 'pregnancies', 'obstetric_history', 'visits', 'risk_assessments', 'risk_flags', //
    'referrals', 'emergency_alerts', 'alert_attempts', 'alert_acknowledgements',
  ];
  static const List<String> syncedTables = [..._generatedSyncedTables, ...FieldRecordStore.tables];

  static const String lastServerSeqKey = 'last_server_seq';
  static const String areaConfigKey = 'config';
  static const String areaConfigVersionKey = 'config_version';

  /// When the last sync finished, by the phone's clock: shown to the LHW and
  /// used for the daily reminder only, never to order records (LI-7, LI-8).
  static const String lastSyncKey = 'last_sync_at';
  static const String _patientCounterKey = 'patient_counter';

  Future<String?> readState(String key) async {
    final row = await (select(syncState)..where((s) => s.key.equals(key))).getSingleOrNull();
    return row?.value;
  }

  Future<void> writeState(String key, String value) =>
      into(syncState).insertOnConflictUpdate(SyncStateCompanion.insert(key: key, value: value));

  Future<void> deleteState(String key) async {
    await (delete(syncState)..where((s) => s.key.equals(key))).go();
  }

  /// Stored in the local outbox payload and removed before sending to the API.
  static const localSaveGroupKey = '_localSaveGroup';

  /// Queues [payload] for the next push, replacing an earlier version of the
  /// same record that has not been pushed yet. Call it in the same transaction
  /// as the write (roadmap, Offline sync).
  ///
  /// [priority] above 0 sends it before everything else (M5 FE-4).
  Future<void> enqueue(
    Map<String, Object?> payload, {
    required DateTime queuedAt,
    String? saveGroup,
    int priority = 0,
  }) async {
    final text = await _operationPayload({
      ...payload,
      localSaveGroupKey: ?saveGroup,
    });
    await into(outbox).insert(
      OutboxCompanion.insert(
        entityTable: payload['table']! as String,
        recordId: payload['id']! as String,
        payload: text,
        queuedAt: queuedAt.toUtc(),
        priority: Value(priority),
      ),
      onConflict: DoUpdate(
        (_) => OutboxCompanion(
          payload: Value(text),
          attempts: const Value(0),
          lastError: const Value(null),
          queuedAt: Value(queuedAt.toUtc()),
        ),
        target: [outbox.entityTable, outbox.recordId],
      ),
    );
  }

  /// The priority of an emergency alert and everything it depends on.
  static const int urgentPriority = 10;

  /// Moves waiting records to the front of the queue. They keep their order
  /// among themselves, so parents still go before their children.
  Future<void> sendFirst(Iterable<String> recordIds) =>
      (update(outbox)..where((o) => o.recordId.isIn(recordIds))).write(
        const OutboxCompanion(priority: Value(urgentPriority)),
      );

  Future<String> _operationPayload(Map<String, Object?> payload, {bool captureVersion = true}) async {
    final version = captureVersion ? await versionOf(payload['table']! as String, payload['id']! as String) : null;
    return jsonEncode({
      ...payload,
      'operationId': const Uuid().v4(),
      'baseVersion': ?version,
    });
  }

  /// Adds operation IDs to outbox entries created by older releases. Persist
  /// them before sending so a restart or a lost reply retries the same operation.
  Future<void> prepareOutboxOperations() => transaction(() async {
        final legacy = await customSelect(
          'SELECT id, payload FROM outbox WHERE json_extract(payload, ?) IS NULL',
          variables: [Variable.withString(r'$.operationId')],
          readsFrom: {outbox},
        ).get();
        for (final entry in legacy) {
          final payload = jsonDecode(entry.read<String>('payload')) as Map<String, dynamic>;
          await (update(outbox)..where((o) => o.id.equals(entry.read<int>('id')))).write(
            OutboxCompanion(payload: Value(await _operationPayload(payload, captureVersion: false))),
          );
        }
      });

  /// Stores the number the server gave a pushed record, and its version there.
  Future<void> setServerSeq(String table, String id, int serverSeq, {int? version}) async {
    final target = _syncedRecord(table, id);
    await customUpdate(
      'UPDATE ${target.tableName} SET server_seq = ?, version = coalesce(?, version) WHERE ${target.whereId}',
      variables: [Variable.withInt(serverSeq), Variable<int>(version), ...target.variables],
      updates: target.trackedTables,
    );
  }

  /// Stores the server's version of a record without marking it synced: the
  /// server accepted an edit while a newer one was queued, which is now based on it.
  Future<void> setVersion(String table, String id, int version) async {
    final target = _syncedRecord(table, id);
    await customUpdate(
      'UPDATE ${target.tableName} SET version = ? WHERE ${target.whereId}',
      variables: [Variable.withInt(version), ...target.variables],
      updates: target.trackedTables,
    );
  }

  /// The server version a local record is based on, or null if the server does not have it yet.
  Future<int?> versionOf(String table, String id) async {
    final target = _syncedRecord(table, id);
    final row = await customSelect(
      'SELECT version FROM ${target.tableName} WHERE ${target.whereId}',
      variables: target.variables,
      readsFrom: target.trackedTables,
    ).getSingleOrNull();
    return row?.read<int?>('version');
  }

  Future<String?> conflictIdOf(String table, String id) async {
    final target = _syncedRecord(table, id);
    final row = await customSelect(
      'SELECT conflict_id FROM ${target.tableName} WHERE ${target.whereId}',
      variables: target.variables,
      readsFrom: target.trackedTables,
    ).getSingleOrNull();
    return row?.read<String?>('conflict_id');
  }

  /// Marks a record the server holds for the supervisor's review (M3 FE-2).
  Future<void> markHeld(String table, String id, String conflictId) async {
    final target = _syncedRecord(table, id);
    await customUpdate(
      'UPDATE ${target.tableName} SET conflict_id = ? WHERE ${target.whereId}',
      variables: [Variable.withString(conflictId), ...target.variables],
      updates: target.trackedTables,
    );
  }

  ({String tableName, String whereId, List<Variable> variables, Set<TableInfo> trackedTables}) _syncedRecord(
    String table,
    String id,
  ) {
    if (FieldRecordStore.tables.contains(table)) {
      return (
        tableName: FieldRecordStore.tableName,
        whereId: 'entity_table = ? AND id = ?',
        variables: [Variable.withString(table), Variable.withString(id)],
        trackedTables: <TableInfo>{},
      );
    }
    final target = _syncedTable(table);
    return (
      tableName: target.actualTableName,
      whereId: 'id = ?',
      variables: [Variable.withString(id)],
      trackedTables: {target},
    );
  }

  TableInfo<Table, Object?> _syncedTable(String name) {
    if (!_generatedSyncedTables.contains(name)) throw ArgumentError.value(name, 'table', 'not a generated synced table');
    return allTables.firstWhere((t) => t.actualTableName == name);
  }

  /// Removes the area's records and the pull cursor, so the next pull fetches
  /// the whole area again. Used when an admin moves the LHW to another area
  /// (M1 FE-3). Records still waiting in the outbox are kept.
  Future<void> clearAreaData() => transaction(() async {
        for (final table in _generatedSyncedTables) {
          final target = _syncedTable(table);
          await customUpdate(
            'DELETE FROM ${target.actualTableName} '
            'WHERE id NOT IN (SELECT record_id FROM outbox WHERE entity_table = ?)',
            variables: [Variable.withString(table)],
            updates: {target},
            updateKind: UpdateKind.delete,
          );
        }
        await fieldRecords.clear(keepQueued: true);
        await customUpdate(
          'DELETE FROM report_images WHERE uploaded = 1',
          updates: {reportImages},
          updateKind: UpdateKind.delete,
        );
        await (delete(syncState)..where((s) => s.key.isIn([lastServerSeqKey, areaConfigKey, areaConfigVersionKey]))).go();
      });

  /// Removes every local record, for when another user signs in on this phone.
  /// The caller checks first that nothing is waiting to be pushed.
  Future<void> clearAllData() => transaction(() async {
        await delete(outbox).go();
        for (final table in _generatedSyncedTables) {
          await delete(_syncedTable(table)).go();
        }
        await fieldRecords.clear(keepQueued: false);
        await delete(reportImages).go();
        await delete(syncState).go();
      });

  /// When the last sync finished (phone clock), or null if this phone never synced.
  Future<DateTime?> lastSyncAt() async => DateTime.tryParse(await readState(lastSyncKey) ?? '');

  /// Number of records the server refused; they stay on the phone and are sent
  /// again at every sync.
  Future<int> refusedCount() async {
    final count = outbox.id.count();
    final query = selectOnly(outbox)
      ..addColumns([count])
      ..where(outbox.lastError.isNotNull());
    return (await query.getSingle()).read(count) ?? 0;
  }

  // The images that can still go up: not the one of a report the server refused.
  static const String _waitingImages = """
    SELECT i.document_id FROM report_images i WHERE i.uploaded = 0 AND NOT EXISTS (
      SELECT 1 FROM outbox o WHERE o.entity_table = 'health_documents' AND o.record_id = i.document_id AND o.last_error IS NOT NULL)
  """;

  /// Number of records still waiting to be pushed (refused ones excluded), and
  /// of report images still waiting to be uploaded (M6 FE-2).
  Future<int> pendingCount() async {
    final row = await customSelect(
      'SELECT (SELECT count(*) FROM outbox WHERE last_error IS NULL) + (SELECT count(*) FROM ($_waitingImages)) AS total',
      readsFrom: {outbox, reportImages},
    ).getSingle();
    return row.read<int>('total');
  }

  /// The reports whose data has reached the server and whose image has not.
  Future<List<String>> imagesToUpload() async => [
        for (final row in await customSelect(
          'SELECT document_id FROM ($_waitingImages) '
          "WHERE document_id NOT IN (SELECT record_id FROM outbox WHERE entity_table = 'health_documents')",
          readsFrom: {outbox, reportImages},
        ).get())
          row.read<String>('document_id'),
      ];

  /// Counts the field saves shown to the LHW. One registration can enqueue
  /// several related records, which may be acknowledged in different batches.
  Future<int> pendingSaveCount() async {
    final row = await customSelect(
      '''
      WITH queued AS (
        SELECT record_id, entity_table, payload, last_error,
               json_extract(payload, '\$.$localSaveGroupKey') AS save_group
        FROM outbox
      )
      SELECT count(DISTINCT coalesce(
        q.save_group,
        CASE q.entity_table
          WHEN 'pregnancies' THEN json_extract(q.payload, '\$.data.womanId')
          WHEN 'obstetric_history' THEN json_extract(q.payload, '\$.data.womanId')
          WHEN 'households' THEN (
            SELECT w.record_id FROM queued w
            WHERE w.entity_table = 'women' AND w.save_group IS NULL
              AND json_extract(w.payload, '\$.data.householdId') = q.record_id
              AND json_extract(w.payload, '\$.createdOnDevice') = json_extract(q.payload, '\$.createdOnDevice')
            LIMIT 1
          )
        END,
        q.record_id
      )) AS total
      FROM queued q
      WHERE q.last_error IS NULL
      ''',
      readsFrom: {outbox},
    ).getSingle();
    // An image counts on its own only after its report has gone.
    return row.read<int>('total') + (await imagesToUpload()).length;
  }

  /// Makes sure the next patient number is above [lastUsed], the highest
  /// number the server knows for this LHW in the format without an activation
  /// number (M2 FE-1).
  Future<void> raisePatientCounter(int lastUsed) => transaction(() async {
        final current = int.tryParse(await readState(_patientCounterKey) ?? '') ?? 0;
        if (lastUsed > current) await writeState(_patientCounterKey, '$lastUsed');
      });

  /// The next sequence number after [prefix], counted on this phone (M2 FE-1).
  /// The prefix is [LHW code]-[activation number]- (or [LHW code]- before the
  /// phone knows its activation number), and each prefix has its own counter.
  /// The number is above the saved counter and above every patient ID with
  /// this prefix already on the phone.
  /// [legacy] is the format without an activation number, whose counter
  /// [raisePatientCounter] keeps.
  Future<int> nextPatientNumber(String prefix, {bool legacy = false}) async {
    final counterKey = legacy ? _patientCounterKey : '$_patientCounterKey:$prefix';
    var last = int.tryParse(await readState(counterKey) ?? '') ?? 0;
    final codes = await (selectOnly(women)
          ..addColumns([women.patientCode])
          ..where(women.patientCode.like('${_escapeLike(prefix)}%', escapeChar: r'\')))
        .map((row) => row.read(women.patientCode)!)
        .get();
    for (final code in codes) {
      final number = int.tryParse(code.substring(prefix.length));
      if (number != null && number > last) last = number;
    }
    return last + 1;
  }

  /// Saves the number inside the transaction that saves the woman.
  Future<int> takePatientNumber(String prefix, {bool legacy = false}) async {
    final next = await nextPatientNumber(prefix, legacy: legacy);
    final counterKey = legacy ? _patientCounterKey : '$_patientCounterKey:$prefix';
    await writeState(counterKey, '$next');
    return next;
  }

  static String _escapeLike(String text) => text.replaceAllMapped(RegExp(r'[\\%_]'), (m) => '\\${m[0]}');
}
