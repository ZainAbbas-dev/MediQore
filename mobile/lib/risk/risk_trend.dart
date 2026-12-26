// M4 FE-3: whether the risk is increasing, stable or improving across visits.
import '../clinical/risk_level.dart';

enum RiskTrend { increasing, stable, improving }

/// The visits the trend looks at: the latest three (SRS Mockup M4).
const int riskTrendVisits = 3;

/// The trend of [levels], the oldest first, or null with fewer than two
/// results. A change since the last visit decides; when the last two are the
/// same, the first of the recent visits does. So Green, Yellow, Yellow is still
/// increasing: the warning comes although no single visit is above Yellow.
RiskTrend? riskTrend(List<RiskLevel> levels) {
  if (levels.length < 2) return null;
  final recent = levels.length > riskTrendVisits ? levels.sublist(levels.length - riskTrendVisits) : levels;
  final latest = recent.last.index;
  final previous = recent[recent.length - 2].index;
  final change = latest != previous ? latest - previous : latest - recent.first.index;
  if (change == 0) return RiskTrend.stable;
  return change > 0 ? RiskTrend.increasing : RiskTrend.improving;
}
