import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class HistoryChart extends StatelessWidget {
  const HistoryChart({
    super.key,
    required this.values,
    required this.minY,
    required this.maxY,
    this.visibleCount = 50,
  }) : assert(visibleCount > 1);

  final List<double> values;
  final double minY;
  final double maxY;
  final int visibleCount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final visibleValues = values.length > visibleCount
        ? values.sublist(values.length - visibleCount)
        : values;
    final padding = visibleCount - visibleValues.length;
    final spots = List.generate(
      visibleCount,
      (index) => FlSpot(
        index.toDouble(),
        index < padding ? 0 : visibleValues[index - padding],
      ),
    );

    return LineChart(
      LineChartData(
        minX: 0,
        maxX: (visibleCount - 1).toDouble(),
        minY: minY,
        maxY: maxY,
        backgroundColor: theme.scaffoldBackgroundColor,
        borderData: FlBorderData(show: false),
        gridData: const FlGridData(show: false),
        titlesData: const FlTitlesData(show: false),
        lineTouchData: const LineTouchData(enabled: false),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            curveSmoothness: 0.2,
            color: theme.primaryColor,
            barWidth: 1.6,
            dotData: const FlDotData(show: false),
            belowBarData: BarAreaData(
              show: true,
              color: theme.primaryColor.withValues(alpha: 100 / 255),
            ),
          ),
        ],
      ),
      duration: Duration.zero,
    );
  }
}
