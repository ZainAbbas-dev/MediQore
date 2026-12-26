import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mediqore/risk/risk_model.dart';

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
