import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/utils/currency_formatter.dart';
import '../data/services/stock_api_service.dart';
import '../domain/models/stock_model.dart';
import '../domain/models/stock_price_history_model.dart';
import '../../../shared/widgets/documents_section_widget.dart';
import '../../../shared/models/document_model_extensions.dart';
import '../../../shared/widgets/charts/advanced_stock_chart.dart';
import 'create_stock_screen.dart';

class StockDetailsScreen extends StatefulWidget {
  final String stockId;

  const StockDetailsScreen({super.key, required this.stockId});

  @override
  State<StockDetailsScreen> createState() => _StockDetailsScreenState();
}

class _StockDetailsScreenState extends State<StockDetailsScreen>
    with SingleTickerProviderStateMixin {
  final StockApiService _stockApiService = StockApiService();
  StockModel? _stockDetails;
  StockPriceHistoryModel? _priceHistory;
  bool _isLoading = true;
  bool _isLoadingPriceHistory = false;
  String? _error;
  late AnimationController _animationController;
  bool _isUpdatingPrices = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _loadStockDetails();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _loadStockDetails() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final details = await _stockApiService.getStockDetails(widget.stockId);
      if (mounted) {
        setState(() {
          _stockDetails = details;
          _isLoading = false;
        });
        _animationController.forward();
        // Load price history after stock details are loaded
        _loadPriceHistory();
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _loadPriceHistory() async {
    setState(() {
      _isLoadingPriceHistory = true;
    });

    try {
      final priceHistory = await _stockApiService.getStockPriceHistory(widget.stockId);
      if (mounted) {
        setState(() {
          _priceHistory = priceHistory;
          _isLoadingPriceHistory = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoadingPriceHistory = false;
          // Don't show error for price history, just log it
          print('Failed to load price history: $e');
        });
      }
    }
  }

  Future<void> _updatePrices() async {
    setState(() {
      _isUpdatingPrices = true;
    });

    try {
      await _stockApiService.updateStockPrices(stockId: widget.stockId);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Stock prices updated successfully'),
            backgroundColor: Colors.green,
          ),
        );
        _loadStockDetails();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to update prices: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isUpdatingPrices = false;
        });
      }
    }
  }

  Future<void> _deleteStock() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Stock'),
        content: const Text(
          'Are you sure you want to delete this stock? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await _stockApiService.deleteStock(widget.stockId);
        if (mounted) {
          Navigator.pop(context, true);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Stock deleted successfully'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to delete stock: ${e.toString()}'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }


  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        title: Text(
          'Stock Details',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          if (_stockDetails != null)
            IconButton(
              icon: _isUpdatingPrices
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.refresh),
              onPressed: _isUpdatingPrices ? null : _updatePrices,
              tooltip: 'Update prices',
            ),
          if (_stockDetails != null)
            PopupMenuButton<String>(
              onSelected: (value) async {
                if (value == 'edit') {
                  final result = await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          CreateStockScreen(existingStock: _stockDetails),
                    ),
                  );
                  if (result == true) {
                    _loadStockDetails();
                  }
                } else if (value == 'delete') {
                  _deleteStock();
                }
              },
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'edit',
                  child: Row(
                    children: [
                      Icon(Icons.edit_outlined),
                      SizedBox(width: 8),
                      Text('Edit Stock'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'delete',
                  child: Row(
                    children: [
                      Icon(Icons.delete_outline, color: Colors.red),
                      SizedBox(width: 8),
                      Text('Delete Stock', style: TextStyle(color: Colors.red)),
                    ],
                  ),
                ),
              ],
            ),
        ],
      ),
      body: _isLoading
          ? _buildLoadingState(colorScheme)
          : _error != null
          ? _buildErrorState(theme, colorScheme)
          : _buildContent(theme, colorScheme),
    );
  }

  Widget _buildContent(ThemeData theme, ColorScheme colorScheme) {
    final stock = _stockDetails!;
    final currencyFormatter = CurrencyFormatter.currency(decimalDigits: 2);
    final dateFormatter = DateFormat('dd MMM yyyy');

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 20,
        children: [
          FadeTransition(
            opacity: _animationController,
            child: _buildHeaderCard(stock, theme, colorScheme, currencyFormatter),
          ),

          // Quick Stats Cards
          FadeTransition(
            opacity: Tween<double>(begin: 0, end: 1).animate(
              CurvedAnimation(
                parent: _animationController,
                curve: const Interval(0.1, 1.0, curve: Curves.easeOut),
              ),
            ),
            child: _buildQuickStats(stock, theme, colorScheme, currencyFormatter),
          ),

          FadeTransition(
            opacity: Tween<double>(begin: 0, end: 1).animate(
              CurvedAnimation(
                parent: _animationController,
                curve: const Interval(0.15, 1.0, curve: Curves.easeOut),
              ),
            ),
            child: _buildPriceChartSection(theme, colorScheme),
          ),

          FadeTransition(
            opacity: Tween<double>(begin: 0, end: 1).animate(
              CurvedAnimation(
                parent: _animationController,
                curve: const Interval(0.2, 1.0, curve: Curves.easeOut),
              ),
            ),
            child: _buildSectionCard(
              'Stock Information',
              Icons.info,
              [
                _buildDetailRow('Symbol', stock.stockSymbol, theme, colorScheme),
                if (stock.stockName != null)
                  _buildDetailRow('Name', stock.stockName!, theme, colorScheme),
                if (stock.exchange != null)
                  _buildDetailRow('Exchange', stock.exchange!, theme, colorScheme),
                if (stock.isin != null)
                  _buildDetailRow('ISIN', stock.isin!, theme, colorScheme),
                _buildDetailRow(
                  'Shares',
                  stock.numberOfShares.toStringAsFixed(2),
                  theme,
                  colorScheme,
                ),
                _buildDetailRow(
                  'Avg Purchase Price',
                  currencyFormatter.format(stock.averagePurchasePrice),
                  theme,
                  colorScheme,
                ),
                if (stock.currentPrice != null)
                  _buildDetailRow(
                    'Current Price',
                    currencyFormatter.format(stock.currentPrice!),
                    theme,
                    colorScheme,
                  ),
                if (stock.dayChangePercent != null)
                  _buildDetailRow(
                    'Day Change',
                    '${stock.dayChangePercent! >= 0 ? '+' : ''}${stock.dayChangePercent!.toStringAsFixed(2)}%',
                    theme,
                    colorScheme,
                    valueColor: stock.dayChangePercent! >= 0
                        ? Colors.green
                        : Colors.red,
                  ),
              ],
              theme,
              colorScheme,
            ),
          ),

          FadeTransition(
            opacity: Tween<double>(begin: 0, end: 1).animate(
              CurvedAnimation(
                parent: _animationController,
                curve: const Interval(0.3, 1.0, curve: Curves.easeOut),
              ),
            ),
            child: _buildSectionCard(
              'Investment Details',
              Icons.account_balance_wallet,
              [
                _buildDetailRow(
                  'Total Investment',
                  currencyFormatter.format(stock.totalInvestment),
                  theme,
                  colorScheme,
                ),
                if (stock.currentValue != null)
                  _buildDetailRow(
                    'Current Value',
                    currencyFormatter.format(stock.currentValue!),
                    theme,
                    colorScheme,
                  ),
                if (stock.unrealizedGainLoss != null)
                  _buildDetailRow(
                    'Gain/Loss',
                    '${stock.isGain() ? '+' : ''}${currencyFormatter.format(stock.unrealizedGainLoss!)}',
                    theme,
                    colorScheme,
                    valueColor: stock.isGain() ? Colors.green : Colors.red,
                  ),
                if (stock.unrealizedGainLossPercent != null)
                  _buildDetailRow(
                    'Gain/Loss %',
                    '${stock.isGain() ? '+' : ''}${stock.unrealizedGainLossPercent!.toStringAsFixed(2)}%',
                    theme,
                    colorScheme,
                    valueColor: stock.isGain() ? Colors.green : Colors.red,
                  ),
                _buildDetailRow(
                  'Purchase Date',
                  dateFormatter.format(stock.purchaseDate),
                  theme,
                  colorScheme,
                ),
              ],
              theme,
              colorScheme,
            ),
          ),

          if (stock.brokerName != null || stock.brokerAccountNumber != null)
            FadeTransition(
              opacity: Tween<double>(begin: 0, end: 1).animate(
                CurvedAnimation(
                  parent: _animationController,
                  curve: const Interval(0.4, 1.0, curve: Curves.easeOut),
                ),
              ),
              child: _buildSectionCard(
                'Broker Details',
                Icons.business,
                [
                  if (stock.brokerName != null)
                    _buildDetailRow(
                      'Broker Name',
                      stock.brokerName!,
                      theme,
                      colorScheme,
                    ),
                  if (stock.brokerAccountNumber != null)
                    _buildDetailRow(
                      'Account Number',
                      stock.brokerAccountNumber!,
                      theme,
                      colorScheme,
                    ),
                  if (stock.dematAccountNumber != null)
                    _buildDetailRow(
                      'Demat Account',
                      stock.dematAccountNumber!,
                      theme,
                      colorScheme,
                    ),
                ],
                theme,
                colorScheme,
              ),
            ),

          if (stock.marketCap != null || stock.dividendYield != null)
            FadeTransition(
              opacity: Tween<double>(begin: 0, end: 1).animate(
                CurvedAnimation(
                  parent: _animationController,
                  curve: const Interval(0.5, 1.0, curve: Curves.easeOut),
                ),
              ),
              child: _buildSectionCard(
                'Market Data',
                Icons.trending_up,
                [
                  if (stock.marketCap != null)
                    _buildDetailRow(
                      'Market Cap',
                      '₹${_formatMarketCap(stock.marketCap!)}',
                      theme,
                      colorScheme,
                    ),
                  if (stock.dividendYield != null)
                    _buildDetailRow(
                      'Dividend Yield',
                      '${stock.dividendYield!.toStringAsFixed(2)}%',
                      theme,
                      colorScheme,
                    ),
                  if (stock.previousClose != null)
                    _buildDetailRow(
                      'Previous Close',
                      currencyFormatter.format(stock.previousClose!),
                      theme,
                      colorScheme,
                    ),
                ],
                theme,
                colorScheme,
              ),
            ),

          if (stock.notes != null && stock.notes!.isNotEmpty)
            FadeTransition(
              opacity: Tween<double>(begin: 0, end: 1).animate(
                CurvedAnimation(
                  parent: _animationController,
                  curve: const Interval(0.6, 1.0, curve: Curves.easeOut),
                ),
              ),
              child: _buildSectionCard(
                'Notes',
                Icons.notes,
                [
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      stock.notes!,
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                ],
                theme,
                colorScheme,
              ),
            ),

          FadeTransition(
            opacity: Tween<double>(begin: 0, end: 1).animate(
              CurvedAnimation(
                parent: _animationController,
                curve: const Interval(0.7, 1.0, curve: Curves.easeOut),
              ),
            ),
            child: DocumentsSectionWidget(
              documents: (stock.documents ?? []).toDocumentModelList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPriceChartSection(
    ThemeData theme,
    ColorScheme colorScheme,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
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
            children: [
              Icon(Icons.show_chart, color: colorScheme.primary, size: 24),
              const SizedBox(width: 12),
              Text(
                'Price History',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (_isLoadingPriceHistory) ...[
                const SizedBox(width: 12),
                SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: colorScheme.primary,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 16),
          if (_priceHistory != null)
            AdvancedStockChart(
              priceHistory: _priceHistory!,
              priceLineColor: _stockDetails!.isGain() ? Colors.green : Colors.red,
              holdingsValueColor: Colors.green,
              investedColor: Colors.orange,
              buyMarkerColor: Colors.blue,
            )
          else if (_isLoadingPriceHistory)
            SizedBox(
              height: 300,
              child: Center(
                child: CircularProgressIndicator(color: colorScheme.primary),
              ),
            )
          else
            SizedBox(
              height: 300,
              child: Center(
                child: Text(
                  'Price history will load shortly...',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurface.withValues(alpha: 0.6),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  String _formatMarketCap(int marketCap) {
    if (marketCap >= 1000000000000) {
      return '${(marketCap / 1000000000000).toStringAsFixed(2)}T';
    } else if (marketCap >= 1000000000) {
      return '${(marketCap / 1000000000).toStringAsFixed(2)}B';
    } else if (marketCap >= 1000000) {
      return '${(marketCap / 1000000).toStringAsFixed(2)}M';
    } else if (marketCap >= 1000) {
      return '${(marketCap / 1000).toStringAsFixed(2)}K';
    }
    return marketCap.toString();
  }

  Widget _buildHeaderCard(StockModel stock, ThemeData theme,
      ColorScheme colorScheme, NumberFormat currencyFormatter) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFF1E3A5F), // Deep financial blue
            const Color(0xFF2E5984), // Medium blue
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1E3A5F).withValues(alpha: 0.3),
            blurRadius: 16,
            offset: const Offset(0, 6),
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
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      stock.getDisplayName(),
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          Icons.trending_up,
                          size: 14,
                          color: Colors.white.withValues(alpha: 0.8),
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            stock.stockSymbol,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: Colors.white.withValues(alpha: 0.8),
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
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.3),
                    width: 1,
                  ),
                ),
                child: Text(
                  stock.status.toUpperCase(),
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            'Current Value',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: Colors.white.withValues(alpha: 0.9),
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            stock.currentValue != null
                ? currencyFormatter.format(stock.currentValue!)
                : 'N/A',
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: Colors.white,
              letterSpacing: -0.5,
            ),
          ),
          if (stock.unrealizedGainLoss != null) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.2),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    stock.isGain() ? Icons.trending_up_rounded : Icons.trending_down_rounded,
                    color: stock.isGain() ? Colors.greenAccent : Colors.redAccent,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${stock.isGain() ? '+' : ''}${currencyFormatter.format(stock.unrealizedGainLoss!)} (${stock.unrealizedGainLossPercent?.toStringAsFixed(2) ?? '0.00'}%)',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildQuickStats(
    StockModel stock,
    ThemeData theme,
    ColorScheme colorScheme,
    NumberFormat currencyFormatter,
  ) {
    return Row(
      children: [
        Expanded(
          child: _buildQuickStatCard(
            'Investment',
            currencyFormatter.format(stock.totalInvestment),
            Icons.account_balance_wallet,
            colorScheme.primary,
            theme,
            colorScheme,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildQuickStatCard(
            'Shares',
            stock.numberOfShares.toStringAsFixed(2),
            Icons.pie_chart,
            Colors.blue,
            theme,
            colorScheme,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildQuickStatCard(
            'Avg Price',
            currencyFormatter.format(stock.averagePurchasePrice),
            Icons.price_check,
            Colors.orange,
            theme,
            colorScheme,
          ),
        ),
      ],
    );
  }

  Widget _buildQuickStatCard(
    String label,
    String value,
    IconData icon,
    Color iconColor,
    ThemeData theme,
    ColorScheme colorScheme,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: colorScheme.shadow.withValues(alpha: 0.08),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              icon,
              color: iconColor,
              size: 20,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: colorScheme.onSurface,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurface.withValues(alpha: 0.7),
            ),
          ),
        ],
      ),
    );
  }


  Widget _buildSectionCard(
    String title,
    IconData icon,
    List<Widget> children,
    ThemeData theme,
    ColorScheme colorScheme,
  ) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: colorScheme.shadow.withValues(alpha: 0.08),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  color: colorScheme.onPrimaryContainer,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                title,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: colorScheme.onSurface,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          ...children,
        ],
      ),
    );
  }

  Widget _buildDetailRow(
    String label,
    String value,
    ThemeData theme,
    ColorScheme colorScheme, {
    Color? valueColor,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurface.withValues(alpha: 0.7),
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              value,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: valueColor ?? colorScheme.onSurface,
              ),
              textAlign: TextAlign.end,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingState(ColorScheme colorScheme) {
    return Center(
      child: CircularProgressIndicator(
        color: colorScheme.primary,
      ),
    );
  }

  Widget _buildErrorState(ThemeData theme, ColorScheme colorScheme) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 80, color: colorScheme.error),
            const SizedBox(height: 16),
            Text(
              'Failed to load stock details',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _error ?? 'Please try again',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurface.withValues(alpha: 0.7),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _loadStockDetails,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

}

