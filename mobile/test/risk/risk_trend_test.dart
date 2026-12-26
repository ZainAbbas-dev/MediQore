import 'package:flutter_test/flutter_test.dart';
import 'package:mediqore/clinical/risk_level.dart';
import 'package:mediqore/risk/risk_trend.dart';

/// M4 FE-3: the trend over the latest visits.
void main() {
  const g = RiskLevel.green, y = RiskLevel.yellow, r = RiskLevel.red;
  const cases = <(List<RiskLevel>, RiskTrend?)>[
    ([], null),
    ([y], null),
    ([g, g], RiskTrend.stable),
    ([g, y], RiskTrend.increasing),
    ([y, g], RiskTrend.improving),
    ([g, y, r], RiskTrend.increasing),
    // A slow rise is still a rise although the last two are the same.
    ([g, y, y], RiskTrend.increasing),
    ([r, y, y], RiskTrend.improving),
    ([y, g, y], RiskTrend.increasing),
    ([g, r, y], RiskTrend.improving),
    // Only the latest three count.
    ([g, y, y, y], RiskTrend.stable),
  ];
  for (final (levels, expected) in cases) {
    test('${levels.map((l) => l.name).join(', ')} is ${expected?.name}', () => expect(riskTrend(levels), expected));
  }
}
