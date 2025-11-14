import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

class MiniBarChart extends StatelessWidget {
  final List<double> data;
  final double width;
  final double height;
  final Color? positiveColor;
  final Color? negativeColor;
  final bool showGradient;

  const MiniBarChart({
    super.key,
    required this.data,
    this.width = 80,
    this.height = 40,
    this.positiveColor,
    this.negativeColor,
    this.showGradient = true,
  });

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty || data.length < 2) {
      return SizedBox(
        width: width,
        height: height,
        child: Center(
          child: Text(
            'N/A',
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
              fontSize: 12,
            ),
          ),
        ),
      );
    }

    final defaultPositiveColor = positiveColor ?? Colors.green;
    final defaultNegativeColor = negativeColor ?? Colors.red;

    // Calculate min and max for normalization
    final minValue = data.reduce((a, b) => a < b ? a : b);
    final maxValue = data.reduce((a, b) => a > b ? a : b);
    final range = maxValue - minValue;
    final baseValue = minValue;

    // Create bar chart data
    final barWidth = (width / data.length) * 0.6; // 60% of available space per bar

    return SizedBox(
      width: width,
      height: height,
      child: BarChart(
        BarChartData(
          gridData: const FlGridData(show: false),
          titlesData: const FlTitlesData(show: false),
          borderData: FlBorderData(show: false),
          barGroups: data.asMap().entries.map((entry) {
            final index = entry.key;
            final value = entry.value;
            
            // Normalize value to chart height
            final normalizedHeight = range > 0
                ? ((value - baseValue) / range) * height
                : height / 2;
            
            // Determine if this bar represents a positive or negative change
            final isBarPositive = index == 0 
                ? true 
                : value >= data[index - 1];
            
            final barColor = isBarPositive 
                ? defaultPositiveColor 
                : defaultNegativeColor;
            
            return BarChartGroupData(
              x: index,
              barRods: [
                BarChartRodData(
                  toY: normalizedHeight,
                  width: barWidth,
                  color: showGradient
                      ? barColor.withValues(alpha: 0.8)
                      : barColor,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(2),
                  ),
                  gradient: showGradient
                      ? LinearGradient(
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                          colors: [
                            barColor.withValues(alpha: 0.6),
                            barColor,
                          ],
                        )
                      : null,
                ),
              ],
            );
          }).toList(),
          barTouchData: BarTouchData(enabled: false),
          alignment: BarChartAlignment.spaceAround,
          maxY: height,
          minY: 0,
        ),
      ),
    );
  }
}

