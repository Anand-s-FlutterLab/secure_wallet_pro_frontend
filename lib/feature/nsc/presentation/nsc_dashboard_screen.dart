import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import '../../../core/utils/currency_formatter.dart';
import '../data/services/nsc_api_service.dart';
import '../domain/models/nsc_model.dart';
import '../domain/models/nsc_summary_model.dart';
import 'create_nsc_screen.dart';
import 'nsc_details_screen.dart';
import 'widgets/nsc_maturity_timeline.dart';
import '../../../shared/widgets/custom_buttons.dart';

class NSCDashboardScreen extends StatefulWidget {
  const NSCDashboardScreen({super.key});
  @override
  State<NSCDashboardScreen> createState() => _NSCDashboardScreenState();
}

class _NSCDashboardScreenState extends State<NSCDashboardScreen>
    with AutomaticKeepAliveClientMixin, SingleTickerProviderStateMixin {
  final NSCApiService _nscApiService = NSCApiService();
  final ScrollController _scrollController = ScrollController();

  NSCSummaryModel? _summary;
  List<NSCModel> _nscList = [];
  bool _isLoadingSummary = true;
  bool _isLoadingList = true;
  bool _isLoadingMore = false;
  String? _error;

  int _currentOffset = 0;
  final int _limit = 10;
  int _totalNSCs = 0;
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
        _loadMoreNSCs();
      }
    }
  }

  Future<void> _loadInitialData() async {
    setState(() {
      _isLoadingSummary = true;
      _isLoadingList = true;
      _error = null;
    });

    await Future.wait([_loadSummary(), _loadNSCList(refresh: true)]);

    _animationController.forward();
  }

  Future<void> _loadSummary() async {
    try {
      final summary = await _nscApiService.getNSCSummary();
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

  Future<void> _loadNSCList({bool refresh = false}) async {
    if (refresh) {
      setState(() {
        _currentOffset = 0;
        _nscList.clear();
        _hasMore = true;
      });
    }

    try {
      final response = await _nscApiService.getNSCList(
        status: _selectedStatus == 'all' ? null : _selectedStatus,
        limit: _limit,
        offset: _currentOffset,
      );

      if (mounted) {
        final newNSCs = response.nscInvestments
            .map((nsc) => NSCModel.fromJson(nsc as Map<String, dynamic>))
            .toList();

        setState(() {
          _nscList.addAll(newNSCs);
          _totalNSCs = response.total;
          _hasMore = _nscList.length < _totalNSCs;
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

  Future<void> _loadMoreNSCs() async {
    if (_isLoadingMore || !_hasMore) return;

    setState(() {
      _isLoadingMore = true;
      _currentOffset += _limit;
    });

    await _loadNSCList();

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
    await _loadNSCList(refresh: true);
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
          'National Savings Certificates',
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
        child: _isLoadingList && _nscList.isEmpty
            ? _buildSkeletonLoader(colorScheme)
            : _buildContent(theme, colorScheme),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const CreateNSCScreen()),
          );
          if (result == true) {
            _refreshData();
          }
        },
        icon: const Icon(Icons.add),
        label: const Text('Create NSC'),
      ),
    );
  }

  Widget _buildContent(ThemeData theme, ColorScheme colorScheme) {
    if (_error != null && _nscList.isEmpty) {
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

          // Maturity Timeline
          if (!_isLoadingList && _nscList.isNotEmpty)
            NSCMaturityTimeline(
              nscs: _nscList,
              colorScheme: colorScheme,
            ),

          _buildStatusFilter(theme, colorScheme),

          if (_isFilterChanging)
            _buildFilterLoadingState(colorScheme)
          else if (_nscList.isEmpty)
            _buildEmptyState(theme, colorScheme)
          else
            ..._nscList.asMap().entries.map((entry) {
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
                child: _buildNSCCard(entry.value, theme, colorScheme),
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
                        currencyFormatter.format(summary.totalActiveAmount),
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
                      Icons.verified_rounded,
                      color: Colors.white,
                      size: 32,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: Container(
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
                          Icon(Icons.trending_up_rounded, color: Colors.greenAccent, size: 20),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              'Returns: ${currencyFormatter.format(summary.expectedReturns)}',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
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
                        Icon(Icons.percent, color: Colors.blueAccent, size: 20),
                        const SizedBox(width: 8),
                        Text(
                          '${summary.averageInterestRate.toStringAsFixed(2)}%',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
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
                'Active NSCs',
                summary.activeNSCs.toString(),
                Icons.check_circle,
                Colors.green,
                theme,
                colorScheme,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(
                'Avg Rate',
                '${summary.averageInterestRate.toStringAsFixed(2)}%',
                Icons.percent,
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
                'Total NSCs',
                summary.totalNSCs.toString(),
                Icons.account_balance_wallet,
                colorScheme.secondary,
                theme,
                colorScheme,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(
                'Maturity Value',
                currencyFormatter.format(summary.totalExpectedMaturity),
                Icons.trending_up,
                Colors.blue,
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
      {'value': 'matured', 'label': 'Matured'},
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

  Widget _buildNSCCard(NSCModel nsc, ThemeData theme, ColorScheme colorScheme) {
    final currencyFormatter = CurrencyFormatter.currency(decimalDigits: 0);
    final dateFormatter = DateFormat('dd MMM yyyy');
    final daysToMaturity = nsc.getDaysToMaturity();

    return GestureDetector(
      onTap: () async {
        final result = await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => NSCDetailsScreen(nscId: nsc.id),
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
            color: _getStatusColor(nsc.status, theme).withValues(alpha: 0.2),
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
                          nsc.investmentName,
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
                              Icons.local_post_office,
                              size: 14,
                              color: colorScheme.onSurface.withValues(alpha: 0.7),
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                nsc.postOfficeName,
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
                        nsc.status,
                        theme,
                      ).withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: _getStatusColor(nsc.status, theme).withValues(alpha: 0.3),
                        width: 1,
                      ),
                    ),
                    child: Text(
                      nsc.status.toUpperCase(),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: _getStatusColor(nsc.status, theme),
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
                          'Principal',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurface.withValues(alpha: 0.6),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          currencyFormatter.format(nsc.principalAmount),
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
                          'Interest Rate',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurface.withValues(alpha: 0.6),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${nsc.interestRate}% p.a.',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: colorScheme.primary,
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
                          'Maturity',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurface.withValues(alpha: 0.6),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          currencyFormatter.format(nsc.maturityAmount),
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: Colors.green,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Divider(color: colorScheme.onSurface.withValues(alpha: 0.1)),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Maturity Date',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurface.withValues(alpha: 0.6),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          dateFormatter.format(nsc.maturityDate),
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Enhanced Maturity Indicator Badge
                  if (daysToMaturity > 0 && nsc.status == 'active')
                    _buildMaturityBadge(daysToMaturity, theme, colorScheme),
                ],
              ),
              if (nsc.status == 'active') ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: colorScheme.primaryContainer.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.info_outline,
                        size: 16,
                        color: colorScheme.onPrimaryContainer,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Expected Returns: ${currencyFormatter.format(nsc.getExpectedReturns())}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onPrimaryContainer,
                            fontWeight: FontWeight.w500,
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

  Widget _buildMaturityBadge(int daysToMaturity, ThemeData theme, ColorScheme colorScheme) {
    Color badgeColor;
    IconData icon;
    String text;

    if (daysToMaturity <= 7) {
      badgeColor = Colors.red;
      icon = Icons.warning_rounded;
      text = '$daysToMaturity days';
    } else if (daysToMaturity <= 30) {
      badgeColor = Colors.orange;
      icon = Icons.schedule;
      text = '$daysToMaturity days';
    } else if (daysToMaturity <= 90) {
      badgeColor = colorScheme.tertiary;
      icon = Icons.calendar_today;
      text = '$daysToMaturity days';
    } else {
      badgeColor = colorScheme.secondary;
      icon = Icons.event;
      text = '$daysToMaturity days';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: badgeColor.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: badgeColor.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: badgeColor),
          const SizedBox(width: 6),
          Text(
            text,
            style: theme.textTheme.bodySmall?.copyWith(
              color: badgeColor,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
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
              'Loading NSCs...',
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
              Icons.verified_outlined,
              size: 80,
              color: colorScheme.onSurface.withValues(alpha: 0.3),
            ),
            const SizedBox(height: 16),
            Text(
              'No NSCs Found',
              style: theme.textTheme.titleLarge?.copyWith(
                color: colorScheme.onSurface.withValues(alpha: 0.7),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Create your first National Savings Certificate to get started',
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

  Color _getStatusColor(String status, ThemeData theme) {
    switch (status.toLowerCase()) {
      case 'active':
        return Colors.greenAccent;
      case 'matured':
        return theme.colorScheme.error;
      case 'closed':
        return Colors.grey;
      default:
        return Colors.orange;
    }
  }
}


