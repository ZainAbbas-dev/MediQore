// M6 FE-3: the offline trend graph of a vital. The points stand in the order of
// the visits, not at their dates: the phone's clock never decides an order (LI-7).
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../data/journey_repository.dart' show VitalPoint;
import '../theme/app_colors.dart';

/// One line on the graph, with its threshold from the Clinical Rules Table.
class TrendLine {
  const TrendLine({required this.label, required this.points, this.threshold});

  final String label;
  final List<VitalPoint> points;
  final num? threshold;
}

class TrendChart extends StatelessWidget {
  const TrendChart({super.key, required this.lines, required this.unit});

  final List<TrendLine> lines;
  final String unit;

  /// Told apart also with colour-blind eyes; the end labels name the lines.
  static const colors = [Color(0xFF80336F), Color(0xFF00897B)];

  static String _number(num n) => n == n.roundToDouble() ? '${n.toInt()}' : n.toStringAsFixed(1);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final small = theme.textTheme.bodySmall!.copyWith(color: AppColors.mutedText, height: 1.2);
    final numbers = [
      for (final line in lines) ...[
        for (final point in line.points) ?point.value,
        ?line.threshold,
      ],
    ];
    final lowest = numbers.reduce((a, b) => a < b ? a : b).toDouble();
    final highest = numbers.reduce((a, b) => a > b ? a : b).toDouble();
    final step = _step(highest - lowest);
    final last = lines.map((l) => l.points.length).reduce((a, b) => a > b ? a : b) - 1;
    final date = DateFormat('d/M');
    String readings(TrendLine line) =>
        '${line.label}: ${[for (final p in line.points) if (p.value != null) _number(p.value!)].join(', ')} $unit';

    return Semantics(
      label: lines.map(readings).join('. '),
      child: ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (lines.length > 1)
              Wrap(
                spacing: 16,
                children: [
                  for (final (i, line) in lines.indexed)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(width: 16, height: 3, color: colors[i]),
                        const SizedBox(width: 6),
                        Flexible(child: Text(line.label, style: theme.textTheme.bodySmall)),
                      ],
                    ),
                ],
              ),
            const SizedBox(height: 8),
            // Time runs from left to right, as in the numbers, in both languages.
            Directionality(
              textDirection: TextDirection.ltr,
              child: SizedBox(
                height: 190,
                child: LineChart(
                  duration: Duration.zero,
                  LineChartData(
                    minX: -0.2,
                    maxX: last + 0.2,
                    minY: ((lowest / step).floor() - 1) * step,
                    maxY: ((highest / step).ceil() + 1) * step,
                    borderData: FlBorderData(show: false),
                    gridData: FlGridData(
                      drawVerticalLine: false,
                      horizontalInterval: step,
                      getDrawingHorizontalLine: (_) => const FlLine(color: AppColors.border, strokeWidth: 1),
                    ),
                    titlesData: FlTitlesData(
                      topTitles: const AxisTitles(),
                      rightTitles: const AxisTitles(),
                      leftTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 40,
                          interval: step,
                          getTitlesWidget: (value, meta) =>
                              SideTitleWidget(meta: meta, child: Text(_number(value), style: small)),
                        ),
                      ),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 26,
                          interval: 1,
                          getTitlesWidget: (value, meta) {
                            final index = value.round();
                            // Every date with few visits; the first and the last with many.
                            final shown = (value - index).abs() < 0.01 &&
                                index >= 0 && index <= last && (last < 5 || index == 0 || index == last);
                            final points = lines.first.points;
                            return shown && index < points.length
                                ? SideTitleWidget(meta: meta, child: Text(date.format(points[index].on), style: small))
                                : const SizedBox.shrink();
                          },
                        ),
                      ),
                    ),
                    extraLinesData: ExtraLinesData(
                      horizontalLines: [
                        for (final (i, line) in lines.indexed)
                          if (line.threshold case final threshold?)
                            HorizontalLine(
                              y: threshold.toDouble(),
                              color: colors[i].withValues(alpha: 0.75),
                              strokeWidth: 1.5,
                              dashArray: [6, 5],
                            ),
                      ],
                    ),
                    lineTouchData: LineTouchData(
                      touchTooltipData: LineTouchTooltipData(
                        getTooltipColor: (_) => AppColors.text,
                        fitInsideHorizontally: true,
                        fitInsideVertically: true,
                        getTooltipItems: (spots) => [
                          for (final spot in spots)
                            LineTooltipItem('${_number(spot.y)} $unit', small.copyWith(color: Colors.white)),
                        ],
                      ),
                    ),
                    lineBarsData: [
                      for (final (i, line) in lines.indexed)
                        LineChartBarData(
                          color: colors[i],
                          barWidth: 2,
                          // A visit without the reading leaves a gap.
                          spots: [
                            for (final (x, point) in line.points.indexed)
                              point.value == null ? FlSpot.nullSpot : FlSpot(x.toDouble(), point.value!.toDouble()),
                          ],
                          dotData: FlDotData(
                            getDotPainter: (spot, _, _, _) => FlDotCirclePainter(
                              radius: 4,
                              // A value from a report is a hollow point.
                              color: line.points[spot.x.round()].fromReport ? AppColors.surface : colors[i],
                              strokeWidth: 2,
                              strokeColor: line.points[spot.x.round()].fromReport ? colors[i] : AppColors.surface,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static double _step(double range) {
    for (final step in const [0.5, 1.0, 2.0, 5.0, 10.0, 20.0, 50.0, 100.0]) {
      if (range / step <= 4) return step;
    }
    return 200;
  }
}
