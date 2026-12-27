// M5 FE-2, FE-4, FE-5: emergency alerts on the phone. An alert is saved in the
// same transaction as its visit, so it exists even when nothing can be sent;
// every change goes to the outbox ahead of all other records (roadmap, Offline
// sync), and the server keeps the full history.
import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import 'app_database.dart';

/// Why the emergency screen was closed (SRS FR5.12).
enum CloseReason {
  referralDone('referral_done'),
  supervisorReached('supervisor_reached'),
  falseAlarm('false_alarm'),
  valueCorrected('value_corrected');

  const CloseReason(this.id);

  final String id;
}

/// An open alert with everything its screen and banner show.
class EmergencyCase {
  const EmergencyCase({
    required this.alert,
    required this.visit,
    required this.assessment,
    required this.attempts,
    this.woman,
    this.household,
    this.acknowledgement,
  });

  final LocalEmergencyAlert alert;
  final LocalVisit visit;
  final LocalRiskAssessment assessment;
  final LocalWoman? woman;
  final LocalHousehold? household;

  /// The oldest first.
  final List<LocalAlertAttempt> attempts;
  final LocalAlertAcknowledgement? acknowledgement;

  /// At least one option is confirmed (M5 FE-4 d), or the supervisor answered.
  bool get isDelivered => acknowledgement != null || attempts.any((a) => a.confirmation != null);

  /// The last attempt on one option.
  LocalAlertAttempt? last(String channel, {String recipient = 'supervisor'}) =>
      attempts.where((a) => a.channel == channel && a.recipient == recipient).lastOrNull;
}

class EmergencyRepository {
  EmergencyRepository(this._db, {this._uuid = const Uuid(), DateTime Function()? clock}) : _clock = clock ?? DateTime.now;

  static const String table = 'emergency_alerts';
  static const String attemptsTable = 'alert_attempts';
  static const String acknowledgementsTable = 'alert_acknowledgements';

  final AppDatabase _db;
  final Uuid _uuid;
  final DateTime Function() _clock;

  // Whole seconds, so a time reads back exactly as it was pushed.
  DateTime _now() => DateTime.fromMillisecondsSinceEpoch(_clock().millisecondsSinceEpoch ~/ 1000 * 1000, isUtc: true);

  Future<void> _queue(Map<String, Object?> payload, String visitId) =>
      _db.enqueue(payload, queuedAt: _clock(), saveGroup: visitId, priority: AppDatabase.urgentPriority);

  /// Saves the alert of a rule-based Emergency. Call it in the transaction that
  /// saves the visit. The records the server needs first move to the front.
  Future<LocalEmergencyAlert> raise(LocalVisit visit, LocalRiskAssessment assessment, {required DateTime at}) async {
    final alert = LocalEmergencyAlert(
      id: _uuid.v4(),
      areaId: visit.areaId,
      createdBy: visit.createdBy,
      createdOnDevice: at.toUtc(),
      pregnancyId: visit.pregnancyId,
      visitId: visit.id,
      riskAssessmentId: assessment.id,
      visitRecordedAt: visit.visitedAt,
      raisedAt: at.toUtc(),
      valuesConfirmed: false,
    );
    await _db.into(_db.emergencyAlerts).insert(alert);
    final pregnancy = await _pregnancy(visit.pregnancyId);
    final woman = pregnancy == null ? null : await _woman(pregnancy.womanId);
    // Her earlier visits that still wait go with it: visits are ordered by the
    // server's number, so sending this one alone would put it before them (LI-7).
    final visits = await (_db.select(_db.visits)..where((v) => v.pregnancyId.equals(visit.pregnancyId))).get();
    final results =
        await (_db.select(_db.riskAssessments)..where((r) => r.pregnancyId.equals(visit.pregnancyId))).get();
    await _db.sendFirst([
      ?woman?.householdId,
      ?woman?.id,
      visit.pregnancyId,
      for (final each in visits) each.id,
      for (final each in results) each.id,
    ]);
    await _queue(payloadOf(alert), visit.id);
    return alert;
  }

  Future<LocalPregnancy?> _pregnancy(String id) =>
      (_db.select(_db.pregnancies)..where((p) => p.id.equals(id))).getSingleOrNull();

  Future<LocalWoman?> _woman(String id) => (_db.select(_db.women)..where((w) => w.id.equals(id))).getSingleOrNull();

  /// The alerts that are not closed, the latest first.
  Future<List<EmergencyCase>> open() async {
    final alerts = await (_db.select(_db.emergencyAlerts)
          ..where((a) => a.closedAt.isNull() & a.deletedAt.isNull())
          ..orderBy([(a) => OrderingTerm.desc(a.rowId)]))
        .get();
    return [for (final alert in alerts) ?await _caseOf(alert)];
  }

