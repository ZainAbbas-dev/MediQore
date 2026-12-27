// M4 FE-4: the danger-sign safety rules of the Clinical Rules Table, checked on
// the phone after every visit, independently of the model. The Dart twin of
// maternalRuleResult and finalLevel in clinical-rules/conditions.js; both pass
// the shared cases in clinical-rules/test-cases.json.
import 'conditions.dart';
import 'risk_level.dart';

/// The strongest result of the danger-sign rules: nothing, at least Yellow
/// (raised BP on its own) or an Emergency.
enum RuleResult { none, yellow, emergency }

/// The class the model gives a visit.
enum ModelLevel { low, mid, high }

/// A flag shown beside the risk colour, which it never changes by itself.
/// [type] is obstetric, anaemia or swelling; [key] names the flag.
typedef RiskFlag = ({String type, String key});

/// What the danger-sign rules say about one visit.
class RuleOutcome {
  const RuleOutcome({required this.result, required this.triggered, required this.flags});

  final RuleResult result;

  /// The IDs of every rule that fired, in the table's order.
  final List<String> triggered;
  final List<RiskFlag> flags;
}

class MaternalRules {
  MaternalRules.fromJson(Map<String, dynamic> table) : _section = table['maternal_risk'] as Map<String, dynamic>;

  final Map<String, dynamic> _section;

  Iterable<Map<String, dynamic>> _entries(String name) => (_section[name] as List).cast<Map<String, dynamic>>();

  static bool _holds(Map<String, dynamic> rule, Map<String, Object?> visit) =>
      conditionHolds(Map<String, dynamic>.from(rule['when'] as Map), visit);

  /// Checks every rule on [visit], whose keys are the sync field names.
  RuleOutcome evaluate(Map<String, Object?> visit) {
    var result = RuleResult.none;
    final triggered = <String>[];
    for (final rule in _entries('rules')) {
      if (!_holds(rule, visit)) continue;
      triggered.add(rule['id'] as String);
      final fired = RuleResult.values.byName(rule['result'] as String);
      if (fired.index > result.index) result = fired;
    }
    return RuleOutcome(
      result: result,
      triggered: triggered,
      flags: [
        for (final flag in _entries('flags'))
          if (_holds(flag, visit)) (type: flag['type'] as String, key: flag['id'] as String),
      ],
    );
  }

  /// Whether the rule [id] makes an Emergency on its own.
  bool isEmergencyRule(String id) =>
      _entries('rules').any((rule) => rule['id'] == id && rule['result'] == RuleResult.emergency.name);

  /// The visit fields the rule [id] looks at.
  Set<String> fieldsOf(String id) {
    Iterable<String> fields(Map<String, dynamic> condition) => switch (condition['all'] ?? condition['any']) {
      final List<dynamic> conditions => conditions.cast<Map<String, dynamic>>().expand(fields),
      _ => [condition['field'] as String],
    };
    return {
      for (final rule in _entries('rules'))
        if (rule['id'] == id) ...fields(rule['when'] as Map<String, dynamic>),
    };
  }

  /// The level the rules give on their own.
  RiskLevel ruleLevel(RuleResult result) => switch (result) {
    RuleResult.none => RiskLevel.values.byName((_section['levels'] as List).first as String),
    RuleResult.yellow => RiskLevel.yellow,
    RuleResult.emergency => RiskLevel.values.byName(_section['emergency_level'] as String),
  };

  RiskLevel modelLevel(ModelLevel level) =>
      RiskLevel.values.byName((_section['model_class_to_level'] as Map)[level.name] as String);

  /// The final level: the higher of the model and the rules. Without a model
  /// result the rules decide alone.
  RiskLevel finalLevel(ModelLevel? model, RuleResult rules) {
    final fromRules = ruleLevel(rules);
    if (model == null) return fromRules;
    final fromModel = modelLevel(model);
    return fromRules.index > fromModel.index ? fromRules : fromModel;
  }

  /// Whether the rules set the final level, so the rule is what explains it. On
  /// a tie the rule does: it is a sign the LHW saw herself.
  bool rulesSetLevel(ModelLevel? model, RuleResult rules) =>
      rules != RuleResult.none && (model == null || ruleLevel(rules).index >= modelLevel(model).index);
}
