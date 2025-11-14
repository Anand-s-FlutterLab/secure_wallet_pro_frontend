import 'package:flutter/material.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../domain/models/crypto_model.dart';
import 'mini_bar_chart.dart';

class CryptoCard extends StatelessWidget {
  final CryptoModel crypto;
  final VoidCallback? onTap;
  final List<double>? priceHistory;

  const CryptoCard({
    super.key,
    required this.crypto,
    this.onTap,
    this.priceHistory,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final currencyFormatter = CurrencyFormatter.currency(decimalDigits: 2);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: (crypto.isGain() 
                ? Colors.green 
                : crypto.currentValue != null && crypto.currentValue! < crypto.totalInvestment 
                    ? Colors.red 
                    : colorScheme.primary)
                .withValues(alpha: 0.2),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: colorScheme.shadow.withValues(alpha: 0.1),
              blurRadius: 12,
              offset: const Offset(0, 4),
              spreadRadius: 0,
            ),
          ],
        ),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: LinearGradient(
              colors: [
                colorScheme.surfaceContainerHighest,
                colorScheme.surfaceContainerHigh,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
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
                          crypto.getDisplayName(),
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: colorScheme.onSurface,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(
                              Icons.currency_bitcoin,
                              size: 14,
                              color: colorScheme.onSurface.withValues(alpha: 0.7),
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                crypto.cryptoSymbol,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: colorScheme.onSurface.withValues(alpha: 0.7),
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: _getStatusColor(crypto.status)
                          .withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: _getStatusColor(crypto.status).withValues(alpha: 0.3),
                        width: 1,
                      ),
                    ),
                    child: Text(
                      crypto.status.toUpperCase(),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: _getStatusColor(crypto.status),
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Current Price',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurface.withValues(alpha: 0.6),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          crypto.currentPrice != null
                              ? currencyFormatter.format(crypto.currentPrice!)
                              : 'N/A',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: colorScheme.onSurface,
                          ),
                        ),
                        if (crypto.dayChangePercent != null) ...[
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Icon(
                                crypto.dayChangePercent! >= 0
                                    ? Icons.trending_up
                                    : Icons.trending_down,
                                size: 14,
                                color: crypto.dayChangePercent! >= 0
                                    ? Colors.green
                                    : Colors.red,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${crypto.dayChangePercent! >= 0 ? '+' : ''}${crypto.dayChangePercent!.toStringAsFixed(2)}%',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: crypto.dayChangePercent! >= 0
                                      ? Colors.green
                                      : Colors.red,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (priceHistory != null && priceHistory!.isNotEmpty)
                    MiniBarChart(
                      data: priceHistory!,
                      width: 80,
                      height: 40,
                      positiveColor: Colors.green,
                      negativeColor: Colors.red,
                    ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _buildInfoItem(
                      theme,
                      colorScheme,
                      'Quantity',
                      crypto.quantity.toStringAsFixed(8),
                    ),
                  ),
                  Expanded(
                    child: _buildInfoItem(
                      theme,
                      colorScheme,
                      'Avg Price',
                      currencyFormatter.format(crypto.averagePurchasePrice),
                    ),
                  ),
                  Expanded(
                    child: _buildInfoItem(
                      theme,
                      colorScheme,
                      'Current Value',
                      crypto.currentValue != null
                          ? currencyFormatter.format(crypto.currentValue!)
                          : 'N/A',
                      valueColor: crypto.currentValue != null
                          ? (crypto.isGain() ? Colors.green : Colors.red)
                          : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Divider(color: colorScheme.onSurface.withValues(alpha: 0.1)),
              const SizedBox(height: 12),
              if (crypto.unrealizedGainLoss != null) ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: colorScheme.primaryContainer.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Gain/Loss',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onPrimaryContainer,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Flexible(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              crypto.isGain() ? Icons.trending_up : Icons.trending_down,
                              size: 16,
                              color: crypto.isGain() ? Colors.green : Colors.red,
                            ),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                '${crypto.isGain() ? '+' : ''}${currencyFormatter.format(crypto.unrealizedGainLoss!)} (${crypto.unrealizedGainLossPercent?.toStringAsFixed(2) ?? '0.00'}%)',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: crypto.isGain() ? Colors.green : Colors.red,
                                  fontWeight: FontWeight.w600,
                                ),
                                overflow: TextOverflow.ellipsis,
                                maxLines: 1,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'active':
        return Colors.greenAccent;
      case 'closed':
        return Colors.grey;
      default:
        return Colors.orange;
    }
  }

  Widget _buildInfoItem(
    ThemeData theme,
    ColorScheme colorScheme,
    String label,
    String value, {
    Color? valueColor,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: colorScheme.onSurface.withValues(alpha: 0.6),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: valueColor ?? colorScheme.onSurface,
          ),
        ),
      ],
    );
  }
}

