import 'dart:convert';
import 'dart:ffi';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:mediqore/risk/risk_assessor.dart';
import 'package:mediqore/risk/risk_model.dart';

/// Reads the app's assets from disk, without the test clock; [changed] replaces
/// some of them (null: missing).
class FileBundle extends CachingAssetBundle {
  FileBundle([this.changed = const {}]);

  final Map<String, Uint8List?> changed;

  @override
  Future<ByteData> load(String key) async {
    final bytes = changed.containsKey(key) ? changed[key] : File(key).readAsBytesSync();
    if (bytes == null) throw StateError('no asset $key');
    return ByteData.sublistView(bytes);
  }

  @override
  Future<String> loadString(String key, {bool cache = true}) async =>
      utf8.decode(Uint8List.sublistView(await load(key)));
}

/// A model that answers what the test says, and remembers what it was asked.
class FakeRunner implements ModelRunner {
  List<double> probabilities = const [0.9, 0.08, 0.02];
  bool broken = false;
  final List<List<double>> asked = [];

  @override
  List<double> run(List<double> features) {
    if (broken) throw StateError('the model cannot run');
    asked.add(features);
    return probabilities;
  }
}

/// The bundled manifest and phrases with [runner] in place of ONNX Runtime.
RiskAssessor fakeRiskAssessor(FakeRunner runner) =>
    RiskAssessor(loadModel: () => RiskModel.load(bundle: FileBundle(), openRunner: (_) => runner));

/// Whether the package's desktop ONNX Runtime can be found, so the real model
/// files run in a test. It is on the library path in CI (.github/workflows/ci.yml)
/// and when a developer sets it (mobile/AGENTS.md, Commands); in CI it must be there.
bool get hasOnnxRuntime {
  try {
    DynamicLibrary.open('libonnxruntime.so.1.22.0');
    return true;
  } on ArgumentError {
    if (Platform.environment['CI'] == 'true') rethrow;
    return false;
  }
}
