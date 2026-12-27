// M5 FE-1, FE-3: referrals on the phone, offline. A referral is made from a Red
// result; its outcome is an edit of the same record.
import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../auth/local_account.dart';
import 'app_database.dart';
import 'risk_repository.dart';

class ReferralRepository {
  ReferralRepository(this._db, {this._uuid = const Uuid(), DateTime Function()? clock}) : _clock = clock ?? DateTime.now;

  static const String table = 'referrals';

  final AppDatabase _db;
  final Uuid _uuid;
  final DateTime Function() _clock;

  DateTime _now() => DateTime.fromMillisecondsSinceEpoch(_clock().millisecondsSinceEpoch ~/ 1000 * 1000, isUtc: true);

  /// The IDs behind a Red result: the rules that fired, the model's phrase and
  /// the flags beside it.
  static List<String> riskFactorsOf(VisitRisk risk) => {
    ...risk.assessment.triggeredRuleIds,
    ?risk.assessment.explanationKey,
    for (final flag in risk.flags) flag.key,
  }.toList();

  /// Saves the referral of [risk]'s visit and queues it for the next sync.
  Future<LocalReferral> refer(VisitRisk risk, {required SessionUser by, String? hospitalId, String? followUpDueOn}) {
    final now = _now();
    final referral = LocalReferral(
      id: _uuid.v4(),
      areaId: risk.visit.areaId,
      createdBy: by.id,
      createdOnDevice: now,
      pregnancyId: risk.visit.pregnancyId,
      visitId: risk.visit.id,
      riskAssessmentId: risk.assessment.id,
      hospitalId: hospitalId,
      riskFactors: jsonEncode(riskFactorsOf(risk)),
      referredAt: now,
      followUpDueOn: followUpDueOn,
    );
    return _db.transaction(() async {
      await _db.into(_db.referrals).insert(referral);
      await _db.enqueue(payloadOf(referral), queuedAt: now);
      return referral;
    });
  }

  /// The latest referral of a visit, or null.
  Future<LocalReferral?> forVisit(String visitId) => (_db.select(_db.referrals)
        ..where((r) => r.visitId.equals(visitId) & r.deletedAt.isNull())
        ..orderBy([(r) => OrderingTerm.desc(r.rowId)])
        ..limit(1))
      .getSingleOrNull();

  /// A pregnancy's referrals, the last saved on this phone first; never ordered
  /// by the phone's clock (LI-7).
  Future<List<LocalReferral>> forPregnancy(String pregnancyId) => (_db.select(_db.referrals)
        ..where((r) => r.pregnancyId.equals(pregnancyId) & r.deletedAt.isNull())
        ..orderBy([(r) => OrderingTerm.desc(r.rowId)]))
      .get();

  /// Records whether she reached the hospital and what happened there (M5 FE-3).
  Future<void> recordOutcome(String id, {required bool attended, String? outcome, String? note}) =>
      _db.transaction(() async {
        final current = await (_db.select(_db.referrals)..where((r) => r.id.equals(id))).getSingle();
        final text = note?.trim() ?? '';
        final updated = current.copyWith(
          attended: Value(attended),
          outcome: Value(attended ? outcome : null),
          outcomeNote: Value(text.isEmpty ? null : text),
          outcomeRecordedAt: Value(_now()),
        );
        await _db.update(_db.referrals).replace(updated);
        await _db.enqueue(payloadOf(updated), queuedAt: _clock());
      });

  /// The referral as `/sync/push` takes it (docs/openapi.yaml, ReferralData).
  static Map<String, Object?> payloadOf(LocalReferral r) => syncPayload(
    table: table,
    id: r.id,
    areaId: r.areaId,
    createdOnDevice: r.createdOnDevice,
    deletedAt: r.deletedAt,
    data: {
      'pregnancyId': r.pregnancyId,
      'visitId': r.visitId,
      'riskAssessmentId': r.riskAssessmentId,
      'hospitalId': r.hospitalId,
      'riskFactors': jsonDecode(r.riskFactors),
      'referredAt': r.referredAt.toUtc().toIso8601String(),
      'followUpDueOn': r.followUpDueOn,
      'attended': r.attended,
      'outcome': r.outcome,
      'outcomeNote': r.outcomeNote,
      'outcomeRecordedAt': r.outcomeRecordedAt?.toUtc().toIso8601String(),
    },
  );
}
