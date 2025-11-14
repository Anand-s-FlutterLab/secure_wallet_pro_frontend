import 'package:flutter/material.dart';

class MiniBarChart extends StatelessWidget {
  final List<double> data;
  final double width;
  final double height;
  final Color positiveColor;
  final Color negativeColor;

  const MiniBarChart({
    super.key,
    required this.data,
    this.width = 80,
    this.height = 40,
    this.positiveColor = Colors.green,
    this.negativeColor = Colors.red,
  });

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) {
      return SizedBox(width: width, height: height);
    }

    final minValue = data.reduce((a, b) => a < b ? a : b);
    final maxValue = data.reduce((a, b) => a > b ? a : b);
    final range = maxValue - minValue;
    final normalizedRange = range > 0 ? range : 1.0;

    return CustomPaint(
      size: Size(width, height),
      painter: _MiniBarChartPainter(
        data: data,
        minValue: minValue,
        normalizedRange: normalizedRange,
        positiveColor: positiveColor,
        negativeColor: negativeColor,
      ),
    );
  }
}

class _MiniBarChartPainter extends CustomPainter {
  final List<double> data;
  final double minValue;
  final double normalizedRange;
  final Color positiveColor;
  final Color negativeColor;

  _MiniBarChartPainter({
    required this.data,
    required this.minValue,
    required this.normalizedRange,
    required this.positiveColor,
    required this.negativeColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (data.isEmpty) return;

    final barWidth = size.width / data.length;
    final paint = Paint()
      ..style = PaintingStyle.fill
      ..strokeWidth = 1.0;

    for (int i = 0; i < data.length; i++) {
      final value = data[i];
      final normalizedValue = (value - minValue) / normalizedRange;
      final barHeight = normalizedValue * size.height;

      paint.color = value >= 0 ? positiveColor : negativeColor;

      final x = i * barWidth;
      final y = size.height - barHeight;

      canvas.drawRect(
        Rect.fromLTWH(x, y, barWidth - 1, barHeight),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_MiniBarChartPainter oldDelegate) {
    return oldDelegate.data != data ||
        oldDelegate.minValue != minValue ||
        oldDelegate.normalizedRange != normalizedRange;
  }
}

