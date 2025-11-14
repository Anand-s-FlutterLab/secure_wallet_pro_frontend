import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

class LineChartDataPoint {
  final double x;
  final double y;
  final String? label;

  LineChartDataPoint({
    required this.x,
    required this.y,
    this.label,
  });
}

class CustomLineChart extends StatelessWidget {
  final List<LineChartDataPoint> data;
  final String? title;
  final Color lineColor;
  final Color fillColor;
  final double minY;
  final double maxY;
  final bool showGrid;
  final bool showLabels;

  const CustomLineChart({
    super.key,
    required this.data,
    this.title,
    this.lineColor = Colors.blue,
    this.fillColor = Colors.blue,
    this.minY = 0,
    this.maxY = 0,
    this.showGrid = true,
    this.showLabels = true,
  });

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) {
      return Center(
        child: Text(
          'No data available',
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
          ),
        ),
      );
    }

    final calculatedMinY = minY == 0 && maxY == 0
        ? (data.map((e) => e.y).reduce((a, b) => a < b ? a : b) * 0.9)
        : minY;
    final calculatedMaxY = minY == 0 && maxY == 0
        ? (data.map((e) => e.y).reduce((a, b) => a > b ? a : b) * 1.1)
        : maxY;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (title != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Text(
              title!,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ),
        SizedBox(
          height: 200,
          child: LineChart(
            LineChartData(
              gridData: FlGridData(
                show: showGrid,
                drawVerticalLine: false,
                horizontalInterval: (calculatedMaxY - calculatedMinY) / 5,
                getDrawingHorizontalLine: (value) {
                  return FlLine(
                    color: Theme.of(context)
                        .colorScheme
                        .outline
                        .withValues(alpha: 0.2),
                    strokeWidth: 1,
                  );
                },
              ),
              titlesData: FlTitlesData(
                show: showLabels,
                rightTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                topTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: showLabels,
                    reservedSize: 30,
                    interval: data.length > 10 ? (data.length / 5).ceilToDouble() : 1,
                    getTitlesWidget: (value, meta) {
                      final index = value.toInt();
                      if (index >= 0 && index < data.length) {
                        return Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            data[index].label ?? value.toStringAsFixed(0),
                            style: TextStyle(
                              fontSize: 10,
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurface
                                  .withValues(alpha: 0.6),
                            ),
                          ),
                        );
                      }
                      return const Text('');
                    },
                  ),
                ),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: showLabels,
                    reservedSize: 40,
                    interval: (calculatedMaxY - calculatedMinY) / 5,
                    getTitlesWidget: (value, meta) {
                      return Text(
                        value.toStringAsFixed(0),
                        style: TextStyle(
                          fontSize: 10,
                          color: Theme.of(context)
                              .colorScheme
                              .onSurface
                              .withValues(alpha: 0.6),
                        ),
                      );
                    },
                  ),
                ),
              ),
              borderData: FlBorderData(
                show: true,
                border: Border.all(
                  color: Theme.of(context)
                      .colorScheme
                      .outline
                      .withValues(alpha: 0.2),
                ),
              ),
              minX: 0,
              maxX: (data.length - 1).toDouble(),
              minY: calculatedMinY,
              maxY: calculatedMaxY,
              lineBarsData: [
                LineChartBarData(
                  spots: data.asMap().entries.map((entry) {
                    return FlSpot(entry.key.toDouble(), entry.value.y);
                  }).toList(),
                  isCurved: true,
                  color: lineColor,
                  barWidth: 3,
                  isStrokeCapRound: true,
                  dotData: const FlDotData(show: false),
                  belowBarData: BarAreaData(
                    show: true,
                    color: fillColor.withValues(alpha: 0.2),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

