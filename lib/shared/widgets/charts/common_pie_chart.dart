import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

/// Model for pie chart data
class PieData {
  final double value;
  final String label;
  final Color color;

  PieData({required this.value, required this.label, required this.color});
}

/// Reusable PieChart Widget
class CustomPieChart extends StatelessWidget {
  final List<PieData> data;
  final double radius;
  final double centerSpaceRadius;

  const CustomPieChart({
    super.key,
    required this.data,
    this.radius = 60,
    this.centerSpaceRadius = 40,
  });

  @override
  Widget build(BuildContext context) {
    return PieChart(
      PieChartData(
        sectionsSpace: 2,
        centerSpaceRadius: centerSpaceRadius,
        borderData: FlBorderData(show: false),
        sections: data.map((e) {
          return PieChartSectionData(
            value: e.value,
            title: "${e.value.toInt()}%",
            color: e.color,
            radius: radius,
            titleStyle: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          );
        }).toList(),
      ),
    );
  }
}
