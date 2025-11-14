import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

class SparklineChart extends StatelessWidget {
  final List<double> data;
  final double width;
  final double height;
  final Color? lineColor;
  final Color? fillColor;
  final bool showGradient;

  const SparklineChart({
    super.key,
    required this.data,
    this.width = 80,
    this.height = 30,
    this.lineColor,
    this.fillColor,
    this.showGradient = true,
  });

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) {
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

    // Determine if trend is up or down
    final isPositive = data.isEmpty 
        ? true 
        : data.last >= (data.first);
    
    final defaultLineColor = lineColor ?? 
        (isPositive ? Colors.green : Colors.red);
    final defaultFillColor = fillColor ?? 
        defaultLineColor.withValues(alpha: 0.1);

    // Normalize data to fit chart height
    final minValue = data.reduce((a, b) => a < b ? a : b);
    final maxValue = data.reduce((a, b) => a > b ? a : b);
    final range = maxValue - minValue;
    final normalizedData = range > 0
        ? data.map((value) => (value - minValue) / range * height).toList()
        : data.map((_) => height / 2).toList();

    return SizedBox(
      width: width,
      height: height,
      child: LineChart(
        LineChartData(
          gridData: const FlGridData(show: false),
          titlesData: const FlTitlesData(show: false),
          borderData: FlBorderData(show: false),
          lineBarsData: [
            LineChartBarData(
              spots: normalizedData.asMap().entries.map((entry) {
                final x = (entry.key / (normalizedData.length - 1)) * width;
                final y = height - entry.value; // Flip Y axis
                return FlSpot(x, y);
              }).toList(),
              isCurved: true,
              color: defaultLineColor,
              barWidth: 2,
              isStrokeCapRound: true,
              dotData: const FlDotData(show: false),
              belowBarData: showGradient
                  ? BarAreaData(
                      show: true,
                      color: defaultFillColor,
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          defaultFillColor,
                          defaultFillColor.withValues(alpha: 0.0),
                        ],
                      ),
                    )
                  : BarAreaData(show: false),
            ),
          ],
          minX: 0,
          maxX: width,
          minY: 0,
          maxY: height,
        ),
      ),
    );
  }
}

