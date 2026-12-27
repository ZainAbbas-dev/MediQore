import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mediqore/clinical/maternal_rules.dart';
import 'package:mediqore/clinical/risk_level.dart';
import 'package:mediqore/data/visit_repository.dart';
import 'package:mediqore/risk/risk_assessor.dart';
import 'package:mediqore/risk/risk_model.dart';

import '../helpers.dart';
import '../support/risk_models.dart';

/// M4 FE-1: the bundled ONNX files, run by ONNX Runtime from Dart, give the
/// answers of the Python pipeline on fixed made-up inputs (ml/mediqore_ml/train.py).
void main() {
  final file = jsonDecode(File('test/risk/model-vectors.json').readAsStringSync()) as Map<String, dynamic>;
  final vectors = (file['vectors'] as List).cast<Map<String, dynamic>>();

  test('Dart and Python agree on every vector, and answer in well under a second', () async {
    final model = (await RiskModel.load(bundle: FileBundle()))!;
    expect(model.version, file['model_version']);
    final watch = Stopwatch()..start();
    for (final vector in vectors) {
      final f = (vector['features'] as Map<String, dynamic>).map((k, v) => MapEntry(k, (v as num).toDouble()));
      final result = model.predict(
        ModelInputs(
          age: f['Age']!,
          systolicBpMmhg: f['SystolicBP']!,
          diastolicBpMmhg: f['DiastolicBP']!,
          temperatureF: f['BodyTemp']!,
          pulseBpm: f['HeartRate']!,
          fastingGlucoseMmolL: f['FastingGlucose'],
        ),
      )!;
      final expected = (vector['probabilities'] as List).cast<num>();
      for (var i = 0; i < 3; i++) {
        expect(result.probabilities[i], closeTo(expected[i], 1e-4), reason: '$vector');
      }
      expect(result.inputSet.id, vector['input_set']);
      expect(result.level.name, vector['level'], reason: '$vector');
      expect(result.explanationKeys.first, vector['explanation'], reason: '$vector');
    }
    expect(watch.elapsedMilliseconds / vectors.length, lessThan(1000));
    expect({for (final v in vectors) v['input_set']}, {'five_feature', 'six_feature'});
    expect({for (final v in vectors) v['level']}, {'low', 'mid', 'high'});
  }, skip: hasOnnxRuntime ? false : 'needs LD_LIBRARY_PATH (mobile/AGENTS.md)');

  test('the real models and the rules give the right colour on everyday and danger readings (A4)', () async {
    final assessor = RiskAssessor(loadModel: () => RiskModel.load(bundle: FileBundle()));
    final day = DateTime(2026, 12, 20, 10);
    Future<RiskLevel> level(
      int systolic,
      int diastolic, {
      int pulse = 80,
      double celsius = 37,
      double? sugar,
      int age = 25,
      ModelLevel? model,
    }) async {
      final result = await assessor.assess(
        VisitInput(
          pregnancyId: 'p',
          systolicBpMmhg: systolic,
          diastolicBpMmhg: diastolic,
          pulseBpm: pulse,
          temperatureC: celsius,
          bloodSugarValue: sugar,
          bloodSugarUnit: 'mmol_l',
          bloodSugarFasting: true,
          bloodSugarMeasuredOn: '2026-12-20',
          bloodSugarSource: 'glucometer',
        ),
        rules: clinicalRules,
        visitedAt: day,
        ageAtRegistration: age,
        registeredAt: DateTime(2026, 6),
        history: null,
      );
      expect(result.model!.inputSet.id, sugar == null ? 'five_feature' : 'six_feature');
      if (model != null) expect(result.model!.level, model, reason: '$systolic/$diastolic $sugar');
      return result.finalLevel;
    }

    for (final sugar in [null, 4.6]) {
      for (final (systolic, diastolic) in [(95, 62), (100, 65), (110, 70), (120, 80), (130, 84)]) {
        expect(await level(systolic, diastolic, sugar: sugar), RiskLevel.green, reason: '$systolic/$diastolic $sugar');
      }
      expect(await level(140, 90, sugar: sugar, model: ModelLevel.mid), RiskLevel.yellow);
      for (final age in [16, 38, 42]) {
        expect(
          await level(110, 70, age: age, sugar: sugar),
          RiskLevel.green,
          reason: 'age $age is a flag, not a level',
        );
      }
      expect(await level(110, 70, celsius: 38, sugar: sugar), isNot(RiskLevel.green));
      expect(await level(165, 105, sugar: sugar), RiskLevel.red);
      expect(await level(85, 55, sugar: sugar), RiskLevel.red, reason: 'low BP');
      expect(await level(110, 70, celsius: 39, sugar: sugar), isNot(RiskLevel.green));
      expect(await level(110, 70, pulse: 125, sugar: sugar), isNot(RiskLevel.green));
    }
    expect(await level(110, 70, sugar: 7.5), isNot(RiskLevel.green));
  }, skip: hasOnnxRuntime ? false : 'needs LD_LIBRARY_PATH (mobile/AGENTS.md)');

  test('a file with the right name but no model in it is refused by the runtime', () async {
    final manifest = jsonDecode(File(RiskModel.manifestAsset).readAsStringSync()) as Map<String, dynamic>;
    final junk = utf8.encode('not a model');
    for (final entry in (manifest['input_sets'] as Map).values.cast<Map<String, dynamic>>()) {
      entry['sha256'] = sha256.convert(junk).toString();
    }
    final model = await RiskModel.load(
      bundle: FileBundle({
        RiskModel.manifestAsset: utf8.encode(jsonEncode(manifest)),
        '${RiskModel.folder}/five_feature.onnx': junk,
        '${RiskModel.folder}/six_feature.onnx': junk,
      }),
    );
    expect(model, isNull);
  });
}
