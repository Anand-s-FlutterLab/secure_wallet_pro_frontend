import 'package:flutter/material.dart';
import '../../domain/models/fd_model.dart';

class MaturityIndicatorBadge extends StatelessWidget {
  final FDModel fd;
  final ColorScheme colorScheme;

  const MaturityIndicatorBadge({
    super.key,
    required this.fd,
    required this.colorScheme,
  });

  @override
  Widget build(BuildContext context) {
    final daysToMaturity = fd.getDaysToMaturity();
    
    if (fd.status != 'active' || daysToMaturity <= 0) {
      return const SizedBox.shrink();
    }

    // Determine urgency level
    final urgency = _getUrgencyLevel(daysToMaturity);
    final colors = _getUrgencyColors(urgency, colorScheme);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: colors['background'],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: colors['border']!,
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: colors['shadow']!,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            _getUrgencyIcon(urgency),
            size: 14,
            color: colors['icon'],
          ),
          const SizedBox(width: 6),
          Text(
            _getUrgencyText(daysToMaturity, urgency),
            style: TextStyle(
              color: colors['text'],
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }

  UrgencyLevel _getUrgencyLevel(int days) {
    if (days <= 7) return UrgencyLevel.critical;
    if (days <= 30) return UrgencyLevel.high;
    if (days <= 90) return UrgencyLevel.medium;
    return UrgencyLevel.low;
  }

  Map<String, Color> _getUrgencyColors(UrgencyLevel urgency, ColorScheme colorScheme) {
    switch (urgency) {
      case UrgencyLevel.critical:
        return {
          'background': Colors.red.shade50,
          'border': Colors.red.shade400,
          'text': Colors.red.shade700,
          'icon': Colors.red.shade600,
          'shadow': Colors.red.withValues(alpha: 0.2),
        };
      case UrgencyLevel.high:
        return {
          'background': Colors.orange.shade50,
          'border': Colors.orange.shade400,
          'text': Colors.orange.shade700,
          'icon': Colors.orange.shade600,
          'shadow': Colors.orange.withValues(alpha: 0.2),
        };
      case UrgencyLevel.medium:
        return {
          'background': colorScheme.tertiaryContainer,
          'border': colorScheme.tertiary,
          'text': colorScheme.onTertiaryContainer,
          'icon': colorScheme.tertiary,
          'shadow': colorScheme.tertiary.withValues(alpha: 0.1),
        };
      case UrgencyLevel.low:
        return {
          'background': colorScheme.secondaryContainer,
          'border': colorScheme.secondary,
          'text': colorScheme.onSecondaryContainer,
          'icon': colorScheme.secondary,
          'shadow': colorScheme.secondary.withValues(alpha: 0.1),
        };
    }
  }

  IconData _getUrgencyIcon(UrgencyLevel urgency) {
    switch (urgency) {
      case UrgencyLevel.critical:
        return Icons.warning_rounded;
      case UrgencyLevel.high:
        return Icons.schedule_rounded;
      case UrgencyLevel.medium:
        return Icons.calendar_today_rounded;
      case UrgencyLevel.low:
        return Icons.event_available_rounded;
    }
  }

  String _getUrgencyText(int days, UrgencyLevel urgency) {
    switch (urgency) {
      case UrgencyLevel.critical:
        if (days == 0) return 'MATURES TODAY';
        if (days == 1) return 'MATURES TOMORROW';
        return '$days DAYS LEFT';
      case UrgencyLevel.high:
        if (days <= 7) return '$days DAYS LEFT';
        final weeks = (days / 7).floor();
        return '$weeks WEEKS LEFT';
      case UrgencyLevel.medium:
        final months = (days / 30).floor();
        return '$months MONTHS LEFT';
      case UrgencyLevel.low:
        final months = (days / 30).floor();
        return '$months MONTHS LEFT';
    }
  }
}

enum UrgencyLevel {
  critical,
  high,
  medium,
  low,
}

