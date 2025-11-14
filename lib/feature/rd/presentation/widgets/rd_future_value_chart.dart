import 'dart:math';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../domain/models/rd_model.dart';

class RDFutureValueChart extends StatefulWidget {
  final List<RDModel> rds;
  final ColorScheme colorScheme;

  const RDFutureValueChart({
    super.key,
    required this.rds,
    required this.colorScheme,
  });

  @override
  State<RDFutureValueChart> createState() => _RDFutureValueChartState();
}

class _RDFutureValueChartState extends State<RDFutureValueChart>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    _animation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOutCubic,
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final activeRDs = widget.rds.where((rd) => rd.status == 'active').toList();
    
    if (activeRDs.isEmpty) {
      return _buildEmptyState();
    }

    final projectionData = _calculateProjections(activeRDs);
    final maxValue = projectionData.values.reduce((a, b) => a > b ? a : b);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: widget.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: widget.colorScheme.shadow.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Future Value Projection',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: widget.colorScheme.onSurface,
                    ),
              ),
              Icon(
                Icons.trending_up,
                color: widget.colorScheme.primary,
                size: 24,
              ),
            ],
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 200,
            child: AnimatedBuilder(
              animation: _animation,
              builder: (context, child) {
                return LineChart(
                  LineChartData(
                    gridData: FlGridData(
                      show: true,
                      drawVerticalLine: false,
                      horizontalInterval: _getYInterval(maxValue),
                      getDrawingHorizontalLine: (value) {
                        return FlLine(
                          color: widget.colorScheme.outline.withValues(alpha: 0.1),
                          strokeWidth: 1,
                        );
                      },
                    ),
                    titlesData: FlTitlesData(
                      show: true,
                      rightTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      topTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 30,
                          interval: projectionData.length > 6 ? 2 : 1,
                          getTitlesWidget: (value, meta) {
                            final index = value.toInt();
                            final keys = projectionData.keys.toList();
                            if (index >= 0 && index < keys.length) {
                              return Padding(
                                padding: const EdgeInsets.only(top: 8.0),
                                child: Text(
                                  keys[index].split(' ')[0],
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: widget.colorScheme.onSurface.withValues(alpha: 0.6),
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
                          showTitles: true,
                          reservedSize: 50,
                          interval: _getYInterval(maxValue),
                          getTitlesWidget: (value, meta) {
                            return Text(
                              _formatCurrency(value),
                              style: TextStyle(
                                fontSize: 10,
                                color: widget.colorScheme.onSurface.withValues(alpha: 0.6),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    borderData: FlBorderData(
                      show: true,
                      border: Border(
                        bottom: BorderSide(
                          color: widget.colorScheme.outline.withValues(alpha: 0.2),
                        ),
                        left: BorderSide(
                          color: widget.colorScheme.outline.withValues(alpha: 0.2),
                        ),
                      ),
                    ),
                    lineBarsData: [
                      LineChartBarData(
                        spots: _buildAnimatedSpots(projectionData),
                        isCurved: true,
                        color: widget.colorScheme.primary,
                        barWidth: 3,
                        isStrokeCapRound: true,
                        dotData: FlDotData(
                          show: true,
                          getDotPainter: (spot, percent, barData, index) {
                            return FlDotCirclePainter(
                              radius: 4,
                              color: widget.colorScheme.primary,
                              strokeWidth: 2,
                              strokeColor: widget.colorScheme.surface,
                            );
                          },
                        ),
                        belowBarData: BarAreaData(
                          show: true,
                          color: widget.colorScheme.primary.withValues(alpha: 0.1),
                        ),
                      ),
                    ],
                    minY: 0,
                    maxY: maxValue * 1.15,
                  ),
                );
              },
            ),
          ),
        ],
      ),
    ).animate()
        .fadeIn(duration: 400.ms)
        .slideY(begin: 0.1, end: 0, duration: 400.ms);
  }

  Map<String, double> _calculateProjections(List<RDModel> rds) {
    final Map<String, double> projections = {};
    final now = DateTime.now();
    
    // Project next 12 months
    for (int i = 0; i < 12; i++) {
      final futureDate = DateTime(now.year, now.month + i, 1);
      final monthKey = DateFormat('MMM yyyy').format(futureDate);
      double projectedValue = 0;

      for (var rd in rds) {
        final monthsFromNow = i;
        final monthsElapsed = _monthsBetween(rd.startDate, now);
        final monthsRemaining = rd.tenureMonths - monthsElapsed;
        
        // Check if RD will be matured by the future date
        if (monthsFromNow >= monthsRemaining && monthsRemaining > 0) {
          // Matured - use calculated maturity amount if available, otherwise use maturity amount
          final effectiveMaturityAmount = rd.calculatedMaturityAmount > 0 
              ? rd.calculatedMaturityAmount 
              : rd.maturityAmount;
          projectedValue += effectiveMaturityAmount;
        } else {
          // Still contributing - calculate compound interest for each installment
          final monthlyRate = rd.interestRate / 100 / 12;
          final totalInstallments = rd.totalInstallments;
          final installmentsPaid = rd.paidInstallmentsCount;
          
          // Calculate how many installments will be paid by the future date
          // For monthly RD: if monthsFromNow = 3, and we've paid 7, then by month 3 we'll have paid 7+3=10 installments
          // But we need to check if we're still within the tenure
          final installmentsByFutureDate = (monthsFromNow + monthsElapsed < rd.tenureMonths)
              ? installmentsPaid + monthsFromNow
              : totalInstallments;
          
          // Cap at total installments
          final effectiveInstallments = installmentsByFutureDate > totalInstallments 
              ? totalInstallments 
              : installmentsByFutureDate;
          
          double totalValue = 0.0;
          
          // Calculate value of each installment at the future date
          for (int instNum = 1; instNum <= effectiveInstallments; instNum++) {
            int monthsInvested;
            
            if (instNum <= installmentsPaid) {
              // Already paid installment
              // It was paid at: startDate + (instNum - 1) months
              // It compounds until: futureDate
              final installmentPaidDate = DateTime(
                rd.startDate.year,
                rd.startDate.month + (instNum - 1),
                rd.startDate.day,
              );
              monthsInvested = _monthsBetween(installmentPaidDate, futureDate);
            } else {
              // Future installment - will be paid in the future
              // It will be paid at: startDate + (instNum - 1) months
              // It compounds until: futureDate
              final installmentDueDate = DateTime(
                rd.startDate.year,
                rd.startDate.month + (instNum - 1),
                rd.startDate.day,
              );
              
              // If installment is due after future date, it hasn't been paid yet, so value is 0
              if (installmentDueDate.isAfter(futureDate)) {
                monthsInvested = 0;
              } else {
                monthsInvested = _monthsBetween(installmentDueDate, futureDate);
              }
            }
            
            // Each installment compounds from its deposit/payment date
            if (monthsInvested > 0) {
              totalValue += rd.installmentAmount * pow(1 + monthlyRate, monthsInvested);
            } else if (monthsInvested == 0) {
              // Installment paid on the same date or future date - no interest yet
              totalValue += rd.installmentAmount;
            }
            // If monthsInvested < 0, installment hasn't been paid yet, so don't add it
          }
          
          projectedValue += totalValue;
        }
      }

      projections[monthKey] = projectedValue;
    }

    return projections;
  }

  int _monthsBetween(DateTime start, DateTime end) {
    return (end.year - start.year) * 12 + (end.month - start.month);
  }

  List<FlSpot> _buildAnimatedSpots(Map<String, double> data) {
    final spots = <FlSpot>[];
    final keys = data.keys.toList();
    
    for (int i = 0; i < keys.length; i++) {
      final value = data[keys[i]]! * _animation.value;
      spots.add(FlSpot(i.toDouble(), value));
    }
    
    return spots;
  }

  double _getYInterval(double maxValue) {
    if (maxValue <= 0) return 10000;
    if (maxValue < 100000) return 10000;
    if (maxValue < 1000000) return 100000;
    if (maxValue < 10000000) return 1000000;
    return 10000000;
  }

  String _formatCurrency(double value) {
    if (value >= 1000000) {
      return '₹${(value / 1000000).toStringAsFixed(1)}M';
    } else if (value >= 100000) {
      return '₹${(value / 100000).toStringAsFixed(1)}L';
    } else if (value >= 1000) {
      return '₹${(value / 1000).toStringAsFixed(0)}K';
    }
    return '₹${value.toStringAsFixed(0)}';
  }

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: widget.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.show_chart,
              size: 48,
              color: widget.colorScheme.onSurface.withValues(alpha: 0.3),
            ),
            const SizedBox(height: 8),
            Text(
              'No data available',
              style: TextStyle(
                color: widget.colorScheme.onSurface.withValues(alpha: 0.5),
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