  /// The open alert of a visit, or null.
  Future<String?> openFor(String visitId) async => (await (_db.select(_db.emergencyAlerts)
            ..where((a) => a.visitId.equals(visitId) & a.closedAt.isNull() & a.deletedAt.isNull())
            ..limit(1))
          .getSingleOrNull())
      ?.id;

  Future<EmergencyCase?> _caseOf(LocalEmergencyAlert alert) async {
    final visit = await (_db.select(_db.visits)..where((v) => v.id.equals(alert.visitId))).getSingleOrNull();
    final assessment = await (_db.select(_db.riskAssessments)..where((r) => r.id.equals(alert.riskAssessmentId)))
        .getSingleOrNull();
    // Pull can bring an alert before its visit; it shows once both are here.
    if (visit == null || assessment == null) return null;
    final pregnancy = await _pregnancy(alert.pregnancyId);
    final woman = pregnancy == null ? null : await _woman(pregnancy.womanId);
    return EmergencyCase(
      alert: alert,
      visit: visit,
      assessment: assessment,
      woman: woman,
      household: woman == null
          ? null
          : await (_db.select(_db.households)..where((h) => h.id.equals(woman.householdId))).getSingleOrNull(),
      attempts: await (_db.select(_db.alertAttempts)
            ..where((a) => a.alertId.equals(alert.id) & a.deletedAt.isNull())
            ..orderBy([(a) => OrderingTerm.asc(a.rowId)]))
          .get(),
      acknowledgement: await (_db.select(_db.alertAcknowledgements)
            ..where((a) => a.alertId.equals(alert.id) & a.deletedAt.isNull())
            ..orderBy([(a) => OrderingTerm.asc(a.acknowledgedAt)])
            ..limit(1))
          .getSingleOrNull(),
    );
  }

  Future<LocalEmergencyAlert> _alert(String id) =>
      (_db.select(_db.emergencyAlerts)..where((a) => a.id.equals(id))).getSingle();

  Future<void> _edit(String id, LocalEmergencyAlert Function(LocalEmergencyAlert) change) => _db.transaction(() async {
    final current = await _alert(id);
    final updated = change(current);
    if (updated == current) return;
    await _db.update(_db.emergencyAlerts).replace(updated);
    if (_payloadChanged(current, updated)) await _queue(payloadOf(updated), updated.visitId);
  });

  static bool _payloadChanged(LocalEmergencyAlert a, LocalEmergencyAlert b) =>
      a.escalationSeconds != b.escalationSeconds ||
      a.escalationPromptedAt != b.escalationPromptedAt ||
      a.closedAt != b.closedAt ||
      a.closeReason != b.closeReason;

  /// Logs an attempt on an option (M5 FE-2) and returns its ID. The first one
  /// that was really tried sets the alert's time-to-escalation.
  Future<String> logAttempt(
    String alertId, {
    required String channel,
    required String recipient,
    required String status,
    String? confirmation,
    DateTime? at,
  }) => _db.transaction(() async {
    final alert = await _alert(alertId);
    final time = at == null ? _now() : DateTime.fromMillisecondsSinceEpoch(at.millisecondsSinceEpoch ~/ 1000 * 1000, isUtc: true);
    final attempt = LocalAlertAttempt(
      id: _uuid.v4(),
      areaId: alert.areaId,
      createdBy: alert.createdBy,
      createdOnDevice: time,
      alertId: alertId,
      channel: channel,
      recipient: recipient,
      status: status,
      confirmation: confirmation,
      attemptedAt: time,
    );
    await _db.into(_db.alertAttempts).insert(attempt);
    await _queue(attemptPayloadOf(attempt), alert.visitId);
    if (status != 'not_available' && alert.escalationSeconds == null) {
      final seconds = time.difference(alert.raisedAt).inSeconds;
      await _edit(alertId, (a) => a.copyWith(escalationSeconds: Value(seconds < 0 ? 0 : seconds)));
    }
    return attempt.id;
  });

  /// Updates an attempt when its SMS report arrives or the LHW confirms it.
  Future<void> updateAttempt(String id, {String? status, String? confirmation}) => _db.transaction(() async {
    final current = await (_db.select(_db.alertAttempts)..where((a) => a.id.equals(id))).getSingleOrNull();
    if (current == null) return;
    final updated = current.copyWith(
      status: status ?? current.status,
      confirmation: confirmation == null ? const Value.absent() : Value(confirmation),
    );
    if (updated == current) return;
    await _db.update(_db.alertAttempts).replace(updated);
    await _queue(attemptPayloadOf(updated), (await _alert(current.alertId)).visitId);
  });

