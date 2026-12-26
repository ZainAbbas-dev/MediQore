// M4 FE-1, FE-4: the risk result of one visit, worked out on the phone without a
// connection: the danger-sign rules always, the model when it can run, and the
// higher of the two as the final level.
import '../clinical/clinical_rules.dart';
import '../clinical/maternal_rules.dart';
import '../clinical/risk_level.dart';
import '../data/visit_repository.dart';
import 'risk_model.dart';

/// Everything a stored result keeps, so it can be traced later (LI-2, LI-12).
class RiskResult {
  const RiskResult({
    required this.model,
    required this.ruleResult,
    required this.triggeredRules,
    required this.rulesVersion,
    required this.finalLevel,
    required this.explanationKey,
    required this.flags,
  });

  /// Null when only the danger-sign rules ran ("AI assessment not available").
  final ModelResult? model;
  final RuleResult ruleResult;
  final List<String> triggeredRules;
  final String rulesVersion;
  final RiskLevel finalLevel;

  /// The strongest matching phrase, when the model set the level.
  final String? explanationKey;
  final List<RiskFlag> flags;

  /// Only a danger-sign rule makes an Emergency, never the model alone.
  bool get isEmergency => ruleResult == RuleResult.emergency;
}

class RiskAssessor {
  RiskAssessor({required this._loadModel});

  final Future<RiskModel?> Function() _loadModel;
  Future<RiskModel?>? _model;

  /// The bundled model, read once; null when it cannot run.
  Future<RiskModel?> get model => _model ??= _read();

  Future<RiskModel?> _read() async {
    try {
      return await _loadModel();
    } catch (_) {
      return null;
    }
  }

  /// Assesses [visit]. [ageAtRegistration] is the age on the woman's record and
  /// [registeredAt] when it was asked. [history] has the fields of the
  /// obstetric history flags (M2 FE-2).
  Future<RiskResult> assess(
    VisitInput visit, {
    required ClinicalRules rules,
    required DateTime visitedAt,
    int? ageAtRegistration,
    DateTime? registeredAt,
    Map<String, Object?>? history,
  }) async {
    final outcome = rules.maternal.evaluate(visit.signs);
    final loaded = await model;
    final inputs = loaded == null
        ? null
        : modelInputs(
            visit,
            age: ageOn(visitedAt, age: ageAtRegistration, recordedAt: registeredAt),
            visitedAt: visitedAt,
            mgDlPerMmolL: rules.visitRanges.mgDlPerMmolL,
            glucoseWindowDays: loaded.glucoseWindowDays,
          );
    final result = inputs == null ? null : loaded!.predict(inputs);
    final rulesDecide = rules.maternal.rulesSetLevel(result?.level, outcome.result);
    return RiskResult(
      model: result,
      ruleResult: outcome.result,
      triggeredRules: outcome.triggered,
      rulesVersion: rules.version,
      finalLevel: rules.maternal.finalLevel(result?.level, outcome.result),
      explanationKey: rulesDecide ? null : result?.explanationKeys.first,
      flags: [
        if (history != null)
          for (final flag in rules.obstetricFlags(history)) (type: 'obstetric', key: flag),
        // What the LHW recorded, shown again beside the colour (SRS FR4.5). The
        // flag from a verified haemoglobin value comes with M6 FE-2.
        if (visit.anaemiaSigns != 'none') (type: 'anaemia', key: 'anaemia_signs_${visit.anaemiaSigns}'),
        ...outcome.flags,
      ],
    );
  }

  /// The age on the day of the visit: the age asked at registration plus the
  /// whole years since. The birthday itself is not known.
  static int? ageOn(DateTime visitedAt, {required int? age, required DateTime? recordedAt}) {
    if (age == null || recordedAt == null) return age;
    final from = recordedAt.toLocal();
    final to = visitedAt.toLocal();
    var years = to.year - from.year;
    if (to.month < from.month || (to.month == from.month && to.day < from.day)) years--;
    return years > 0 ? age + years : age;
  }

  /// The visit in the units of the training data (M4 FE-1): °C to °F and mg/dL
  /// to mmol/L. Null when a value the model needs was not recorded; nothing is
  /// ever filled in for it.
  static ModelInputs? modelInputs(
    VisitInput visit, {
    required int? age,
    required DateTime visitedAt,
    required double mgDlPerMmolL,
    required int glucoseWindowDays,
  }) {
    final VisitInput(:systolicBpMmhg, :diastolicBpMmhg, :temperatureC, :pulseBpm) = visit;
    if (age == null || systolicBpMmhg == null || diastolicBpMmhg == null || temperatureC == null || pulseBpm == null) {
      return null;
    }
    return ModelInputs(
      age: age.toDouble(),
      systolicBpMmhg: systolicBpMmhg.toDouble(),
      diastolicBpMmhg: diastolicBpMmhg.toDouble(),
      temperatureF: temperatureC * 9 / 5 + 32,
      pulseBpm: pulseBpm.toDouble(),
      fastingGlucoseMmolL: _usableGlucose(visit, visitedAt, mgDlPerMmolL, glucoseWindowDays),
    );
  }

  // The six-feature model was trained on fasting glucose. A reading counts only
  // when it is recorded as fasting, with a known unit, source and date, and was
  // measured on the day of the visit (or within the model's window).
  static double? _usableGlucose(VisitInput visit, DateTime visitedAt, double mgDlPerMmolL, int windowDays) {
    final value = visit.bloodSugarValue;
    final measured = DateTime.tryParse(visit.bloodSugarMeasuredOn ?? '');
    if (value == null || visit.bloodSugarFasting != true || visit.bloodSugarSource == null || measured == null) return null;
    final local = visitedAt.toLocal();
    final daysBefore = DateTime.utc(local.year, local.month, local.day)
        .difference(DateTime.utc(measured.year, measured.month, measured.day))
        .inDays;
    if (daysBefore < 0 || daysBefore > windowDays) return null;
    return switch (visit.bloodSugarUnit) {
      'mmol_l' => value,
      'mg_dl' => value / mgDlPerMmolL,
      _ => null,
    };
  }
}
