// M4 FE-1: on-device inference with ONNX Runtime, fully offline. The models are
// a few hundred kilobytes and answer in milliseconds, so they run directly.
import 'dart:typed_data';

import 'package:onnxruntime_v2/onnxruntime_v2.dart';

import 'risk_model.dart';

class OnnxRunner implements ModelRunner {
  /// Opens a model file; throws when it is not a valid ONNX model.
  OnnxRunner(Uint8List model) {
    final options = OrtSessionOptions()
      ..setIntraOpNumThreads(1)
      ..setInterOpNumThreads(1);
    try {
      _session = OrtSession.fromBuffer(model, options);
    } finally {
      options.release();
    }
  }

  /// The probability output (ml/mediqore_ml/export.py, plain tensor, no ZipMap).
  static const String output = 'probabilities';

  late final OrtSession _session;

  @override
  List<double> run(List<double> features) {
    final input = OrtValueTensor.createTensorWithDataList(Float32List.fromList(features), [1, features.length]);
    final options = OrtRunOptions();
    List<OrtValue?> outputs = const [];
    try {
      outputs = _session.run(options, {_session.inputNames.single: input}, [output]);
      return ((outputs.single!.value as List).single as List).cast<double>();
    } finally {
      input.release();
      options.release();
      for (final value in outputs) {
        value?.release();
      }
    }
  }
}
