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
  Future<void> save(LocalVisit visit, RiskResult result, {required DateTime queuedAt, required String saveGroup}) async {
    final model = result.model;
    final assessment = LocalRiskAssessment(
      id: _uuid.v4(),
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
    await _db.into(_db.riskAssessments).insert(assessment);
    await _db.enqueue(payloadOf(assessment), queuedAt: queuedAt, saveGroup: saveGroup);
    for (final (:type, :key) in result.flags) {
      final flag = LocalRiskFlag(
        id: _uuid.v4(),
        areaId: visit.areaId,
        createdBy: visit.createdBy,
        createdOnDevice: visit.createdOnDevice,
        riskAssessmentId: assessment.id,
        visitId: visit.id,
        pregnancyId: visit.pregnancyId,
        flagType: type,
        flagKey: key,
        rulesVersion: result.rulesVersion,
      );
      await _db.into(_db.riskFlags).insert(flag);
      await _db.enqueue(flagPayloadOf(flag), queuedAt: queuedAt, saveGroup: saveGroup);
    }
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
      'pregnancyId': f.pregnancyId,
      'flagType': f.flagType,
      'flagKey': f.flagKey,
      'rulesVersion': f.rulesVersion,
    },
  );
}
