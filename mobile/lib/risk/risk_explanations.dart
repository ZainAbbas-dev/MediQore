// M4 FE-2: the clinical phrases that explain a model result, offline. SHAP runs
// during training only (ml/mediqore_ml/explain.py); it leaves this lookup table:
// for each input set and class, ranges of the inputs, the strongest first, each with a phrase in Urdu and English.
class _Reason {
  const _Reason({required this.key, required this.feature, required this.min, required this.max});

  final String key;
  final String feature;

  /// The range holds for min < value <= max; null means no limit on that side.
  final double? min;
  final double? max;

  bool holds(double? value) =>
      value != null && (min == null || value > min!) && (max == null || value <= max!);
}

class RiskExplanations {
  RiskExplanations.fromJson(Map<String, dynamic> json)
    : modelVersion = json['model_version'] as String,
      _phrases = {
        for (final MapEntry(:key, :value) in (json['phrases'] as Map<String, dynamic>).entries)
          key: (value as Map).cast<String, String>(),
      },
      _reasons = {
        for (final MapEntry(key: set, value: levels) in (json['input_sets'] as Map<String, dynamic>).entries)
          for (final MapEntry(key: level, value: reasons) in (levels as Map<String, dynamic>).entries)
            '$set.$level': [
              for (final reason in (reasons as List).cast<Map<String, dynamic>>())
                _Reason(
                  key: reason['key'] as String,
                  feature: reason['feature'] as String,
                  min: (reason['min'] as num?)?.toDouble(),
                  max: (reason['max'] as num?)?.toDouble(),
                ),
            ],
      };

  final String modelVersion;
  final Map<String, Map<String, String>> _phrases;
  final Map<String, List<_Reason>> _reasons;

  /// The phrase keys that match the model's inputs, the strongest first. When no
  /// range matches, the class's general phrase.
  List<String> matching(String inputSet, String level, Map<String, double> features) {
    final keys = [
      for (final reason in _reasons['$inputSet.$level'] ?? const <_Reason>[])
        if (reason.holds(features[reason.feature])) reason.key,
    ];
    return keys.isEmpty ? ['$level.general'] : keys;
  }

  /// The phrase for [key] in the app's language, or null if this table has none.
  String? phrase(String key, String languageCode) => _phrases[key]?[languageCode];
}