  /// "Supervisor reached" (M5 FE-5): an acknowledgement, and the manual
  /// confirmation of the last call or SMS that nothing had confirmed yet.
  Future<void> supervisorReached(String alertId) => _db.transaction(() async {
    final alert = await _alert(alertId);
    final now = _now();
    final acknowledgement = LocalAlertAcknowledgement(
      id: _uuid.v4(),
      areaId: alert.areaId,
      createdBy: alert.createdBy,
      createdOnDevice: now,
      alertId: alertId,
      method: 'supervisor_reached',
      acknowledgedAt: now,
    );
    await _db.into(_db.alertAcknowledgements).insert(acknowledgement);
    await _queue(acknowledgementPayloadOf(acknowledgement), alert.visitId);
    final open = await (_db.select(_db.alertAttempts)
          ..where((a) =>
              a.alertId.equals(alertId) & a.recipient.equals('supervisor') & a.status.equals('sent') & a.confirmation.isNull())
          ..orderBy([(a) => OrderingTerm.desc(a.rowId)])
          ..limit(1))
        .getSingleOrNull();
    if (open != null) await updateAttempt(open.id, confirmation: 'manual');
  });

  /// Keeps what the server answered to the Internet option or a status check.
  Future<void> saveStatus(
    String alertId, {
    DateTime? receivedAt,
    ({String id, String method, DateTime at})? acknowledgement,
  }) => _db.transaction(() async {
    final checked = _now();
    await _edit(
      alertId,
      (a) => a.copyWith(
        statusCheckedAt: Value(checked),
        receivedAt: receivedAt == null ? const Value.absent() : Value(receivedAt.toUtc()),
      ),
    );
    if (acknowledgement == null) return;
    final alert = await _alert(alertId);
    // The full record comes with the next pull, under the same ID.
    await _db.into(_db.alertAcknowledgements).insert(
      LocalAlertAcknowledgement(
        id: acknowledgement.id,
        areaId: alert.areaId,
        createdOnDevice: acknowledgement.at.toUtc(),
        alertId: alertId,
        method: acknowledgement.method,
        acknowledgedAt: acknowledgement.at.toUtc(),
      ),
      mode: InsertMode.insertOrIgnore,
    );
  });

  /// The time limit passed without an acknowledgement (M5 FE-5).
  Future<void> markPrompted(String alertId, DateTime at) =>
      _edit(alertId, (a) => a.escalationPromptedAt != null ? a : a.copyWith(escalationPromptedAt: Value(at.toUtc())));

  /// The LHW said the typed values are right, so the check bar goes away.
  Future<void> confirmValues(String alertId) => _edit(alertId, (a) => a.copyWith(valuesConfirmed: true));

  Future<void> close(String alertId, CloseReason reason) => _edit(
    alertId,
    (a) => a.closedAt != null ? a : a.copyWith(closedAt: Value(_now()), closeReason: Value(reason.id)),
  );

  /// The alert as `/sync/push` takes it (docs/openapi.yaml, EmergencyAlertData).
  static Map<String, Object?> payloadOf(LocalEmergencyAlert a) => syncPayload(
    table: table,
    id: a.id,
    areaId: a.areaId,
    createdOnDevice: a.createdOnDevice,
    deletedAt: a.deletedAt,
    data: {
      'pregnancyId': a.pregnancyId,
      'visitId': a.visitId,
      'riskAssessmentId': a.riskAssessmentId,
      'visitRecordedAt': a.visitRecordedAt.toUtc().toIso8601String(),
      'raisedAt': a.raisedAt.toUtc().toIso8601String(),
      'escalationSeconds': a.escalationSeconds,
      'escalationPromptedAt': a.escalationPromptedAt?.toUtc().toIso8601String(),
      'closedAt': a.closedAt?.toUtc().toIso8601String(),
      'closeReason': a.closeReason,
    },
  );

  static Map<String, Object?> attemptPayloadOf(LocalAlertAttempt a) => syncPayload(
    table: attemptsTable,
    id: a.id,
    areaId: a.areaId,
    createdOnDevice: a.createdOnDevice,
    deletedAt: a.deletedAt,
    data: {
      'alertId': a.alertId,
      'channel': a.channel,
      'recipient': a.recipient,
      'status': a.status,
      'confirmation': a.confirmation,
      'attemptedAt': a.attemptedAt.toUtc().toIso8601String(),
    },
  );

  static Map<String, Object?> acknowledgementPayloadOf(LocalAlertAcknowledgement a) => syncPayload(
    table: acknowledgementsTable,
    id: a.id,
    areaId: a.areaId,
    createdOnDevice: a.createdOnDevice,
    deletedAt: a.deletedAt,
    data: {'alertId': a.alertId, 'method': a.method, 'acknowledgedAt': a.acknowledgedAt.toUtc().toIso8601String()},
  );
}
