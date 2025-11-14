import 'package:flutter/material.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../domain/models/stock_model.dart';
import 'mini_bar_chart.dart';
import '../stock_details_screen.dart';

class StockCard extends StatelessWidget {
  final StockModel stock;
  final VoidCallback? onTap;
  final VoidCallback? onAddToWatchlist;
  final List<double>? priceHistory; // For sparkline

  const StockCard({
    super.key,
    required this.stock,
    this.onTap,
    this.onAddToWatchlist,
    this.priceHistory,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final currencyFormatter = CurrencyFormatter.currency(decimalDigits: 2);

    return GestureDetector(
      onTap: onTap ?? () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => StockDetailsScreen(stockId: stock.id),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: (stock.isGain() 
                ? Colors.green 
                : stock.currentValue != null && stock.currentValue! < stock.totalInvestment 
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
              // Header: Name, Symbol, Status
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          stock.getDisplayName(),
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
                              Icons.trending_up,
                              size: 14,
                              color: colorScheme.onSurface.withValues(alpha: 0.7),
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                stock.stockSymbol,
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
                      color: _getStatusColor(stock.status)
                          .withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: _getStatusColor(stock.status).withValues(alpha: 0.3),
                        width: 1,
                      ),
                    ),
                    child: Text(
                      stock.status.toUpperCase(),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: _getStatusColor(stock.status),
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ],
              ),
            const SizedBox(height: 16),
            
            // Main metrics row
            Row(
              children: [
                // Current Price and Day Change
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
                        stock.currentPrice != null
                            ? currencyFormatter.format(stock.currentPrice!)
                            : 'N/A',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: colorScheme.onSurface,
                        ),
                      ),
                      if (stock.dayChangePercent != null) ...[
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(
                              stock.dayChangePercent! >= 0
                                  ? Icons.trending_up
                                  : Icons.trending_down,
                              size: 14,
                              color: stock.dayChangePercent! >= 0
                                  ? Colors.green
                                  : Colors.red,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${stock.dayChangePercent! >= 0 ? '+' : ''}${stock.dayChangePercent!.toStringAsFixed(2)}%',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: stock.dayChangePercent! >= 0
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
                
                // Mini Bar Chart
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
            
            // Holdings info
            Row(
              children: [
                Expanded(
                  child: _buildInfoItem(
                    theme,
                    colorScheme,
                    'Quantity',
                    stock.numberOfShares.toStringAsFixed(2),
                  ),
                ),
                Expanded(
                  child: _buildInfoItem(
                    theme,
                    colorScheme,
                    'Avg Price',
                    currencyFormatter.format(stock.averagePurchasePrice),
                  ),
                ),
                Expanded(
                  child: _buildInfoItem(
                    theme,
                    colorScheme,
                    'Current Value',
                    stock.currentValue != null
                        ? currencyFormatter.format(stock.currentValue!)
                        : 'N/A',
                    valueColor: stock.currentValue != null
                        ? (stock.isGain() ? Colors.green : Colors.red)
                        : null,
                  ),
                ),
              ],
            ),
            
              const SizedBox(height: 12),
              Divider(color: colorScheme.onSurface.withValues(alpha: 0.1)),
              const SizedBox(height: 12),
              // Gain/Loss
              if (stock.unrealizedGainLoss != null) ...[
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
                      Row(
                        children: [
                          Icon(
                            stock.isGain() ? Icons.trending_up : Icons.trending_down,
                            size: 16,
                            color: stock.isGain() ? Colors.green : Colors.red,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${stock.isGain() ? '+' : ''}${currencyFormatter.format(stock.unrealizedGainLoss!)} (${stock.unrealizedGainLossPercent?.toStringAsFixed(2) ?? '0.00'}%)',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: stock.isGain() ? Colors.green : Colors.red,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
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


