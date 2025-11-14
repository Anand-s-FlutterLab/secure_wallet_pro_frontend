import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../domain/models/nsc_model.dart';

class NSCMaturityTimeline extends StatelessWidget {
  final List<NSCModel> nscs;
  final ColorScheme colorScheme;

  const NSCMaturityTimeline({
    super.key,
    required this.nscs,
    required this.colorScheme,
  });

  @override
  Widget build(BuildContext context) {
    if (nscs.isEmpty) {
      return const SizedBox.shrink();
    }

    // Filter active NSCs and sort by maturity date
    final activeNSCs = nscs
        .where((nsc) => nsc.status == 'active')
        .toList()
      ..sort((a, b) => a.maturityDate.compareTo(b.maturityDate));

    if (activeNSCs.isEmpty) {
      return const SizedBox.shrink();
    }

    final now = DateTime.now();
    final earliestDate = activeNSCs.first.purchaseDate;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: colorScheme.shadow.withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
            spreadRadius: 0,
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
                'Maturity Timeline',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: colorScheme.onSurface,
                    ),
              ),
              Icon(
                Icons.timeline,
                color: colorScheme.primary,
                size: 20,
              ),
            ],
          ),
          const SizedBox(height: 20),
          ...activeNSCs.take(5).map((nsc) {
            final purchaseDays = nsc.purchaseDate.difference(earliestDate).inDays;
            final maturityDays = nsc.maturityDate.difference(earliestDate).inDays;
            final currentDays = now.difference(earliestDate).inDays;
            final progress = (currentDays - purchaseDays) / (maturityDays - purchaseDays);
            final progressPercent = (progress.clamp(0.0, 1.0) * 100).toInt();

            return Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              nsc.investmentName,
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Matures: ${DateFormat('dd MMM yyyy').format(nsc.maturityDate)}',
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: colorScheme.onSurface.withValues(alpha: 0.6),
                                  ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: _getProgressColor(progressPercent, colorScheme)
                              .withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '$progressPercent%',
                          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                color: _getProgressColor(progressPercent, colorScheme),
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: progress.clamp(0.0, 1.0),
                      backgroundColor: colorScheme.outline.withValues(alpha: 0.1),
                      valueColor: AlwaysStoppedAnimation<Color>(
                        _getProgressColor(progressPercent, colorScheme),
                      ),
                      minHeight: 8,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        DateFormat('MMM yyyy').format(nsc.purchaseDate),
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: colorScheme.onSurface.withValues(alpha: 0.5),
                            ),
                      ),
                      Text(
                        '${nsc.getDaysToMaturity()} days left',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: colorScheme.onSurface.withValues(alpha: 0.5),
                            ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          }).toList(),
          if (activeNSCs.length > 5)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                '+${activeNSCs.length - 5} more certificates',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: colorScheme.primary,
                      fontWeight: FontWeight.w500,
                    ),
              ),
            ),
        ],
      ),
    );
  }

  Color _getProgressColor(int percent, ColorScheme colorScheme) {
    if (percent >= 90) return Colors.green;
    if (percent >= 70) return Colors.blue;
    if (percent >= 50) return Colors.orange;
    return colorScheme.primary;
  }
}

