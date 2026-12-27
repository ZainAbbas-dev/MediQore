// M4 FE-1, FE-3, FE-4: the risk results on the phone. A result is saved in the
// same transaction as its visit (VisitRepository.record), so no visit is left
// without one, and syncs with it.
import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../clinical/maternal_rules.dart';
import '../clinical/risk_level.dart';
import '../risk/risk_assessor.dart';
import 'app_database.dart';

/// A stored result with its visit, its flags and the levels of the
/// pregnancy's visits up to it, the oldest first (M4 FE-3).
class VisitRisk {
  const VisitRisk({required this.visit, required this.assessment, required this.flags, required this.levels});

  final LocalVisit visit;
  final LocalRiskAssessment assessment;
  final List<RiskFlag> flags;
  final List<RiskLevel> levels;
}

extension LocalRiskAssessmentValues on LocalRiskAssessment {
  RiskLevel get level => RiskLevel.values.byName(finalLevel);
  ModelLevel? get modelClass => modelLevel == null ? null : ModelLevel.values.byName(modelLevel!);
  RuleResult get rules => RuleResult.values.byName(ruleResult);
  List<String> get triggeredRuleIds => (jsonDecode(triggeredRules) as List).cast<String>();
}

class RiskRepository {
  RiskRepository(this._db, {this._uuid = const Uuid()});

  static const String table = 'risk_assessments';
  static const String flagsTable = 'risk_flags';

  final AppDatabase _db;
  final Uuid _uuid;

  /// Saves [result] and its flags for [visit] and queues them behind it. Call it
  /// in the transaction that saves the visit.
  Future<LocalRiskAssessment> save(LocalVisit visit, RiskResult result, {required DateTime queuedAt, required String saveGroup}) async {
    final assessment = _assessmentOf(_uuid.v4(), visit, result);
    await _db.into(_db.riskAssessments).insert(assessment);
    await _db.enqueue(payloadOf(assessment), queuedAt: queuedAt, saveGroup: saveGroup);
    for (final flag in result.flags) {
      await _addFlag(visit, assessment.id, flag, result.rulesVersion, queuedAt: queuedAt, saveGroup: saveGroup);
    }
    return assessment;
  }

  /// Replaces the stored result of [visit] after its values were corrected (M5
  /// FE-4): the same record edited, with the flags that changed. Call it in the
  /// transaction that edits the visit.
  Future<LocalRiskAssessment> replace(LocalVisit visit, RiskResult result, {required DateTime queuedAt}) async {
    final stored = (await forVisit(visit.id))!;
    final assessment = _assessmentOf(stored.assessment.id, visit, result).copyWith(
      createdOnDevice: stored.assessment.createdOnDevice,
      serverSeq: Value(stored.assessment.serverSeq),
      version: Value(stored.assessment.version),
    );
    await _db.update(_db.riskAssessments).replace(assessment);
    await _db.enqueue(payloadOf(assessment), queuedAt: queuedAt, saveGroup: visit.id);
    final rows = await (_db.select(_db.riskFlags)
          ..where((f) => f.riskAssessmentId.equals(assessment.id) & f.deletedAt.isNull()))
        .get();
    for (final row in rows) {
      if (result.flags.contains((type: row.flagType, key: row.flagKey))) continue;
      final removed = row.copyWith(deletedAt: Value(queuedAt.toUtc()));
      await _db.update(_db.riskFlags).replace(removed);
      await _db.enqueue(flagPayloadOf(removed), queuedAt: queuedAt, saveGroup: visit.id);
    }
    for (final flag in result.flags) {
      if (stored.flags.contains(flag)) continue;
      await _addFlag(visit, assessment.id, flag, result.rulesVersion, queuedAt: queuedAt, saveGroup: visit.id);
    }
    return assessment;
  }

  static LocalRiskAssessment _assessmentOf(String id, LocalVisit visit, RiskResult result) {
    final model = result.model;
    return LocalRiskAssessment(
      id: id,
      areaId: visit.areaId,
      createdBy: visit.createdBy,
      createdOnDevice: visit.createdOnDevice,
      visitId: visit.id,
      pregnancyId: visit.pregnancyId,
      modelLevel: model?.level.name,
      modelProbabilities: model == null
          ? null
          : jsonEncode({for (final level in ModelLevel.values) level.name: model.probabilities[level.index]}),
      modelVersion: model?.modelVersion,
      inputSet: model?.inputSet.id,
      ruleResult: result.ruleResult.name,
      triggeredRules: jsonEncode(result.triggeredRules),
      rulesVersion: result.rulesVersion,
      finalLevel: result.finalLevel.name,
      isEmergency: result.isEmergency,
      explanationKey: result.explanationKey,
    );
  }

