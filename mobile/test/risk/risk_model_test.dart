import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:mediqore/clinical/maternal_rules.dart';
import 'package:mediqore/risk/risk_model.dart';

import '../support/risk_models.dart';

void main() {
  const usual = ModelInputs(age: 26, systolicBpMmhg: 124, diastolicBpMmhg: 82, temperatureF: 98.6, pulseBpm: 80);
  const withGlucose = ModelInputs(
    age: 26,
    systolicBpMmhg: 124,
    diastolicBpMmhg: 82,
    temperatureF: 98.6,
    pulseBpm: 80,
    fastingGlucoseMmolL: 5,
  );
  final fake = FakeRunner();
  setUp(() {
    fake
      ..broken = false
      ..probabilities = const [0.9, 0.08, 0.02]
      ..asked.clear();
  });
  Future<RiskModel?> load([Map<String, Uint8List?> changed = const {}]) =>
      RiskModel.load(bundle: FileBundle(changed), openRunner: (_) => fake);

  test('the six-feature model runs only with a glucose value', () async {
    final model = (await load())!;
    expect(model.predict(usual)!.inputSet, InputSet.five);
    expect(fake.asked.single, [124, 82, 98.6, 80, 26]);
    expect(model.predict(withGlucose)!.inputSet, InputSet.six);
    expect(fake.asked.last, [124, 82, 98.6, 80, 26, 5]);
  });

  test('a missing or damaged file leaves the other input set, and none leaves no model', () async {
    const five = '${RiskModel.folder}/five_feature.onnx';
    const six = '${RiskModel.folder}/six_feature.onnx';
    final damaged = File(six).readAsBytesSync()..[100] ^= 1;
    final model = (await load({six: damaged}))!;
    expect(model.has(InputSet.six), isFalse);
    expect(model.predict(withGlucose)!.inputSet, InputSet.five);
    expect(await load({five: null, six: null}), isNull);
    expect(await load({RiskModel.manifestAsset: null}), isNull);
    expect(await load({RiskModel.manifestAsset: utf8.encode('{')}), isNull);
    expect(await load({RiskModel.explanationsAsset: null}), isNull);
  });

  test('phrases of another model version are not used', () async {
    final lookup = jsonDecode(File(RiskModel.explanationsAsset).readAsStringSync()) as Map<String, dynamic>;
    lookup['model_version'] = 'other';
    expect(await load({RiskModel.explanationsAsset: utf8.encode(jsonEncode(lookup))}), isNull);
  });

  test('a model that fails or answers nonsense gives no result', () async {
    final model = (await load())!;
    fake.broken = true;
    expect(model.predict(withGlucose), isNull);
    fake.broken = false;
    for (final nonsense in [
      const [0.5, 0.5],
      const [double.nan, 0.5, 0.5],
      const [2.0, -1.0, 0.0],
    ]) {
      fake.probabilities = nonsense;
      expect(model.predict(usual), isNull);
    }
  });

  test('the class: high from the threshold on, else the likelier, the higher on a tie', () {
    expect(RiskModel.levelOf([0.5, 0.1, 0.4], 0.4), ModelLevel.high);
    expect(RiskModel.levelOf([0.5, 0.11, 0.39], 0.4), ModelLevel.low);
    expect(RiskModel.levelOf([0.2, 0.45, 0.35], 0.4), ModelLevel.mid);
    expect(RiskModel.levelOf([0.31, 0.31, 0.38], 0.4), ModelLevel.mid);
  });

  test('values outside the training data count as the nearest one in it', () async {
    final manifest = jsonDecode(File(RiskModel.manifestAsset).readAsStringSync()) as Map<String, dynamic>;
    final clip = ((manifest['input_sets'] as Map)['five_feature'] as Map)['clip'] as Map<String, dynamic>;
    (await load())!.predict(
      const ModelInputs(age: 5, systolicBpMmhg: 300, diastolicBpMmhg: 82, temperatureF: 98.6, pulseBpm: 80),
    );
    expect(fake.asked.single, [(clip['SystolicBP'] as List)[1], 82, 98.6, 80, (clip['Age'] as List)[0]]);
  });

  test('every phrase the lookup can give is there in both languages (M4 FE-2)', () async {
    final model = (await load())!;
    final lookup = jsonDecode(File(RiskModel.explanationsAsset).readAsStringSync()) as Map<String, dynamic>;
    final keys = {
      for (final level in ModelLevel.values) '${level.name}.general',
      for (final levels in (lookup['input_sets'] as Map).values)
        for (final reasons in (levels as Map).values)
          for (final reason in reasons as List) (reason as Map)['key'] as String,
    };
    for (final key in keys) {
      expect(model.explanations.phrase(key, 'ur'), isNotEmpty);
      expect(model.explanations.phrase(key, 'en'), isNotEmpty);
    }
    expect(model.explanations.matching('five_feature', 'high', {'SystolicBP': 125}), ['high.general']);
  });
}
