// M4 FE-4, M5 FE-1, FE-2: the words for the IDs of the Clinical Rules Table, for
// the risk result, the emergency screen, its SMS and the referral.
import '../clinical/clinical_rules.dart';
import '../clinical/maternal_rules.dart';
import '../data/app_database.dart';
import '../data/risk_repository.dart';
import '../l10n/app_localizations.dart';

/// The words for a danger-sign rule of the Clinical Rules Table; a rule added
/// to the table later shows its ID until it gets its words.
String dangerRuleText(AppLocalizations l10n, String id) => switch (id) {
  'severe_hypertension' => l10n.ruleSevereHypertension,
  'raised_bp_with_symptom' => l10n.ruleRaisedBpWithSymptom,
  'vaginal_bleeding' => l10n.ruleVaginalBleeding,
  'convulsions' => l10n.dangerConvulsions,
  'severe_headache_with_blurred_vision' => l10n.ruleHeadacheWithVision,
  'severe_abdominal_pain' => l10n.dangerAbdominalPain,
  'fast_or_difficult_breathing' => l10n.dangerBreathing,
  'fever_with_weakness' => l10n.dangerFeverWeakness,
  'high_fever_with_danger_sign' => l10n.ruleHighFever,
  'absent_or_reduced_fetal_movement' => l10n.ruleFetalMovement,
  'severe_anaemia_signs' => l10n.riskFlagAnaemiaSevere,
  'raised_bp' => l10n.ruleRaisedBp,
  _ => id,
};

String riskFlagText(AppLocalizations l10n, RiskFlag flag) => switch (flag.type) {
  'obstetric' => obstetricFlagText(l10n, flag.key),
  'swelling' => l10n.fieldSwelling,
  _ => switch (flag.key) {
    'anaemia_signs_present' => l10n.riskFlagAnaemiaPresent,
    'anaemia_signs_severe' => l10n.riskFlagAnaemiaSevere,
    _ => flag.key,
  },
};

/// The words for an obstetric history flag of the Clinical Rules Table; a flag
/// added to the table later shows its ID until it gets its words.
String obstetricFlagText(AppLocalizations l10n, String id) => switch (id) {
  'previous_c_section' => l10n.flagPreviousCSection,
  'previous_stillbirth' => l10n.flagPreviousStillbirth,
  'grand_multiparity' => l10n.flagGrandMultiparity,
  'known_medical_condition' => l10n.flagKnownMedicalCondition,
  'adolescent_pregnancy' => l10n.flagAdolescentPregnancy,
  'advanced_maternal_age' => l10n.flagAdvancedMaternalAge,
  _ => id,
};

/// The words for one of a referral's stored risk factors: a rule, a flag, or
/// the model's phrase, which on its own reads "high risk (AI result)".
String riskFactorText(AppLocalizations l10n, String id) {
  if (id.contains('.')) return l10n.referralFactorModel;
  final rule = dangerRuleText(l10n, id);
  if (rule != id) return rule;
  final obstetric = obstetricFlagText(l10n, id);
  if (obstetric != id) return obstetric;
  return riskFlagText(l10n, (type: id == 'swelling' ? id : 'anaemia', key: id));
}

/// "170/112", left to right in both languages.
String bpText(LocalVisit visit) => '\u2066${visit.systolicBpMmhg ?? '–'}/${visit.diastolicBpMmhg ?? '–'}\u2069';

String temperatureText(AppLocalizations l10n, LocalVisit visit) =>
    '\u2066${visit.temperatureC ?? '–'} ${l10n.unitCelsius}\u2069';

/// The rules that made this visit an Emergency; raised BP alone did not.
List<String> emergencyRules(ClinicalRules rules, LocalRiskAssessment assessment) =>
    assessment.triggeredRuleIds.where(rules.maternal.isEmergencyRule).toList();

/// The signs behind an Emergency, with the measured value where one decided.
List<String> emergencySigns(AppLocalizations l10n, ClinicalRules rules, LocalRiskAssessment assessment, LocalVisit visit) => [
  for (final id in emergencyRules(rules, assessment))
    switch (rules.maternal.fieldsOf(id)) {
      final fields when fields.contains('systolicBpMmhg') => '${dangerRuleText(l10n, id)}: ${bpText(visit)}',
      final fields when fields.contains('temperatureC') => '${dangerRuleText(l10n, id)}: ${temperatureText(l10n, visit)}',
      _ => dangerRuleText(l10n, id),
    },
];
