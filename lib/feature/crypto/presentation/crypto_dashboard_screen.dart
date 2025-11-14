import 'package:flutter/material.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import '../../../core/utils/currency_formatter.dart';
import '../data/services/crypto_api_service.dart';
import '../domain/models/crypto_model.dart';
import '../domain/models/crypto_summary_model.dart';
import 'create_crypto_screen.dart';
import 'crypto_details_screen.dart';
import 'widgets/crypto_card.dart';
import 'widgets/summary_card.dart';
import '../../../shared/widgets/custom_buttons.dart';

class CryptoDashboardScreen extends StatefulWidget {
  const CryptoDashboardScreen({super.key});
  @override
  State<CryptoDashboardScreen> createState() => _CryptoDashboardScreenState();
}

class _CryptoDashboardScreenState extends State<CryptoDashboardScreen>
    with AutomaticKeepAliveClientMixin, SingleTickerProviderStateMixin {
  final CryptoApiService _cryptoApiService = CryptoApiService();
  final ScrollController _scrollController = ScrollController();
  bool _isRefreshingPrices = false;

  CryptoSummaryModel? _summary;
  List<CryptoModel> _cryptoList = [];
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
        _loadMoreCryptos();
      }
    }
  }

  Future<void> _loadInitialData() async {
    setState(() {
      _isLoadingSummary = true;
      _isLoadingList = true;
      _error = null;
    });

    await Future.wait([_loadSummary(), _loadCryptoList(refresh: true)]);

    _animationController.forward();
  }

  Future<void> _loadSummary() async {
    try {
      final summary = await _cryptoApiService.getCryptoSummary();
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

  Future<void> _loadCryptoList({bool refresh = false}) async {
    if (refresh) {
      setState(() {
        _cryptoList.clear();
        _hasMore = true;
      });
    }

    try {
      final cryptos = await _cryptoApiService.getPortfolio();
      
      final filteredCryptos = _selectedStatus == 'all'
          ? cryptos
          : cryptos.where((c) => c.status == _selectedStatus).toList();

      if (mounted) {
        setState(() {
          _cryptoList = filteredCryptos;
          _hasMore = false;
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

  Future<void> _loadMoreCryptos() async {
    if (_isLoadingMore || !_hasMore) return;
  }

  Future<void> _refreshData() async {
    await _loadInitialData();
  }

  Future<void> _refreshPrices() async {
    setState(() {
      _isRefreshingPrices = true;
    });

    try {
      await _cryptoApiService.updateCryptoPrices();
      await _loadInitialData();
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Prices updated successfully'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to update prices: ${e.toString()}'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isRefreshingPrices = false;
        });
      }
    }
  }

  void _changeStatus(String status) async {
    setState(() {
      _selectedStatus = status;
      _isFilterChanging = true;
    });
    await _loadCryptoList(refresh: true);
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
          'Cryptocurrency Portfolio',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          IconButton(
            onPressed: _isRefreshingPrices ? null : _refreshPrices,
            icon: _isRefreshingPrices
                ? SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: colorScheme.primary,
                    ),
                  )
                : const Icon(Icons.price_change_rounded),
            tooltip: 'Refresh Prices',
          ),
          IconButton(
            onPressed: _refreshData,
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Refresh Data',
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refreshData,
        child: _isLoadingList && _cryptoList.isEmpty
            ? _buildSkeletonLoader(colorScheme)
            : _buildContent(theme, colorScheme),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const CreateCryptoScreen()),
          );
          if (result == true) {
            _refreshData();
          }
        },
        icon: const Icon(Icons.add),
        label: const Text('Add Crypto'),
      ),
    );
  }

  Widget _buildContent(ThemeData theme, ColorScheme colorScheme) {
    if (_error != null && _cryptoList.isEmpty) {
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
          else if (_cryptoList.isEmpty)
            _buildEmptyState(theme, colorScheme)
          else
            ..._cryptoList.asMap().entries.map((entry) {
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
                child: _buildCryptoCard(entry.value, theme, colorScheme),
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
                'Active Cryptos',
                summary.activeCryptos.toString(),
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

  Widget _buildCryptoCard(CryptoModel crypto, ThemeData theme, ColorScheme colorScheme) {
    return CryptoCard(
      crypto: crypto,
      onTap: () async {
        final result = await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => CryptoDetailsScreen(cryptoId: crypto.id),
          ),
        );
        // Refresh the list if a crypto was deleted
        if (result == true) {
          _refreshData();
        }
      },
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
              'Loading cryptocurrencies...',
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
              Icons.currency_bitcoin_outlined,
              size: 80,
              color: colorScheme.onSurface.withValues(alpha: 0.3),
            ),
            const SizedBox(height: 16),
            Text(
              'No Cryptocurrencies Found',
              style: theme.textTheme.titleLarge?.copyWith(
                color: colorScheme.onSurface.withValues(alpha: 0.7),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Add your first cryptocurrency to start tracking your portfolio',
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