  /// The anaemia flag of a verified haemoglobin value (M6 FE-2). Call it in the
  /// transaction that saves the report.
  Future<void> addReportFlag({
    required String documentId,
    required String pregnancyId,
    required String flagKey,
    required String rulesVersion,
    required String? areaId,
    required String createdBy,
    required DateTime at,
  }) async {
    final flag = LocalRiskFlag(
      id: _uuid.v4(),
      areaId: areaId,
      createdBy: createdBy,
      createdOnDevice: at.toUtc(),
      healthDocumentId: documentId,
      pregnancyId: pregnancyId,
      flagType: 'anaemia',
      flagKey: flagKey,
      rulesVersion: rulesVersion,
    );
    await _db.into(_db.riskFlags).insert(flag);
    await _db.enqueue(flagPayloadOf(flag), queuedAt: at, saveGroup: documentId);
  }

  Future<void> _addFlag(
    LocalVisit visit,
    String assessmentId,
    RiskFlag value,
    String rulesVersion, {
    required DateTime queuedAt,
    required String saveGroup,
  }) async {
    final flag = LocalRiskFlag(
      id: _uuid.v4(),
      areaId: visit.areaId,
      createdBy: visit.createdBy,
      createdOnDevice: visit.createdOnDevice,
      riskAssessmentId: assessmentId,
      visitId: visit.id,
      pregnancyId: visit.pregnancyId,
      flagType: value.type,
      flagKey: value.key,
      rulesVersion: rulesVersion,
    );
    await _db.into(_db.riskFlags).insert(flag);
    await _db.enqueue(flagPayloadOf(flag), queuedAt: queuedAt, saveGroup: saveGroup);
  }

  /// The results of a pregnancy's visits, by visit ID.
  Future<Map<String, LocalRiskAssessment>> byVisit(String pregnancyId) async => {
    for (final row in await (_db.select(_db.riskAssessments)
          ..where((r) => r.pregnancyId.equals(pregnancyId) & r.deletedAt.isNull()))
        .get())
      row.visitId: row,
  };

  /// The result of one visit, or null for a visit saved before Module 4.
  Future<VisitRisk?> forVisit(String visitId) async {
    final assessment = await (_db.select(_db.riskAssessments)
          ..where((r) => r.visitId.equals(visitId) & r.deletedAt.isNull())
          ..limit(1))
        .getSingleOrNull();
    if (assessment == null) return null;
    // The order of the visits, never the phone's clock (LI-7).
    final visits = await (_db.select(_db.visits)
          ..where((v) => v.pregnancyId.equals(assessment.pregnancyId) & v.deletedAt.isNull())
          ..orderBy([
            (v) => OrderingTerm.asc(v.serverSeq.isNull()),
            (v) => OrderingTerm.asc(v.serverSeq),
            (v) => OrderingTerm.asc(v.rowId),
          ]))
        .get();
    final position = visits.indexWhere((v) => v.id == visitId);
    if (position < 0) return null;
    final results = await byVisit(assessment.pregnancyId);
    final flags = await (_db.select(_db.riskFlags)
          ..where((f) => f.riskAssessmentId.equals(assessment.id) & f.deletedAt.isNull())
          ..orderBy([(f) => OrderingTerm.asc(f.rowId)]))
        .get();
    return VisitRisk(
      visit: visits[position],
      assessment: assessment,
      flags: [for (final flag in flags) (type: flag.flagType, key: flag.flagKey)],
      levels: [
        for (final visit in visits.take(position + 1))
          if (results[visit.id] case final result?) result.level,
      ],
    );
  }

  /// The result as `/sync/push` takes it (docs/openapi.yaml, RiskAssessmentData).
  static Map<String, Object?> payloadOf(LocalRiskAssessment r) => syncPayload(
    table: table,
    id: r.id,
    areaId: r.areaId,
    createdOnDevice: r.createdOnDevice,
    deletedAt: r.deletedAt,
    data: {
      'visitId': r.visitId,
      'pregnancyId': r.pregnancyId,
      'modelLevel': r.modelLevel,
      'modelProbabilities': r.modelProbabilities == null ? null : jsonDecode(r.modelProbabilities!),
      'modelVersion': r.modelVersion,
      'inputSet': r.inputSet,
      'ruleResult': r.ruleResult,
      'triggeredRules': jsonDecode(r.triggeredRules),
      'rulesVersion': r.rulesVersion,
      'finalLevel': r.finalLevel,
      'isEmergency': r.isEmergency,
      'explanationKey': r.explanationKey,
    },
  );

  /// A flag as `/sync/push` takes it (docs/openapi.yaml, RiskFlagData).
  static Map<String, Object?> flagPayloadOf(LocalRiskFlag f) => syncPayload(
    table: flagsTable,
    id: f.id,
    areaId: f.areaId,
    createdOnDevice: f.createdOnDevice,
    deletedAt: f.deletedAt,
    data: {
      'riskAssessmentId': f.riskAssessmentId,
      'visitId': f.visitId,
      'healthDocumentId': ?f.healthDocumentId,
      'pregnancyId': f.pregnancyId,
      'flagType': f.flagType,
      'flagKey': f.flagKey,
      'rulesVersion': f.rulesVersion,
    },
  );
}
