// M4 FE-1: the risk model on the phone. The five- and six-feature ONNX files and
// their manifest are made by ml/ (python -m mediqore_ml.train) and bundled in
// assets/risk/. A file that is missing, damaged or not the one the manifest
// names is not used: the danger-sign rules then run alone.
import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/services.dart';

import '../clinical/maternal_rules.dart' show ModelLevel;
import 'onnx_runner.dart';
import 'risk_explanations.dart';

/// Runs one ONNX file: the features in, the probabilities of low, mid and high out.
abstract interface class ModelRunner {
  List<double> run(List<double> features);
}

/// The two input sets of BO-2; [id] is stored on every result.
enum InputSet {
  five('five_feature'),
  six('six_feature');

  const InputSet(this.id);

  final String id;
}

/// What the model reads, already in the units of the training data (M4 FE-1):
/// years, mmHg, °F, beats per minute and fasting glucose in mmol/L.
class ModelInputs {
  const ModelInputs({
    required this.age,
    required this.systolicBpMmhg,
    required this.diastolicBpMmhg,
    required this.temperatureF,
    required this.pulseBpm,
    this.fastingGlucoseMmolL,
  });

  final double age;
  final double systolicBpMmhg;
  final double diastolicBpMmhg;
  final double temperatureF;
  final double pulseBpm;

  /// Null unless the visit has a glucose reading the six-feature model may use.
  final double? fastingGlucoseMmolL;

  /// By the names of the training columns (ml/mediqore_ml/dataset.py).
  Map<String, double> get byFeature => {
    'Age': age,
    'SystolicBP': systolicBpMmhg,
    'DiastolicBP': diastolicBpMmhg,
    'BodyTemp': temperatureF,
    'HeartRate': pulseBpm,
    'FastingGlucose': ?fastingGlucoseMmolL,
  };
}

/// The model's answer for one visit, with what is needed to trace it later.
class ModelResult {
  const ModelResult({
    required this.level,
    required this.probabilities,
    required this.inputSet,
    required this.modelVersion,
    required this.explanationKeys,
  });

  final ModelLevel level;

  /// Of low, mid and high, in that order.
  final List<double> probabilities;
  final InputSet inputSet;
  final String modelVersion;

  /// The phrases of the SHAP lookup that match, the strongest first (M4 FE-2).
  final List<String> explanationKeys;
}

class _InputSetModel {
  _InputSetModel({required this.features, required this.clip, required this.highThreshold, required this.runner});

  final List<String> features;
  final Map<String, (double, double)> clip;
  final double highThreshold;
  final ModelRunner runner;
}

class RiskModel {
  RiskModel._(this.version, this.glucoseWindowDays, this._sets, this.explanations);

  static const String folder = 'assets/risk';
  static const String manifestAsset = '$folder/risk-model.json';
  static const String explanationsAsset = '$folder/risk-explanations.json';

  final String version;

  /// How many days before the visit a glucose reading may have been measured
  /// for the six-feature model; 0 means the day of the visit.
  final int glucoseWindowDays;
  final Map<InputSet, _InputSetModel> _sets;
  final RiskExplanations explanations;

  /// Reads the bundled model, or returns null when no usable model file is
  /// there. One damaged file does not stop the other input set.
  static Future<RiskModel?> load({
    AssetBundle? bundle,
    ModelRunner Function(Uint8List bytes)? openRunner,
  }) async {
    final assets = bundle ?? rootBundle;
    final Map<String, dynamic> manifest;
    final RiskExplanations explanations;
    try {
      manifest = jsonDecode(await assets.loadString(manifestAsset)) as Map<String, dynamic>;
      explanations = RiskExplanations.fromJson(
        jsonDecode(await assets.loadString(explanationsAsset)) as Map<String, dynamic>,
      );
      if (explanations.modelVersion != manifest['version']) return null;
    } catch (_) {
      return null;
    }

    final sets = <InputSet, _InputSetModel>{};
    for (final set in InputSet.values) {
      try {
        final entry = (manifest['input_sets'] as Map<String, dynamic>)[set.id] as Map<String, dynamic>;
        final data = await assets.load('$folder/${entry['file']}');
        final bytes = Uint8List.sublistView(data);
        if (sha256.convert(bytes).toString() != entry['sha256']) continue;
        sets[set] = _InputSetModel(
          features: (entry['features'] as List).cast<String>(),
          clip: {
            for (final MapEntry(:key, :value) in (entry['clip'] as Map<String, dynamic>).entries)
              key: (((value as List)[0] as num).toDouble(), (value[1] as num).toDouble()),
          },
          highThreshold: (entry['high_risk_threshold'] as num).toDouble(),
          runner: (openRunner ?? OnnxRunner.new)(bytes),
        );
      } catch (_) {
        // The runtime reports a damaged file or a missing native library with
        // errors as well as exceptions; both mean this input set cannot run.
        continue;
      }
    }
    return sets.isEmpty ? null : RiskModel._(manifest['version'] as String, manifest['glucose_window_days'] as int, sets, explanations);
  }

  bool has(InputSet set) => _sets.containsKey(set);

  /// The model's result for one visit, or null when it cannot give one. The
  /// six-feature model runs only with a usable glucose reading; without it, or
  /// when that file cannot run, the five-feature model does.
  ModelResult? predict(ModelInputs inputs) {
    for (final set in [if (inputs.fastingGlucoseMmolL != null) InputSet.six, InputSet.five]) {
      final model = _sets[set];
      if (model == null) continue;
      final values = <String, double>{
        for (final name in model.features) name: _clipped(inputs.byFeature[name]!, model.clip[name]!),
      };
      final List<double> probabilities;
      try {
        probabilities = model.runner.run([for (final name in model.features) values[name]!]);
      } catch (_) {
        continue;
      }
      if (probabilities.length != 3 || probabilities.any((p) => !p.isFinite || p < 0 || p > 1.0001)) continue;
      final level = levelOf(probabilities, model.highThreshold);
      return ModelResult(
        level: level,
        probabilities: [for (final p in probabilities) p > 1 ? 1 : p],
        inputSet: set,
        modelVersion: version,
        explanationKeys: explanations.matching(set.id, level.name, values),
      );
    }
    return null;
  }

  /// The class for [probabilities] of low, mid and high: high from the tuned
  /// threshold on, otherwise the likelier of the other two, the higher on a tie.
  /// The same rule as `classes_from_probabilities` in ml/mediqore_ml/evaluate.py.
  static ModelLevel levelOf(List<double> probabilities, double highThreshold) {
    final [low, mid, high] = probabilities;
    if (high >= highThreshold) return ModelLevel.high;
    return mid >= low ? ModelLevel.mid : ModelLevel.low;
  }

  // A value the training data never saw counts as the nearest one it did.
  static double _clipped(double value, (double, double) range) => value.clamp(range.$1, range.$2);
}
