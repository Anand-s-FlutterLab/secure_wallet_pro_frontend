import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../../domain/models/fd_model.dart';

class FDInterestGrowthChart extends StatelessWidget {
  final List<FDModel> fixedDeposits;
  final ColorScheme colorScheme;

  const FDInterestGrowthChart({
    super.key,
    required this.fixedDeposits,
    required this.colorScheme,
  });

  @override
  Widget build(BuildContext context) {
    if (fixedDeposits.isEmpty) {
      return _buildEmptyChart();
    }

    // Filter active FDs
    final activeFDs = fixedDeposits.where((fd) => fd.status == 'active').toList();
    
    if (activeFDs.isEmpty) {
      return _buildEmptyChart();
    }

    // Calculate cumulative interest and principal over time
    final chartData = <FlSpot>[];
    final principalData = <FlSpot>[];
    final xLabels = <String>[];
    
    // Sort by purchase date
    activeFDs.sort((a, b) => a.purchaseDate.compareTo(b.purchaseDate));
    
    // Get date range from earliest purchase to latest maturity
    final earliestPurchase = activeFDs.first.purchaseDate;
    final latestMaturity = activeFDs.map((fd) => fd.maturityDate).reduce((a, b) => a.isAfter(b) ? a : b);
    
    final now = DateTime.now();
    final startDate = DateTime(earliestPurchase.year, earliestPurchase.month, 1);
    final endDate = latestMaturity.isAfter(now) 
        ? DateTime(latestMaturity.year, latestMaturity.month, 1)
        : DateTime(now.year, now.month, 1);
    
    // Generate monthly data points showing cumulative growth
    double cumulativePrincipal = 0;
    double cumulativeInterest = 0;
    double maxInterest = 0;
    double maxPrincipal = 0;
    int pointIndex = 0;
    
    DateTime currentMonth = startDate;
    while (currentMonth.isBefore(endDate) || currentMonth.isAtSameMomentAs(endDate)) {
      // Reset for this month
      cumulativePrincipal = 0;
      cumulativeInterest = 0;
      
      for (var fd in activeFDs) {
        final fdPurchaseMonth = DateTime(fd.purchaseDate.year, fd.purchaseDate.month, 1);
        final fdMaturityMonth = DateTime(fd.maturityDate.year, fd.maturityDate.month, 1);
        
        // If FD was purchased by this month, include principal
        if (fdPurchaseMonth.isBefore(currentMonth) || fdPurchaseMonth.isAtSameMomentAs(currentMonth)) {
          cumulativePrincipal += fd.principalAmount;
          
          // Calculate interest earned up to this month
          // Interest grows linearly from purchase to maturity
          if (currentMonth.isBefore(fdMaturityMonth)) {
            // Calculate months elapsed since purchase
            final monthsElapsed = (currentMonth.year - fdPurchaseMonth.year) * 12 + 
                                 (currentMonth.month - fdPurchaseMonth.month);
            final totalMonths = fd.tenureMonths;
            
            if (monthsElapsed > 0 && totalMonths > 0) {
              // Calculate proportional interest earned
              final totalInterest = fd.maturityAmount - fd.principalAmount;
              final proportionalInterest = (totalInterest * monthsElapsed) / totalMonths;
              cumulativeInterest += proportionalInterest;
            }
          } else {
            // FD has matured, include full interest
            cumulativeInterest += (fd.maturityAmount - fd.principalAmount);
          }
        }
      }
      
      if (cumulativePrincipal > 0 || cumulativeInterest > 0) {
        maxInterest = maxInterest > cumulativeInterest ? maxInterest : cumulativeInterest;
        maxPrincipal = maxPrincipal > cumulativePrincipal ? maxPrincipal : cumulativePrincipal;
        
        chartData.add(FlSpot(pointIndex.toDouble(), cumulativeInterest));
        principalData.add(FlSpot(pointIndex.toDouble(), cumulativePrincipal));
        xLabels.add(DateFormat('MMM yyyy').format(currentMonth));
        pointIndex++;
      }
      
      // Move to next month
      currentMonth = DateTime(currentMonth.year, currentMonth.month + 1, 1);
      
      // Limit to reasonable number of points
      if (pointIndex >= 36) break;
    }

    if (chartData.isEmpty) {
      return _buildEmptyChart();
    }

    final maxValue = (maxInterest > maxPrincipal ? maxInterest : maxPrincipal) * 1.2;

    return Container(
      height: 200,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(16),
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
                'Interest Growth',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: colorScheme.onSurface,
                    ),
              ),
              Row(
                children: [
                  _buildLegendItem('Principal', colorScheme.secondary),
                  const SizedBox(width: 12),
                  _buildLegendItem('Interest', colorScheme.tertiary),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: LineChart(
              LineChartData(
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: _getYInterval(maxValue),
                  getDrawingHorizontalLine: (value) {
                    return FlLine(
                      color: colorScheme.outline.withValues(alpha: 0.1),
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
                      interval: xLabels.length > 6 ? 2 : 1,
                      getTitlesWidget: (value, meta) {
                        final index = value.toInt();
                        if (index >= 0 && index < xLabels.length) {
                          return Padding(
                            padding: const EdgeInsets.only(top: 8.0),
                            child: Text(
                              xLabels[index].split(' ')[0], // Show only month
                              style: TextStyle(
                                fontSize: 10,
                                color: colorScheme.onSurface.withValues(alpha: 0.6),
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
                            color: colorScheme.onSurface.withValues(alpha: 0.6),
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
                      color: colorScheme.outline.withValues(alpha: 0.2),
                    ),
                    left: BorderSide(
                      color: colorScheme.outline.withValues(alpha: 0.2),
                    ),
                  ),
                ),
                lineBarsData: [
                  // Principal line
                  LineChartBarData(
                    spots: principalData,
                    isCurved: true,
                    color: colorScheme.secondary,
                    barWidth: 2,
                    isStrokeCapRound: true,
                    dotData: const FlDotData(show: false),
                    belowBarData: BarAreaData(
                      show: true,
                      color: colorScheme.secondary.withValues(alpha: 0.1),
                    ),
                  ),
                  // Interest line
                  LineChartBarData(
                    spots: chartData,
                    isCurved: true,
                    color: colorScheme.tertiary,
                    barWidth: 3,
                    isStrokeCapRound: true,
                    dotData: const FlDotData(show: false),
                    belowBarData: BarAreaData(
                      show: true,
                      color: colorScheme.tertiary.withValues(alpha: 0.1),
                    ),
                  ),
                ],
                minY: 0,
                maxY: maxValue,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLegendItem(String label, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            color: colorScheme.onSurface.withValues(alpha: 0.7),
          ),
        ),
      ],
    );
  }

  double _getYInterval(double maxValue) {
    if (maxValue <= 0) return 1000;
    if (maxValue < 10000) return 1000;
    if (maxValue < 100000) return 10000;
    if (maxValue < 1000000) return 100000;
    return 1000000;
  }

  String _formatCurrency(double value) {
    if (value >= 1000000) {
      return '₹${(value / 1000000).toStringAsFixed(1)}M';
    } else if (value >= 1000) {
      return '₹${(value / 1000).toStringAsFixed(0)}K';
    }
    return '₹${value.toStringAsFixed(0)}';
  }

  Widget _buildEmptyChart() {
    return Container(
      height: 200,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.trending_up,
              size: 48,
              color: colorScheme.onSurface.withValues(alpha: 0.3),
            ),
            const SizedBox(height: 8),
            Text(
              'No data available',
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

