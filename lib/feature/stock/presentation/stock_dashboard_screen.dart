import 'package:flutter/material.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import '../../../core/utils/currency_formatter.dart';
import '../data/services/stock_api_service.dart';
import '../domain/models/stock_model.dart';
import '../domain/models/stock_summary_model.dart';
import 'create_stock_screen.dart';
import 'widgets/stock_card.dart';
import 'widgets/summary_card.dart';
import '../../../shared/widgets/custom_buttons.dart';

class StockDashboardScreen extends StatefulWidget {
  const StockDashboardScreen({super.key});
  @override
  State<StockDashboardScreen> createState() => _StockDashboardScreenState();
}

class _StockDashboardScreenState extends State<StockDashboardScreen>
    with AutomaticKeepAliveClientMixin, SingleTickerProviderStateMixin {
  final StockApiService _stockApiService = StockApiService();
  final ScrollController _scrollController = ScrollController();

  StockSummaryModel? _summary;
  List<StockModel> _stockList = [];
  bool _isLoadingSummary = true;
  bool _isLoadingList = true;
  bool _isLoadingMore = false;
  String? _error;

  bool _hasMore = true;

  String _selectedStatus = 'all';
  bool _isFilterChanging = false;

  late AnimationController _animationController;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _scrollController.addListener(_onScroll);
    _loadInitialData();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      if (!_isLoadingMore && _hasMore) {
        _loadMoreStocks();
      }
    }
  }

  Future<void> _loadInitialData() async {
    setState(() {
      _isLoadingSummary = true;
      _isLoadingList = true;
      _error = null;
    });

    await Future.wait([_loadSummary(), _loadStockList(refresh: true)]);

    _animationController.forward();
  }

  Future<void> _loadSummary() async {
    try {
      final summary = await _stockApiService.getStockSummary();
      if (mounted) {
        setState(() {
          _summary = summary;
          _isLoadingSummary = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _isLoadingSummary = false;
        });
      }
    }
  }

  Future<void> _loadStockList({bool refresh = false}) async {
    if (refresh) {
      setState(() {
        _stockList.clear();
        _hasMore = true;
      });
    }

    try {
      // Use portfolio endpoint for real-time prices
      final stocks = await _stockApiService.getPortfolio();
      
      // Filter by status if needed
      final filteredStocks = _selectedStatus == 'all'
          ? stocks
          : stocks.where((s) => s.status == _selectedStatus).toList();

      if (mounted) {
        setState(() {
          _stockList = filteredStocks;
          _hasMore = false; // Portfolio returns all stocks
          _isLoadingList = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _isLoadingList = false;
        });
      }
    }
  }
  
  Future<void> _addToWatchlist(StockModel stock) async {
    try {
      await _stockApiService.addToWatchlist(
        stock.stockSymbol,
        stockName: stock.stockName,
        exchange: stock.exchange,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${stock.stockSymbol} added to watchlist'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to add to watchlist: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
  
  List<double> _getPriceHistoryForStock(StockModel stock) {
    // Generate mock price history for sparkline
    // In production, this would come from price history API
    if (stock.currentPrice == null) {
      return [];
    }
    
    // Simple mock: generate 20 data points trending from avg price to current price
    final points = <double>[];
    final startPrice = stock.averagePurchasePrice;
    final endPrice = stock.currentPrice!;
    final steps = 20;
    
    for (int i = 0; i < steps; i++) {
      final ratio = i / (steps - 1);
      final price = startPrice + (endPrice - startPrice) * ratio;
      // Add some randomness for realistic look
      final random = (i % 3 - 1) * 0.02;
      points.add(price * (1 + random));
    }
    
    return points;
  }

  Future<void> _loadMoreStocks() async {
    // Portfolio endpoint returns all stocks, so no pagination needed
    if (_isLoadingMore || !_hasMore) return;
    // This method is kept for compatibility but won't be used with portfolio endpoint
  }

  Future<void> _refreshData() async {
    await _loadInitialData();
  }

  void _changeStatus(String status) async {
    setState(() {
      _selectedStatus = status;
      _isFilterChanging = true;
    });
    await _loadStockList(refresh: true);
    if (mounted) {
      setState(() {
        _isFilterChanging = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        title: Text(
          'Stocks Portfolio',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          IconButton(
            onPressed: _refreshData,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refreshData,
        child: _isLoadingList && _stockList.isEmpty
            ? _buildSkeletonLoader(colorScheme)
            : _buildContent(theme, colorScheme),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const CreateStockScreen()),
          );
          if (result == true) {
            _refreshData();
          }
        },
        icon: const Icon(Icons.add),
        label: const Text('Add Stock'),
      ),
    );
  }

  Widget _buildContent(ThemeData theme, ColorScheme colorScheme) {
    if (_error != null && _stockList.isEmpty) {
      return _buildErrorState(theme, colorScheme);
    }

    return SingleChildScrollView(
      controller: _scrollController,
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 20,
        children: [
          if (_isLoadingSummary)
            _buildSummarySkeletonLoader(colorScheme)
          else if (_summary != null)
            _buildSummaryCards(theme, colorScheme),

          _buildStatusFilter(theme, colorScheme),

          if (_isFilterChanging)
            _buildFilterLoadingState(colorScheme)
          else if (_stockList.isEmpty)
            _buildEmptyState(theme, colorScheme)
          else
            ..._stockList.asMap().entries.map((entry) {
              return FadeTransition(
                opacity: Tween<double>(begin: 0, end: 1).animate(
                  CurvedAnimation(
                    parent: _animationController,
                    curve: Interval(
                      (entry.key * 0.1).clamp(0.0, 1.0),
                      ((entry.key * 0.1) + 0.3).clamp(0.0, 1.0),
                      curve: Curves.easeOut,
                    ),
                  ),
                ),
                child: _buildStockCard(entry.value, theme, colorScheme),
              );
            }).toList(),

          if (_isLoadingMore)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: LoadingAnimationWidget.staggeredDotsWave(
                  color: colorScheme.primary,
                  size: 40,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSummaryCards(ThemeData theme, ColorScheme colorScheme) {
    final summary = _summary!;
    final currencyFormatter = CurrencyFormatter.currency(decimalDigits: 0);

    return Column(
      spacing: 12,
      children: [
        SummaryCard(summary: summary),
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                'Active Stocks',
                summary.activeStocks.toString(),
                Icons.check_circle,
                Colors.green,
                theme,
                colorScheme,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(
                'Total Investment',
                currencyFormatter.format(summary.totalInvestment),
                Icons.account_balance_wallet,
                colorScheme.primary,
                theme,
                colorScheme,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatCard(
    String title,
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
            child: Icon(icon, color: iconColor, size: 20),
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: colorScheme.onSurface,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurface.withValues(alpha: 0.7),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusFilter(ThemeData theme, ColorScheme colorScheme) {
    final statuses = [
      {'value': 'all', 'label': 'All'},
      {'value': 'active', 'label': 'Active'},
      {'value': 'closed', 'label': 'Closed'},
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        spacing: 12,
        children: statuses.map((status) {
          final isSelected = _selectedStatus == status['value'];
          return FilterChip(
            label: Text(
              status['label'] as String,
              style: TextStyle(
                color: isSelected
                    ? colorScheme.onPrimary
                    : colorScheme.onSurface,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
            selected: isSelected,
            onSelected: (_) => _changeStatus(status['value'] as String),
            backgroundColor: colorScheme.surfaceContainerHighest,
            selectedColor: colorScheme.primary,
            checkmarkColor: colorScheme.onPrimary,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: BorderSide(
                color: isSelected
                    ? colorScheme.primary
                    : colorScheme.outline.withValues(alpha: 0.2),
                width: isSelected ? 2 : 1,
              ),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            elevation: isSelected ? 2 : 0,
            shadowColor: colorScheme.primary.withValues(alpha: 0.3),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildStockCard(StockModel stock, ThemeData theme, ColorScheme colorScheme) {
    return Dismissible(
      key: Key(stock.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: Colors.blue,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(Icons.bookmark_add, color: Colors.white),
      ),
      onDismissed: (direction) {
        _addToWatchlist(stock);
      },
      child: StockCard(
        stock: stock,
        priceHistory: _getPriceHistoryForStock(stock),
        onAddToWatchlist: () => _addToWatchlist(stock),
      ),
    );
  }

  Widget _buildFilterLoadingState(ColorScheme colorScheme) {
    return Container(
      padding: const EdgeInsets.all(48),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            LoadingAnimationWidget.staggeredDotsWave(
              color: colorScheme.primary,
              size: 50,
            ),
            const SizedBox(height: 20),
            Text(
              'Loading stocks...',
              style: TextStyle(
                color: colorScheme.onSurface.withValues(alpha: 0.7),
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(ThemeData theme, ColorScheme colorScheme) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.trending_up_outlined,
              size: 80,
              color: colorScheme.onSurface.withValues(alpha: 0.3),
            ),
            const SizedBox(height: 16),
            Text(
              'No Stocks Found',
              style: theme.textTheme.titleLarge?.copyWith(
                color: colorScheme.onSurface.withValues(alpha: 0.7),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Add your first stock to start tracking your portfolio',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurface.withValues(alpha: 0.5),
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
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
              'Something went wrong',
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
            CommonAppButton(
              type: CommonButtonType.primary,
              text: 'Retry',
              onPressed: _refreshData,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSkeletonLoader(ColorScheme colorScheme) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        spacing: 20,
        children: [
          _buildSummarySkeletonLoader(colorScheme),
          _buildSkeletonCard(colorScheme, height: 40),
          ...List.generate(3, (index) => _buildSkeletonCard(colorScheme)),
        ],
      ),
    );
  }

  Widget _buildSummarySkeletonLoader(ColorScheme colorScheme) {
    return Column(
      spacing: 12,
      children: [
        _buildSkeletonCard(colorScheme, height: 140),
        Row(
          spacing: 12,
          children: [
            Expanded(child: _buildSkeletonCard(colorScheme, height: 100)),
            Expanded(child: _buildSkeletonCard(colorScheme, height: 100)),
          ],
        ),
      ],
    );
  }

  Widget _buildSkeletonCard(ColorScheme colorScheme, {double height = 150}) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Center(
        child: LoadingAnimationWidget.staggeredDotsWave(
          color: colorScheme.primary.withValues(alpha: 0.5),
          size: 32,
        ),
      ),
    );
  }

}

