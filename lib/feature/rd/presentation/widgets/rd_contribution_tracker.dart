import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../domain/models/rd_model.dart';

class RDContributionTracker extends StatelessWidget {
  final List<RDModel> rds;
  final ColorScheme colorScheme;

  const RDContributionTracker({
    super.key,
    required this.rds,
    required this.colorScheme,
  });

  @override
  Widget build(BuildContext context) {
    final activeRDs = rds.where((rd) => rd.status == 'active').toList();
    
    if (activeRDs.isEmpty) {
      return _buildEmptyState();
    }

    // Calculate monthly contribution data
    final monthlyContribution = _calculateMonthlyContribution(activeRDs);
    final currentMonth = DateFormat('MMM yyyy').format(DateTime.now());
    final currentMonthContribution = monthlyContribution[currentMonth] ?? 0.0;
    
    // Target is the current month's installment amount (sum of all RDs' installments due this month)
    // This is the same as currentMonthContribution for the current month
    final targetAmount = currentMonthContribution;
    
    // Progress is based on paid installments vs total installments across all RDs
    int totalPaidInstallments = 0;
    int totalInstallments = 0;
    for (var rd in activeRDs) {
      totalPaidInstallments += rd.paidInstallmentsCount;
      totalInstallments += rd.totalInstallments;
    }
    
    final completionPercentage = totalInstallments > 0 
        ? (totalPaidInstallments / totalInstallments * 100).clamp(0.0, 100.0)
        : 0.0;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: colorScheme.shadow.withValues(alpha: 0.05),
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
                'Monthly Contribution',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: colorScheme.onSurface,
                    ),
              ),
              Icon(
                Icons.account_balance_wallet,
                color: colorScheme.primary,
                size: 24,
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              // Donut Chart
              SizedBox(
                width: 120,
                height: 120,
                child: PieChart(
                  PieChartData(
                    sectionsSpace: 2,
                    centerSpaceRadius: 40,
                    sections: _buildPieChartSections(completionPercentage),
                    startDegreeOffset: -90,
                  ),
                ).animate()
                    .fadeIn(duration: 600.ms)
                    .scale(delay: 200.ms, duration: 400.ms),
              ),
              const SizedBox(width: 24),
              // Stats
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildStatRow(
                      'This Month',
                      _formatCurrency(currentMonthContribution),
                      colorScheme.primary,
                    ),
                    const SizedBox(height: 12),
                    _buildStatRow(
                      'Target',
                      _formatCurrency(targetAmount),
                      colorScheme.onSurface.withValues(alpha: 0.7),
                    ),
                    const SizedBox(height: 12),
                    _buildStatRow(
                      'Progress',
                      '${completionPercentage.toStringAsFixed(1)}%',
                      completionPercentage >= 100 
                          ? Colors.green 
                          : colorScheme.tertiary,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Map<String, double> _calculateMonthlyContribution(List<RDModel> rds) {
    final Map<String, double> monthlyData = {};
    final now = DateTime.now();
    
    // Calculate contributions for current month and next 11 months
    for (int i = 0; i < 12; i++) {
      final monthDate = DateTime(now.year, now.month + i, 1);
      final monthKey = DateFormat('MMM yyyy').format(monthDate);
      monthlyData[monthKey] = 0.0;
    }

    for (var rd in rds) {
      // Calculate which installments fall in each month
      final startDate = rd.startDate;
      final totalInstallments = rd.totalInstallments;
      final installmentAmount = rd.installmentAmount;
      final frequency = rd.frequency.toLowerCase();
      
      // Determine months between installments
      int monthsPerInstallment = 1;
      switch (frequency) {
        case 'monthly':
          monthsPerInstallment = 1;
          break;
        case 'quarterly':
          monthsPerInstallment = 3;
          break;
        case 'half_yearly':
        case 'half-yearly':
          monthsPerInstallment = 6;
          break;
        case 'yearly':
          monthsPerInstallment = 12;
          break;
      }

      // Calculate installment dates and add to monthly data
      for (int instNum = 1; instNum <= totalInstallments; instNum++) {
        final installmentDate = DateTime(
          startDate.year,
          startDate.month + ((instNum - 1) * monthsPerInstallment),
          startDate.day,
        );
        
        // Only include installments in the next 12 months
        if (installmentDate.isBefore(now.add(const Duration(days: 365))) &&
            installmentDate.isAfter(now.subtract(const Duration(days: 1)))) {
          final monthKey = DateFormat('MMM yyyy').format(installmentDate);
          if (monthlyData.containsKey(monthKey)) {
            monthlyData[monthKey] = (monthlyData[monthKey] ?? 0) + installmentAmount;
          }
        }
      }
    }

    return monthlyData;
  }

  List<PieChartSectionData> _buildPieChartSections(double percentage) {
    final completed = percentage.clamp(0.0, 100.0);
    final remaining = (100.0 - completed).clamp(0.0, 100.0);

    return [
      PieChartSectionData(
        value: completed,
        color: colorScheme.primary,
        title: '${completed.toStringAsFixed(0)}%',
        radius: 35,
        titleStyle: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: colorScheme.onPrimary,
        ),
      ),
      PieChartSectionData(
        value: remaining,
        color: colorScheme.surfaceContainerHigh,
        title: '',
        radius: 30,
      ),
    ];
  }

  Widget _buildStatRow(String label, String value, Color color) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            color: colorScheme.onSurface.withValues(alpha: 0.7),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: color,
          ),
        ),
      ],
    );
  }

  String _formatCurrency(double amount) {
    if (amount >= 100000) {
      return '₹${(amount / 100000).toStringAsFixed(1)}L';
    } else if (amount >= 1000) {
      return '₹${(amount / 1000).toStringAsFixed(1)}K';
    }
    return '₹${amount.toStringAsFixed(0)}';
  }

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.pie_chart_outline,
              size: 48,
              color: colorScheme.onSurface.withValues(alpha: 0.3),
            ),
            const SizedBox(height: 8),
            Text(
              'No active RDs',
              style: TextStyle(
                color: colorScheme.onSurface.withValues(alpha: 0.5),
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

