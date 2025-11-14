import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../domain/models/rd_model.dart';

class RDInsightsCards extends StatelessWidget {
  final List<RDModel> rds;
  final ColorScheme colorScheme;

  const RDInsightsCards({
    super.key,
    required this.rds,
    required this.colorScheme,
  });

  @override
  Widget build(BuildContext context) {
    final activeRDs = rds.where((rd) => rd.status == 'active').toList();
    
    final insights = _calculateInsights(activeRDs);

    return Column(
      spacing: 12,
      children: [
        Row(
          children: [
            Expanded(
              child: _buildInsightCard(
                'Deposits Missed',
                insights['missedDeposits'].toString(),
                Icons.warning_amber_rounded,
                insights['missedDeposits'] > 0 ? Colors.orange : Colors.green,
                '${insights['missedDeposits']} overdue',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildInsightCard(
                'Upcoming Installment',
                insights['upcomingDate'] ?? 'N/A',
                Icons.calendar_today,
                colorScheme.primary,
                insights['upcomingAmount'] != null 
                    ? _formatCurrency(insights['upcomingAmount']!)
                    : 'No upcoming',
              ),
            ),
          ],
        ),
        _buildInsightCard(
          'Expected Returns',
          _formatCurrency(insights['expectedReturns']),
          Icons.trending_up,
          Colors.green,
          '${insights['returnPercentage'].toStringAsFixed(1)}% return',
          fullWidth: true,
        ),
      ],
    );
  }

  Map<String, dynamic> _calculateInsights(List<RDModel> rds) {
    int missedDeposits = 0;
    DateTime? nextInstallmentDate;
    double? nextInstallmentAmount;
    double totalExpectedReturns = 0;
    double totalInvested = 0;

    final now = DateTime.now();

    for (var rd in rds) {
      // Count missed deposits (overdue installments)
      missedDeposits += rd.overdueInstallmentsCount;

      // Find next upcoming installment
      if (rd.nextInstallmentDate != null && 
          rd.nextInstallmentDate!.isAfter(now)) {
        if (nextInstallmentDate == null || 
            rd.nextInstallmentDate!.isBefore(nextInstallmentDate)) {
          nextInstallmentDate = rd.nextInstallmentDate;
          nextInstallmentAmount = rd.installmentAmount;
        }
      }

      // Calculate expected returns (interest earned)
      final totalPrincipalInvested = rd.totalInstallments * rd.installmentAmount;
      final effectiveMaturityAmount = rd.calculatedMaturityAmount > 0 
          ? rd.calculatedMaturityAmount 
          : rd.maturityAmount;
      final expectedReturn = effectiveMaturityAmount - totalPrincipalInvested;
      totalExpectedReturns += expectedReturn > 0 ? expectedReturn : 0;
      totalInvested += rd.totalAmountPaid;
    }

    final returnPercentage = totalInvested > 0 
        ? (totalExpectedReturns / totalInvested * 100)
        : 0.0;

    String? upcomingDateStr;
    if (nextInstallmentDate != null) {
      final daysDiff = nextInstallmentDate.difference(now).inDays;
      if (daysDiff == 0) {
        upcomingDateStr = 'Today';
      } else if (daysDiff == 1) {
        upcomingDateStr = 'Tomorrow';
      } else if (daysDiff < 7) {
        upcomingDateStr = 'In $daysDiff days';
      } else {
        upcomingDateStr = DateFormat('dd MMM').format(nextInstallmentDate);
      }
    }

    return {
      'missedDeposits': missedDeposits,
      'upcomingDate': upcomingDateStr,
      'upcomingAmount': nextInstallmentAmount,
      'expectedReturns': totalExpectedReturns,
      'returnPercentage': returnPercentage,
    };
  }

  Widget _buildInsightCard(
    String title,
    String value,
    IconData icon,
    Color iconColor,
    String subtitle, {
    bool fullWidth = false,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            colorScheme.surfaceContainerHighest,
            colorScheme.surfaceContainerHigh,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: colorScheme.shadow.withValues(alpha: 0.05),
            blurRadius: 4,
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
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  icon,
                  color: iconColor,
                  size: 20,
                ),
              ),
              if (!fullWidth)
                Expanded(
                  child: Container(),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              color: colorScheme.onSurface.withValues(alpha: 0.7),
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: colorScheme.onSurface,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: TextStyle(
              fontSize: 11,
              color: colorScheme.onSurface.withValues(alpha: 0.6),
            ),
          ),
        ],
      ),
    ).animate()
        .fadeIn(duration: 400.ms)
        .slideX(begin: -0.1, end: 0, duration: 400.ms);
  }

  String _formatCurrency(double amount) {
    if (amount >= 100000) {
      return '₹${(amount / 100000).toStringAsFixed(1)}L';
    } else if (amount >= 1000) {
      return '₹${(amount / 1000).toStringAsFixed(1)}K';
    }
    return '₹${amount.toStringAsFixed(0)}';
  }
}

