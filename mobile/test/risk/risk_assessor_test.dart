import 'package:flutter_test/flutter_test.dart';
import 'package:mediqore/clinical/maternal_rules.dart';
import 'package:mediqore/clinical/risk_level.dart';
import 'package:mediqore/data/visit_repository.dart';
import 'package:mediqore/risk/risk_assessor.dart';
import 'package:mediqore/risk/risk_model.dart';

import '../helpers.dart';
import '../support/risk_models.dart';

void main() {
  final day = DateTime(2026, 12, 20, 10);
  late FakeRunner runner;
  setUp(() => runner = FakeRunner());

  VisitInput visit({
    int? systolic = 124,
    int? diastolic = 82,
    int? pulse = 80,
    double? temperature = 37,
    double? sugar,
    String? unit = 'mmol_l',
    bool? fasting = true,
    String? measuredOn = '2026-12-20',
    String? source = 'glucometer',
    String anaemia = 'none',
    bool bleeding = false,
    bool swelling = false,
  }) => VisitInput(
    pregnancyId: 'p',
    systolicBpMmhg: systolic,
    diastolicBpMmhg: diastolic,
    pulseBpm: pulse,
    temperatureC: temperature,
    bloodSugarValue: sugar,
    bloodSugarUnit: unit,
    bloodSugarFasting: fasting,
    bloodSugarMeasuredOn: measuredOn,
    bloodSugarSource: source,
    anaemiaSigns: anaemia,
    bleeding: bleeding,
    swelling: swelling,
  );

  Future<RiskResult> assess(VisitInput input, {int? age = 26, Map<String, Object?>? history, RiskAssessor? assessor}) =>
      (assessor ?? fakeRiskAssessor(runner)).assess(
        input,
        rules: clinicalRules,
        visitedAt: day,
        ageAtRegistration: age,
        registeredAt: DateTime(2026, 6),
        history: history,
      );

  group('model inputs (M4 FE-1)', () {
    ModelInputs? inputs(VisitInput input, {int? age = 26}) => RiskAssessor.modelInputs(
      input,
      age: age,
      visitedAt: day,
      mgDlPerMmolL: 18,
      glucoseWindowDays: 0,
    );

    test('temperature goes in as °F and mg/dL as mmol/L', () {
      final converted = inputs(visit(temperature: 37.5, sugar: 90, unit: 'mg_dl'))!;
      expect(converted.temperatureF, closeTo(99.5, 1e-9));
      expect(converted.fastingGlucoseMmolL, 5);
      expect(inputs(visit(sugar: 5.4))!.fastingGlucoseMmolL, 5.4);
    });

    test('a glucose reading counts only when fasting, of this day, with unit and source', () {
      for (final unusable in [
        visit(),
        visit(sugar: 5.4, fasting: null),
        visit(sugar: 5.4, fasting: false),
        visit(sugar: 5.4, measuredOn: '2026-12-19'),
        visit(sugar: 5.4, measuredOn: '2026-12-21'),
        visit(sugar: 5.4, measuredOn: null),
        visit(sugar: 5.4, unit: null),
        visit(sugar: 5.4, source: null),
      ]) {
        final result = inputs(unusable)!;
        expect(result.fastingGlucoseMmolL, isNull);
        expect(result.byFeature, isNot(contains('FastingGlucose')));
      }
    });

    test('without any one of the five values there is nothing for the model', () {
      expect(inputs(visit(systolic: null)), isNull);
      expect(inputs(visit(diastolic: null)), isNull);
      expect(inputs(visit(pulse: null)), isNull);
      expect(inputs(visit(temperature: null)), isNull);
      expect(inputs(visit(), age: null), isNull);
    });

    test('the age on the day of the visit adds the whole years since registration', () {
      int? on(DateTime d) => RiskAssessor.ageOn(d, age: 26, recordedAt: DateTime(2025, 12, 20));
      expect(on(DateTime(2026, 12, 19)), 26);
      expect(on(DateTime(2026, 12, 20)), 27);
      expect(on(DateTime(2025, 1)), 26);
    });
  });

  test('a healthy visit is Green from the model, with its phrase and versions', () async {
    final result = await assess(visit());
    expect(result.finalLevel, RiskLevel.green);
    expect(result.model!.inputSet, InputSet.five);
    expect(result.explanationKey, startsWith('low.'));
    expect(result.rulesVersion, clinicalRules.version);
    expect(result.isEmergency, isFalse);
  });

  test('the higher of the model and the rules wins; only a rule makes an Emergency', () async {
    final bleeding = await assess(visit(bleeding: true));
    expect((bleeding.finalLevel, bleeding.isEmergency, bleeding.explanationKey), (RiskLevel.red, true, null));
    expect(bleeding.triggeredRules, ['vaginal_bleeding']);
    expect(bleeding.model!.level, ModelLevel.low);

    runner.probabilities = const [0, 0.05, 0.95];
    final model = await assess(visit(systolic: 142));
    expect((model.finalLevel, model.isEmergency), (RiskLevel.red, false));
    expect(model.ruleResult, RuleResult.yellow);
    expect(model.explanationKey, startsWith('high.'));

    runner.probabilities = const [0.9, 0.1, 0];
    expect((await assess(visit(systolic: 142))).finalLevel, RiskLevel.yellow);
  });

  test('without a model the danger-sign rules still run', () async {
    for (final assessor in [
      RiskAssessor(loadModel: () async => null),
      RiskAssessor(loadModel: () => throw StateError('no assets')),
      fakeRiskAssessor(runner..broken = true),
    ]) {
      final clear = await assess(visit(), assessor: assessor);
      expect((clear.model, clear.finalLevel, clear.explanationKey), (null, RiskLevel.green, null));
      final danger = await assess(visit(bleeding: true), assessor: assessor);
      expect((danger.finalLevel, danger.isEmergency), (RiskLevel.red, true));
    }
    final noPulse = await assess(visit(pulse: null));
    expect(noPulse.model, isNull);
  });

  test('flags stay beside the colour (SRS FR4.5)', () async {
    final result = await assess(
      visit(swelling: true, anaemia: 'present'),
      history: {'age': 26, 'previousPregnancies': 2, 'previousCSections': 1, 'stillbirths': 0, 'knownConditions': null},
    );
    expect(result.finalLevel, RiskLevel.green);
    expect(result.flags, [
      (type: 'obstetric', key: 'previous_c_section'),
      (type: 'anaemia', key: 'anaemia_signs_present'),
      (type: 'swelling', key: result.flags.last.key),
    ]);
  });
}
