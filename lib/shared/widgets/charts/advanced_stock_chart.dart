import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../feature/stock/domain/models/stock_price_history_model.dart';

enum ChartViewMode {
  priceOnly,
  portfolioValue,
  both,
}

enum DateRange {
  oneWeek,
  oneMonth,
  threeMonths,
  oneYear,
  max,
}

class AdvancedStockChart extends StatefulWidget {
  final StockPriceHistoryModel priceHistory;
  final Color? priceLineColor;
  final Color? holdingsValueColor;
  final Color? investedColor;
  final Color? buyMarkerColor;

  const AdvancedStockChart({
    super.key,
    required this.priceHistory,
    this.priceLineColor,
    this.holdingsValueColor,
    this.investedColor,
    this.buyMarkerColor,
  });

  @override
  State<AdvancedStockChart> createState() => _AdvancedStockChartState();
}

class _AdvancedStockChartState extends State<AdvancedStockChart> {
  ChartViewMode _viewMode = ChartViewMode.priceOnly;
  DateRange _dateRange = DateRange.max;
  bool _showBuyMarkers = true;
  bool _useLogScale = false;
  int? _hoveredIndex;

  @override
  Widget build(BuildContext context) {
    if (widget.priceHistory.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.show_chart,
                size: 48,
                color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.4),
              ),
              const SizedBox(height: 16),
              Text(
                'No price history data available',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                    ),
              ),
              if (widget.priceHistory.meta.error != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    widget.priceHistory.meta.error!,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.error,
                        ),
                    textAlign: TextAlign.center,
                  ),
                ),
            ],
          ),
        ),
      );
    }

    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    // Filter data based on date range
    final filteredData = _getFilteredData();

    if (filteredData.dates.isEmpty) {
      return Center(
        child: Text(
          'No data for selected date range',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: colorScheme.onSurface.withValues(alpha: 0.6),
          ),
        ),
      );
    }

    // Calculate min/max values for axes
    final priceMin = filteredData.price.reduce((a, b) => a < b ? a : b);
    final priceMax = filteredData.price.reduce((a, b) => a > b ? a : b);
    final holdingsMin = filteredData.holdingsValue.isNotEmpty
        ? filteredData.holdingsValue.reduce((a, b) => a < b ? a : b)
        : 0.0;
    final holdingsMax = filteredData.holdingsValue.isNotEmpty
        ? filteredData.holdingsValue.reduce((a, b) => a > b ? a : b)
        : 0.0;

    final priceLineColor = widget.priceLineColor ?? colorScheme.primary;
    final holdingsValueColor = widget.holdingsValueColor ?? Colors.green;
    final investedColor = widget.investedColor ?? Colors.orange;
    final buyMarkerColor = widget.buyMarkerColor ?? Colors.blue;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Controls
        _buildControls(theme, colorScheme),
        const SizedBox(height: 16),

        // Chart
        SizedBox(
          height: 300,
          child: LineChart(
            _buildChartData(
              filteredData,
              priceMin,
              priceMax,
              holdingsMin,
              holdingsMax,
              priceLineColor,
              holdingsValueColor,
              investedColor,
              buyMarkerColor,
              theme,
              colorScheme,
            ),
          ),
        ),

        // Legend
        _buildLegend(
          theme,
          colorScheme,
          priceLineColor,
          holdingsValueColor,
          investedColor,
        ),

        // Meta info
        if (widget.priceHistory.meta.priceSource.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              'Data source: ${widget.priceHistory.meta.priceSource} • '
              'Last updated: ${_formatDate(widget.priceHistory.meta.lastUpdated)}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurface.withValues(alpha: 0.6),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildControls(ThemeData theme, ColorScheme colorScheme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // View mode toggle
        Wrap(
          spacing: 8,
          children: [
            _buildChip(
              'Price',
              _viewMode == ChartViewMode.priceOnly,
              () => setState(() => _viewMode = ChartViewMode.priceOnly),
              theme,
              colorScheme,
            ),
            _buildChip(
              'Portfolio',
              _viewMode == ChartViewMode.portfolioValue,
              () => setState(() => _viewMode = ChartViewMode.portfolioValue),
              theme,
              colorScheme,
            ),
            _buildChip(
              'Both',
              _viewMode == ChartViewMode.both,
              () => setState(() => _viewMode = ChartViewMode.both),
              theme,
              colorScheme,
            ),
          ],
        ),
        const SizedBox(height: 12),
        // Date range selector
        Wrap(
          spacing: 8,
          children: [
            _buildChip(
              '1W',
              _dateRange == DateRange.oneWeek,
              () => setState(() => _dateRange = DateRange.oneWeek),
              theme,
              colorScheme,
            ),
            _buildChip(
              '1M',
              _dateRange == DateRange.oneMonth,
              () => setState(() => _dateRange = DateRange.oneMonth),
              theme,
              colorScheme,
            ),
            _buildChip(
              '3M',
              _dateRange == DateRange.threeMonths,
              () => setState(() => _dateRange = DateRange.threeMonths),
              theme,
              colorScheme,
            ),
            _buildChip(
              '1Y',
              _dateRange == DateRange.oneYear,
              () => setState(() => _dateRange = DateRange.oneYear),
              theme,
              colorScheme,
            ),
            _buildChip(
              'Max',
              _dateRange == DateRange.max,
              () => setState(() => _dateRange = DateRange.max),
              theme,
              colorScheme,
            ),
          ],
        ),
        const SizedBox(height: 8),
        // Additional toggles
        Row(
          children: [
            _buildToggle(
              'Buy Markers',
              _showBuyMarkers,
              (value) => setState(() => _showBuyMarkers = value),
              theme,
            ),
            const SizedBox(width: 16),
            _buildToggle(
              'Log Scale',
              _useLogScale,
              (value) => setState(() => _useLogScale = value),
              theme,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildChip(
    String label,
    bool selected,
    VoidCallback onTap,
    ThemeData theme,
    ColorScheme colorScheme,
  ) {
    return FilterChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      selectedColor: colorScheme.primaryContainer,
      labelStyle: TextStyle(
        color: selected
            ? colorScheme.onPrimaryContainer
            : colorScheme.onSurface,
        fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
      ),
    );
  }

  Widget _buildToggle(
    String label,
    bool value,
    ValueChanged<bool> onChanged,
    ThemeData theme,
  ) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: theme.textTheme.bodySmall,
        ),
        const SizedBox(width: 8),
        Switch(
          value: value,
          onChanged: onChanged,
        ),
      ],
    );
  }

  FilteredData _getFilteredData() {
    if (widget.priceHistory.isEmpty) {
      return FilteredData([], [], [], [], [], []);
    }

    final now = DateTime.now();
    DateTime startDate;

    switch (_dateRange) {
      case DateRange.oneWeek:
        startDate = now.subtract(const Duration(days: 7));
        break;
      case DateRange.oneMonth:
        startDate = now.subtract(const Duration(days: 30));
        break;
      case DateRange.threeMonths:
        startDate = now.subtract(const Duration(days: 90));
        break;
      case DateRange.oneYear:
        startDate = now.subtract(const Duration(days: 365));
        break;
      case DateRange.max:
        startDate = DateTime.parse(widget.priceHistory.dates.first);
        break;
    }

    final dates = <String>[];
    final price = <double>[];
    final holdingsValue = <double>[];
    final investedCumulative = <double>[];
    final profitLoss = <double>[];
    final profitLossPercent = <double>[];

    for (int i = 0; i < widget.priceHistory.dates.length; i++) {
      final date = DateTime.parse(widget.priceHistory.dates[i]);
      if (date.isAfter(startDate.subtract(const Duration(days: 1)))) {
        dates.add(widget.priceHistory.dates[i]);
        price.add(widget.priceHistory.price[i]);
        holdingsValue.add(widget.priceHistory.holdingsValue[i]);
        investedCumulative.add(widget.priceHistory.investedCumulative[i]);
        profitLoss.add(widget.priceHistory.profitLoss[i]);
        profitLossPercent.add(widget.priceHistory.profitLossPercent[i]);
      }
    }

    return FilteredData(
      dates,
      price,
      holdingsValue,
      investedCumulative,
      profitLoss,
      profitLossPercent,
    );
  }

  LineChartData _buildChartData(
    FilteredData data,
    double priceMin,
    double priceMax,
    double holdingsMin,
    double holdingsMax,
    Color priceLineColor,
    Color holdingsValueColor,
    Color investedColor,
    Color buyMarkerColor,
    ThemeData theme,
    ColorScheme colorScheme,
  ) {
    // Ensure minimum range for Y-axis to prevent display issues
    // This padding ensures the chart always has a visible range, even when all prices are the same
    final priceRange = priceMax - priceMin;
    final pricePadding = priceRange > 0 
        ? priceRange * 0.1 
        : (priceMax > 0 ? priceMax * 0.05 : 1.0);
    
    // Calculate safe min/max Y values
    final safeMinY = (priceMin - pricePadding).clamp(0.0, double.infinity);
    final safeMaxY = priceMax + pricePadding;
    
    final lineBarsData = <LineChartBarData>[];

    // Price line (always shown when priceOnly or both)
    if (_viewMode == ChartViewMode.priceOnly || _viewMode == ChartViewMode.both) {
      lineBarsData.add(
        LineChartBarData(
          spots: data.price.asMap().entries.map((entry) {
            return FlSpot(entry.key.toDouble(), entry.value);
          }).toList(),
          isCurved: true,
          color: priceLineColor,
          barWidth: 3,
          isStrokeCapRound: true,
          dotData: FlDotData(
            show: _hoveredIndex != null,
            getDotPainter: (spot, percent, barData, index) {
              if (index == _hoveredIndex) {
                return FlDotCirclePainter(
                  radius: 6,
                  color: priceLineColor,
                  strokeWidth: 2,
                  strokeColor: colorScheme.surface,
                );
              }
              return FlDotCirclePainter(
                radius: 0,
                color: Colors.transparent,
              );
            },
          ),
          belowBarData: BarAreaData(
            show: true,
            color: priceLineColor.withValues(alpha: 0.1),
          ),
        ),
      );
    }

    // Holdings value line (shown when portfolioValue or both)
    if (_viewMode == ChartViewMode.portfolioValue || _viewMode == ChartViewMode.both) {
      // Normalize holdings value to price scale if showing both
      final normalizedHoldings = _viewMode == ChartViewMode.both
          ? data.holdingsValue.map((v) {
              // Normalize to price range
              final range = holdingsMax - holdingsMin;
              final priceRange = priceMax - priceMin;
              if (range > 0 && priceRange > 0) {
                return priceMin + ((v - holdingsMin) / range) * priceRange;
              }
              return v;
            }).toList()
          : data.holdingsValue;

      lineBarsData.add(
        LineChartBarData(
          spots: normalizedHoldings.asMap().entries.map((entry) {
            return FlSpot(entry.key.toDouble(), entry.value);
          }).toList(),
          isCurved: true,
          color: holdingsValueColor,
          barWidth: 2,
          isStrokeCapRound: true,
          dotData: const FlDotData(show: false),
          dashArray: [5, 5],
        ),
      );

      // Invested cumulative line
      final normalizedInvested = _viewMode == ChartViewMode.both
          ? data.investedCumulative.map((v) {
              final range = holdingsMax - holdingsMin;
              final priceRange = priceMax - priceMin;
              if (range > 0 && priceRange > 0) {
                return priceMin + ((v - holdingsMin) / range) * priceRange;
              }
              return v;
            }).toList()
          : data.investedCumulative;

      lineBarsData.add(
        LineChartBarData(
          spots: normalizedInvested.asMap().entries.map((entry) {
            return FlSpot(entry.key.toDouble(), entry.value);
          }).toList(),
          isCurved: true,
          color: investedColor,
          barWidth: 2,
          isStrokeCapRound: true,
          dotData: const FlDotData(show: false),
          dashArray: [3, 3],
        ),
      );
    }

    // Add buy markers if enabled
    if (_showBuyMarkers && widget.priceHistory.buyMarkers.isNotEmpty) {
      for (final marker in widget.priceHistory.buyMarkers) {
        // Find the index of the buy marker date in the filtered data
        final markerIndex = data.dates.indexWhere((d) => d == marker.date);
        if (markerIndex >= 0 && markerIndex < data.price.length) {
          // Get the price at the buy marker date
          final markerPrice = data.price[markerIndex];
          
          // Create a line chart bar with only one dot at the buy marker position
          lineBarsData.add(
            LineChartBarData(
              spots: [FlSpot(markerIndex.toDouble(), markerPrice)],
              isCurved: false,
              color: buyMarkerColor,
              barWidth: 0,
              dotData: FlDotData(
                show: true,
                getDotPainter: (spot, percent, barData, index) {
                  return FlDotCirclePainter(
                    radius: 8,
                    color: buyMarkerColor,
                    strokeWidth: 3,
                    strokeColor: colorScheme.surface,
                  );
                },
              ),
            ),
          );
        }
      }
    }

    return LineChartData(
        gridData: FlGridData(
        show: true,
        drawVerticalLine: false,
        horizontalInterval: _useLogScale ? null : (safeMaxY - safeMinY) / 5,
        getDrawingHorizontalLine: (value) {
          return FlLine(
            color: colorScheme.outline.withValues(alpha: 0.2),
            strokeWidth: 1,
          );
        },
      ),
      titlesData: FlTitlesData(
        show: true,
        rightTitles: _viewMode == ChartViewMode.both
            ? AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 50,
                  interval: (holdingsMax - holdingsMin) / 5,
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
              )
            : const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 30,
            interval: data.dates.length > 10 ? (data.dates.length / 5).ceilToDouble() : 1,
            getTitlesWidget: (value, meta) {
              final index = value.toInt();
              if (index >= 0 && index < data.dates.length) {
                return Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    _formatDateShort(data.dates[index]),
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
            interval: (safeMaxY - safeMinY) / 5,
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
        border: Border.all(
          color: colorScheme.outline.withValues(alpha: 0.2),
        ),
      ),
      minX: 0,
      maxX: (data.dates.length - 1).toDouble(),
      minY: _useLogScale ? null : safeMinY,
      maxY: _useLogScale ? null : safeMaxY,
      lineBarsData: lineBarsData,
      lineTouchData: LineTouchData(
        enabled: true,
        touchTooltipData: LineTouchTooltipData(
          getTooltipItems: (List<LineBarSpot> touchedSpots) {
            if (touchedSpots.isEmpty) return [];
            final spot = touchedSpots.first;
            final index = spot.x.toInt();
            if (index < 0 || index >= data.dates.length) return [];

            _hoveredIndex = index;

            return [
              LineTooltipItem(
                'Date: ${_formatDate(data.dates[index])}\n',
                TextStyle(
                  color: colorScheme.onSurface,
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (_viewMode == ChartViewMode.priceOnly || _viewMode == ChartViewMode.both)
                LineTooltipItem(
                  'Price: ${_formatCurrency(data.price[index])}\n',
                  TextStyle(color: priceLineColor),
                ),
              if (_viewMode == ChartViewMode.portfolioValue || _viewMode == ChartViewMode.both) ...[
                LineTooltipItem(
                  'Holdings: ${_formatCurrency(data.holdingsValue[index])}\n',
                  TextStyle(color: holdingsValueColor),
                ),
                LineTooltipItem(
                  'Invested: ${_formatCurrency(data.investedCumulative[index])}\n',
                  TextStyle(color: investedColor),
                ),
                LineTooltipItem(
                  'P/L: ${_formatCurrency(data.profitLoss[index])} '
                  '(${data.profitLossPercent[index] >= 0 ? '+' : ''}${data.profitLossPercent[index].toStringAsFixed(2)}%)\n',
                  TextStyle(
                    color: data.profitLoss[index] >= 0 ? Colors.green : Colors.red,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ];
          },
        ),
        handleBuiltInTouches: true,
      ),
    );
  }

  Widget _buildLegend(
    ThemeData theme,
    ColorScheme colorScheme,
    Color priceLineColor,
    Color holdingsValueColor,
    Color investedColor,
  ) {
    return Wrap(
      spacing: 16,
      runSpacing: 8,
      children: [
        if (_viewMode == ChartViewMode.priceOnly || _viewMode == ChartViewMode.both)
          _buildLegendItem('Price', priceLineColor, theme),
        if (_viewMode == ChartViewMode.portfolioValue || _viewMode == ChartViewMode.both) ...[
          _buildLegendItem('Holdings Value', holdingsValueColor, theme),
          _buildLegendItem('Invested', investedColor, theme),
        ],
        if (_showBuyMarkers && widget.priceHistory.buyMarkers.isNotEmpty)
          _buildLegendItem('Buy', Colors.blue, theme),
      ],
    );
  }

  Widget _buildLegendItem(String label, Color color, ThemeData theme) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 16,
          height: 3,
          color: color,
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: theme.textTheme.bodySmall,
        ),
      ],
    );
  }

  String _formatCurrency(double value) {
    return CurrencyFormatter.format(value, decimalDigits: 2);
  }

  String _formatDate(String dateString) {
    try {
      final date = DateTime.parse(dateString);
      return DateFormat('MMM dd, yyyy').format(date);
    } catch (e) {
      return dateString;
    }
  }

  String _formatDateShort(String dateString) {
    try {
      final date = DateTime.parse(dateString);
      return DateFormat('MMM dd').format(date);
    } catch (e) {
      return dateString;
    }
  }
}

class FilteredData {
  final List<String> dates;
  final List<double> price;
  final List<double> holdingsValue;
  final List<double> investedCumulative;
  final List<double> profitLoss;
  final List<double> profitLossPercent;

  FilteredData(
    this.dates,
    this.price,
    this.holdingsValue,
    this.investedCumulative,
    this.profitLoss,
    this.profitLossPercent,
  );
}

