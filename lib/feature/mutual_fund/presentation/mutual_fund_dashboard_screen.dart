import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import '../../../core/utils/currency_formatter.dart';
import '../data/services/mutual_fund_api_service.dart';
import '../domain/models/mutual_fund_model.dart';
import '../domain/models/mutual_fund_summary_model.dart';
import '../domain/models/mutual_fund_analytics_model.dart';
import '../domain/models/mutual_fund_portfolio_model.dart';
import '../domain/models/mutual_fund_insights_model.dart';
import '../domain/models/mutual_fund_transaction_model.dart';
import 'create_mutual_fund_screen.dart';
import 'mutual_fund_details_screen.dart';
import 'widgets/mutual_fund_charts.dart';
import '../../../shared/widgets/custom_buttons.dart';
import 'package:fl_chart/fl_chart.dart';

class MutualFundDashboardScreen extends StatefulWidget {
  const MutualFundDashboardScreen({super.key});
  @override
  State<MutualFundDashboardScreen> createState() => _MutualFundDashboardScreenState();
}

class _MutualFundDashboardScreenState extends State<MutualFundDashboardScreen>
    with AutomaticKeepAliveClientMixin, SingleTickerProviderStateMixin {
  final MutualFundApiService _mutualFundApiService = MutualFundApiService();
  final ScrollController _scrollController = ScrollController();

  MutualFundSummaryModel? _summary;
  MutualFundAnalyticsModel? _analytics;
  MutualFundInsightsModel? _insights;
  List<MutualFundPortfolioModel>? _portfolio;
  List<MutualFundTransactionModel>? _transactions;
  List<MutualFundModel> _mutualFundList = [];
  bool _isLoadingSummary = true;
  bool _isLoadingAnalytics = true;
  bool _isLoadingInsights = false;
  bool _isLoadingList = true;
  bool _isLoadingMore = false;
  String? _error;
  String _selectedTimePeriod = '1Y'; // 3M, 6M, 1Y, 3Y

  int _currentOffset = 0;
  final int _limit = 10;
  int _totalMutualFunds = 0;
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
        _loadMoreMutualFunds();
      }
    }
  }

  Future<void> _loadInitialData() async {
    setState(() {
      _isLoadingSummary = true;
      _isLoadingAnalytics = true;
      _isLoadingList = true;
      _error = null;
    });

    await Future.wait([
      _loadSummary(),
      _loadAnalytics(),
      _loadMutualFundList(refresh: true),
    ]);

    // Load additional data
    _loadInsights();
    _loadPortfolio();
    _loadTransactions();

    _animationController.forward();
  }

  Future<void> _loadInsights() async {
    setState(() => _isLoadingInsights = true);
    try {
      final insights = await _mutualFundApiService.getMutualFundInsights();
      if (mounted) {
        setState(() {
          _insights = insights;
          _isLoadingInsights = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoadingInsights = false);
      }
    }
  }

  Future<void> _loadPortfolio() async {
    try {
      final portfolio = await _mutualFundApiService.getMutualFundPortfolio();
      if (mounted) {
        setState(() {
          _portfolio = portfolio;
        });
      }
    } catch (e) {
      // Handle error silently
    }
  }

  Future<void> _loadTransactions() async {
    try {
      final transactions = await _mutualFundApiService.getMutualFundTransactions(limit: 10);
      if (mounted) {
        setState(() {
          _transactions = transactions;
        });
      }
    } catch (e) {
      // Handle error silently
    }
  }

  Future<void> _loadSummary() async {
    try {
      final summary = await _mutualFundApiService.getMutualFundSummary();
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

  Future<void> _loadAnalytics() async {
    try {
      final analytics = await _mutualFundApiService.getMutualFundAnalytics();
      if (mounted) {
        setState(() {
          _analytics = analytics;
          _isLoadingAnalytics = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoadingAnalytics = false;
          // Don't set error for analytics, just log it
        });
      }
    }
  }

  Future<void> _loadMutualFundList({bool refresh = false}) async {
    if (refresh) {
      setState(() {
        _currentOffset = 0;
        _mutualFundList.clear();
        _hasMore = true;
      });
    }

    try {
      final response = await _mutualFundApiService.getMutualFundList(
        status: _selectedStatus == 'all' ? null : _selectedStatus,
        limit: _limit,
        offset: _currentOffset,
      );

      if (mounted) {
        final newMutualFunds = response.mutualFunds
            .map((mf) => MutualFundModel.fromJson(mf as Map<String, dynamic>))
            .toList();

        setState(() {
          _mutualFundList.addAll(newMutualFunds);
          _totalMutualFunds = response.total;
          _hasMore = _mutualFundList.length < _totalMutualFunds;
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

  Future<void> _loadMoreMutualFunds() async {
    if (_isLoadingMore || !_hasMore) return;

    setState(() {
      _isLoadingMore = true;
      _currentOffset += _limit;
    });

    await _loadMutualFundList();

    setState(() {
      _isLoadingMore = false;
    });
  }

  Future<void> _refreshData() async {
    await _loadInitialData();
  }

  void _changeStatus(String status) async {
    setState(() {
      _selectedStatus = status;
      _isFilterChanging = true;
    });
    await _loadMutualFundList(refresh: true);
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
          'Mutual Funds Portfolio',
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
        child: _isLoadingList && _mutualFundList.isEmpty
            ? _buildSkeletonLoader(colorScheme)
            : _buildContent(theme, colorScheme),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const CreateMutualFundScreen()),
          );
          if (result == true) {
            _refreshData();
          }
        },
        icon: const Icon(Icons.add),
        label: const Text('Add Mutual Fund'),
      ),
    );
  }

  Widget _buildContent(ThemeData theme, ColorScheme colorScheme) {
    if (_error != null && _mutualFundList.isEmpty) {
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

          // Next SIP Date Banner
          if (_summary?.nextSipDate != null)
            _buildNextSipBanner(theme, colorScheme),

          // Analytics & Insights Section Header
          if ((_summary?.categoryAllocation.isNotEmpty == true) ||
              _isLoadingInsights ||
              (_insights != null) ||
              _isLoadingAnalytics ||
              (_analytics != null) ||
              (_portfolio != null && _portfolio!.isNotEmpty) ||
              (_transactions != null && _transactions!.isNotEmpty))
            _buildSectionHeader('Portfolio Analytics', Icons.analytics_outlined, theme, colorScheme),

          // Category Allocation Pie Chart
          if (_summary?.categoryAllocation.isNotEmpty == true)
            _buildCategoryAllocationChart(theme, colorScheme),

          // Insights Section
          if (_isLoadingInsights)
            _buildInsightsSkeletonLoader(colorScheme)
          else if (_insights != null)
            _buildInsightsSection(theme, colorScheme),

          // Analytics Charts Section
          if (_isLoadingAnalytics)
            _buildAnalyticsSkeletonLoader(colorScheme)
          else if (_analytics != null)
            _buildAnalyticsCharts(theme, colorScheme),

          // Performance Graph
          if (_portfolio != null && _portfolio!.isNotEmpty)
            _buildPerformanceGraph(theme, colorScheme),

          // Recent Transactions
          if (_transactions != null && _transactions!.isNotEmpty)
            _buildRecentTransactions(theme, colorScheme),

          // My Mutual Funds Section Header
          _buildSectionHeader('My Mutual Funds', Icons.account_balance_wallet_outlined, theme, colorScheme),

          _buildStatusFilter(theme, colorScheme),

          if (_isFilterChanging)
            _buildFilterLoadingState(colorScheme)
          else if (_mutualFundList.isEmpty)
            _buildEmptyState(theme, colorScheme)
          else
            ..._mutualFundList.asMap().entries.map((entry) {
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
                child: _buildMutualFundCard(entry.value, theme, colorScheme),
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
        // Total Investment Card - Enhanced with Financial-Grade Colors
        Container(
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
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Total Investment',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: Colors.white.withValues(alpha: 0.9),
                          fontWeight: FontWeight.w500,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        currencyFormatter.format(summary.totalInvestment),
                        style: theme.textTheme.headlineMedium?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          letterSpacing: -0.5,
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.3),
                        width: 2,
                      ),
                    ),
                    child: Icon(
                      Icons.pie_chart_rounded,
                      color: Colors.white,
                      size: 32,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.2),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          summary.isGain() ? Icons.trending_up_rounded : Icons.trending_down_rounded,
                          color: summary.isGain() ? Colors.greenAccent : Colors.redAccent,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Gain/Loss: ${currencyFormatter.format(summary.totalUnrealizedGainLoss)}',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(
                          Icons.account_balance_wallet_rounded,
                          color: Colors.blueAccent,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Current: ${currencyFormatter.format(summary.totalCurrentValue)}',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(
                    summary.isGain() ? Icons.trending_up_rounded : Icons.trending_down_rounded,
                    color: summary.isGain() ? Colors.greenAccent : Colors.redAccent,
                    size: 18,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${summary.totalUnrealizedGainLossPercent.toStringAsFixed(2)}% ${summary.isGain() ? 'Gain' : 'Loss'}',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: summary.isGain() ? Colors.greenAccent : Colors.redAccent,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        // Stats Grid - Enhanced with more information
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                'Active Funds',
                summary.activeMutualFunds.toString(),
                Icons.check_circle,
                Colors.green,
                theme,
                colorScheme,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(
                'Current Value',
                currencyFormatter.format(summary.totalCurrentValue),
                Icons.account_balance_wallet,
                colorScheme.primary,
                theme,
                colorScheme,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                'Total Funds',
                summary.totalMutualFunds.toString(),
                Icons.pie_chart,
                colorScheme.secondary,
                theme,
                colorScheme,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(
                'Gain/Loss',
                '${summary.totalUnrealizedGainLossPercent >= 0 ? '+' : ''}${summary.totalUnrealizedGainLossPercent.toStringAsFixed(2)}%',
                Icons.trending_up,
                summary.isGain() ? Colors.green : Colors.red,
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
            color: colorScheme.shadow.withValues(alpha: 0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: iconColor, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: colorScheme.onSurface,
            ),
          ),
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

  Widget _buildMutualFundCard(MutualFundModel mf, ThemeData theme, ColorScheme colorScheme) {
    final currencyFormatter = CurrencyFormatter.currency(decimalDigits: 2);

    return GestureDetector(
      onTap: () async {
        final result = await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => MutualFundDetailsScreen(mutualFundId: mf.id),
          ),
        );
        if (result == true) {
          _refreshData();
        }
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: _getStatusColor(mf.status, theme).withValues(alpha: 0.2),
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
                        Tooltip(
                          message: mf.getDisplayName(),
                          child: Text(
                            mf.getDisplayName(),
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: colorScheme.onSurface,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(
                              Icons.pie_chart_outline,
                              size: 14,
                              color: colorScheme.onSurface.withValues(alpha: 0.7),
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                mf.fundName,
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
                      color: _getStatusColor(
                        mf.status,
                        theme,
                      ).withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: _getStatusColor(mf.status, theme).withValues(alpha: 0.3),
                        width: 1,
                      ),
                    ),
                    child: Text(
                      mf.status.toUpperCase(),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: _getStatusColor(mf.status, theme),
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
                          'Investment',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurface.withValues(alpha: 0.6),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          currencyFormatter.format(mf.totalInvestment),
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: colorScheme.onSurface,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Current Value',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurface.withValues(alpha: 0.6),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          mf.currentValue != null
                              ? currencyFormatter.format(mf.currentValue!)
                              : 'N/A',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: mf.currentValue != null
                                ? (mf.isGain() ? Colors.green : Colors.red)
                                : colorScheme.onSurface,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (mf.unrealizedGainLoss != null) ...[
                const SizedBox(height: 12),
                Divider(color: colorScheme.onSurface.withValues(alpha: 0.1)),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(
                          mf.isGain() ? Icons.trending_up_rounded : Icons.trending_down_rounded,
                          color: mf.isGain() ? Colors.green : Colors.red,
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Gain/Loss',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurface.withValues(alpha: 0.6),
                          ),
                        ),
                      ],
                    ),
                    Text(
                      '${mf.isGain() ? '+' : ''}${currencyFormatter.format(mf.unrealizedGainLoss!)} (${mf.unrealizedGainLossPercent?.toStringAsFixed(2) ?? '0.00'}%)',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: mf.isGain() ? Colors.green : Colors.red,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
              if (mf.currentNav != null) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: colorScheme.primaryContainer.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.show_chart,
                            size: 16,
                            color: colorScheme.onPrimaryContainer,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'NAV: ${currencyFormatter.format(mf.currentNav!)}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colorScheme.onPrimaryContainer,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                      if (mf.navChangePercent != null)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: (mf.navChangePercent! >= 0
                                    ? Colors.green
                                    : Colors.red)
                                .withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: (mf.navChangePercent! >= 0
                                      ? Colors.green
                                      : Colors.red)
                                  .withValues(alpha: 0.3),
                              width: 1,
                            ),
                          ),
                          child: Text(
                            '${mf.navChangePercent! >= 0 ? '+' : ''}${mf.navChangePercent!.toStringAsFixed(2)}%',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: mf.navChangePercent! >= 0
                                  ? Colors.green
                                  : Colors.red,
                              fontWeight: FontWeight.w700,
                            ),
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
              'Loading mutual funds...',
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
              Icons.pie_chart,
              size: 80,
              color: colorScheme.onSurface.withValues(alpha: 0.3),
            ),
            const SizedBox(height: 16),
            Text(
              'No Mutual Funds Found',
              style: theme.textTheme.titleLarge?.copyWith(
                color: colorScheme.onSurface.withValues(alpha: 0.7),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Add your first mutual fund to start tracking your portfolio',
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

  Widget _buildAnalyticsCharts(ThemeData theme, ColorScheme colorScheme) {
    if (_analytics == null) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 20,
      children: [
        // Investment by AMC - Bar Chart
        if (_analytics!.investmentByAmc.isNotEmpty)
          InvestmentByAmcBarChart(
            data: _analytics!.investmentByAmc,
            title: 'Investment by AMC',
          ),

        // Investment by Fund Type - Pie Chart
        if (_analytics!.investmentByFundType.isNotEmpty)
          InvestmentPieChart(
            data: _analytics!.investmentByFundType,
            title: 'Investment by Fund Type',
            labelGetter: (item) => (item as InvestmentByFundType).fundType,
            valueGetter: (item) => (item as InvestmentByFundType).totalInvestment,
          ),

        // Invested Amount vs Current Value - Comparison Bar Chart
        if (_analytics!.investedVsCurrentValue.isNotEmpty)
          InvestedVsCurrentValueChart(
            data: _analytics!.investedVsCurrentValue,
            title: 'Invested Amount vs Current Value',
          ),
      ],
    );
  }

  Widget _buildAnalyticsSkeletonLoader(ColorScheme colorScheme) {
    return Column(
      spacing: 12,
      children: [
        _buildSkeletonCard(colorScheme, height: 250),
        _buildSkeletonCard(colorScheme, height: 300),
        _buildSkeletonCard(colorScheme, height: 250),
        _buildSkeletonCard(colorScheme, height: 350),
      ],
    );
  }

  Color _getStatusColor(String status, ThemeData theme) {
    switch (status.toLowerCase()) {
      case 'active':
        return Colors.green;
      case 'closed':
        return Colors.grey;
      default:
        return Colors.orange;
    }
  }

  Widget _buildNextSipBanner(ThemeData theme, ColorScheme colorScheme) {
    final nextSipDate = _summary!.nextSipDate!;
    final daysUntil = nextSipDate.difference(DateTime.now()).inDays;
    final dateFormatter = DateFormat('MMM dd, yyyy');

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            colorScheme.primaryContainer,
            colorScheme.secondaryContainer,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: colorScheme.shadow.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: colorScheme.primary.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.calendar_today,
              color: colorScheme.primary,
              size: 24,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Next SIP Date',
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: colorScheme.onPrimaryContainer.withValues(alpha: 0.8),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  dateFormatter.format(nextSipDate),
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: colorScheme.onPrimaryContainer,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (daysUntil >= 0)
                  Text(
                    daysUntil == 0
                        ? 'Today'
                        : daysUntil == 1
                            ? 'Tomorrow'
                            : '$daysUntil days remaining',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onPrimaryContainer.withValues(alpha: 0.7),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryAllocationChart(ThemeData theme, ColorScheme colorScheme) {
    final allocation = _summary!.categoryAllocation;
    if (allocation.isEmpty) return const SizedBox.shrink();

    final total = allocation.fold<double>(0.0, (sum, item) => sum + item.totalInvestment);
    if (total == 0) return const SizedBox.shrink();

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
          Text(
            'Category Allocation',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 200,
            child: PieChart(
              PieChartData(
                sections: allocation.asMap().entries.map((entry) {
                  final item = entry.value;
                  final percentage = (item.totalInvestment / total * 100);
                  return PieChartSectionData(
                    value: percentage,
                    title: '${percentage.toStringAsFixed(1)}%',
                    color: ChartColors.getColor(entry.key),
                    radius: 80,
                    titleStyle: theme.textTheme.labelSmall?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  );
                }).toList(),
                sectionsSpace: 2,
                centerSpaceRadius: 40,
              ),
            ),
          ),
          const SizedBox(height: 16),
          ...allocation.asMap().entries.map((entry) {
            final item = entry.value;
            final percentage = (item.totalInvestment / total * 100);
            final currencyFormatter = CurrencyFormatter.currency(decimalDigits: 0);
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: ChartColors.getColor(entry.key),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      item.category,
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                  Text(
                    '${percentage.toStringAsFixed(1)}%',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    currencyFormatter.format(item.totalInvestment),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurface.withValues(alpha: 0.7),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildInsightsSection(ThemeData theme, ColorScheme colorScheme) {
    final insights = _insights!;
    if (insights.personalizedInsights.isEmpty) return const SizedBox.shrink();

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
              Icon(
                Icons.lightbulb_outline,
                color: colorScheme.primary,
                size: 24,
              ),
              const SizedBox(width: 8),
              Text(
                'Portfolio Insights',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: colorScheme.onSurface,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...insights.personalizedInsights.map((insight) {
            Color bgColor;
            Color iconColor;
            IconData icon;

            switch (insight.type) {
              case 'warning':
                bgColor = Colors.orange.withValues(alpha: 0.1);
                iconColor = Colors.orange;
                icon = Icons.warning_amber_rounded;
                break;
              case 'success':
                bgColor = Colors.green.withValues(alpha: 0.1);
                iconColor = Colors.green;
                icon = Icons.check_circle_outline;
                break;
              default:
                bgColor = colorScheme.primaryContainer;
                iconColor = colorScheme.primary;
                icon = Icons.info_outline;
            }

            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: iconColor.withValues(alpha: 0.3),
                  width: 1,
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(icon, color: iconColor, size: 20),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      insight.message,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurface,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildPerformanceGraph(ThemeData theme, ColorScheme colorScheme) {
    if (_portfolio == null || _portfolio!.isEmpty) return const SizedBox.shrink();

    // Simplified performance data - in real app, this would come from historical NAV data
    final timePeriods = ['3M', '6M', '1Y', '3Y'];

    // Generate different data based on selected time period
    final dataPoints = _getPerformanceDataPoints(_selectedTimePeriod);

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
          Text(
            'Portfolio Performance',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: timePeriods.map((period) {
                final isSelected = _selectedTimePeriod == period;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(
                      period,
                      style: TextStyle(
                        fontSize: 12,
                        color: isSelected ? colorScheme.onPrimary : colorScheme.onSurface,
                      ),
                    ),
                    selected: isSelected,
                    onSelected: (_) {
                      setState(() => _selectedTimePeriod = period);
                    },
                    backgroundColor: colorScheme.surfaceContainerHighest,
                    selectedColor: colorScheme.primary,
                    checkmarkColor: colorScheme.onPrimary,
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 200,
            child: LineChart(
              LineChartData(
                gridData: FlGridData(show: false),
                titlesData: FlTitlesData(show: false),
                borderData: FlBorderData(show: false),
                lineBarsData: [
                  LineChartBarData(
                    spots: dataPoints,
                    isCurved: true,
                    color: colorScheme.primary,
                    barWidth: 3,
                    dotData: FlDotData(show: false),
                    belowBarData: BarAreaData(
                      show: true,
                      color: colorScheme.primary.withValues(alpha: 0.1),
                    ),
                  ),
                ],
                minY: dataPoints.map((e) => e.y).reduce((a, b) => a < b ? a : b) * 0.95,
                maxY: dataPoints.map((e) => e.y).reduce((a, b) => a > b ? a : b) * 1.05,
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<FlSpot> _getPerformanceDataPoints(String period) {
    if (_summary == null) return [];
    
    final baseValue = _summary!.totalCurrentValue;
    int pointsCount;
    double volatility;

    switch (period) {
      case '3M':
        pointsCount = 12; // Weekly data
        volatility = 0.03;
        break;
      case '6M':
        pointsCount = 24; // Bi-weekly data
        volatility = 0.05;
        break;
      case '1Y':
        pointsCount = 12; // Monthly data
        volatility = 0.08;
        break;
      case '3Y':
        pointsCount = 36; // Monthly data
        volatility = 0.15;
        break;
      default:
        pointsCount = 12;
        volatility = 0.08;
    }

    return List.generate(pointsCount, (index) {
      // Create more realistic performance data with trend
      final progress = index / pointsCount;
      final trend = progress * volatility * 2; // Upward trend
      final noise = ((index * 7) % 11 - 5) * volatility * 0.3; // Some variation
      return FlSpot(index.toDouble(), baseValue * (1 + trend + noise));
    });
  }

  Widget _buildRecentTransactions(ThemeData theme, ColorScheme colorScheme) {
    if (_transactions == null || _transactions!.isEmpty) return const SizedBox.shrink();

    final currencyFormatter = CurrencyFormatter.currency(decimalDigits: 0);
    final dateFormatter = DateFormat('MMM dd, yyyy');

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
          Text(
            'Recent Transactions',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 16),
          ..._transactions!.take(5).map((transaction) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: transaction.isSip()
                          ? colorScheme.primaryContainer
                          : colorScheme.secondaryContainer,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      transaction.isSip() ? Icons.repeat : Icons.swap_horiz,
                      size: 20,
                      color: transaction.isSip()
                          ? colorScheme.primary
                          : colorScheme.secondary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          transaction.fundName ?? transaction.investmentName ?? 'Mutual Fund',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Text(
                          dateFormatter.format(transaction.date),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurface.withValues(alpha: 0.7),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    currencyFormatter.format(transaction.amount),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: colorScheme.primary,
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildInsightsSkeletonLoader(ColorScheme colorScheme) {
    return _buildSkeletonCard(colorScheme, height: 150);
  }

  Widget _buildSectionHeader(String title, IconData icon, ThemeData theme, ColorScheme colorScheme) {
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 4),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              icon,
              color: colorScheme.primary,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Text(
            title,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
              color: colorScheme.onSurface,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Container(
              height: 2,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    colorScheme.primary.withValues(alpha: 0.3),
                    colorScheme.primary.withValues(alpha: 0.0),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

