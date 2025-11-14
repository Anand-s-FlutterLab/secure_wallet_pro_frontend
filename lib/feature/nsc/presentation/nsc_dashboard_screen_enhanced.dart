import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import '../../../core/utils/currency_formatter.dart';
import '../data/services/nsc_api_service.dart';
import '../data/services/nsc_export_service.dart';
import '../domain/models/nsc_model.dart';
import '../domain/models/nsc_summary_model.dart';
import 'create_nsc_screen.dart';
import 'nsc_details_screen.dart';
import 'widgets/nsc_maturity_timeline.dart';
import 'widgets/nsc_breakdown_card.dart';
import 'widgets/nsc_reinvestment_suggestions.dart';
import 'widgets/nsc_filter_sort_bar.dart';
import '../../../shared/widgets/custom_buttons.dart';

class NSCDashboardScreenEnhanced extends StatefulWidget {
  const NSCDashboardScreenEnhanced({super.key});
  @override
  State<NSCDashboardScreenEnhanced> createState() => _NSCDashboardScreenEnhancedState();
}

class _NSCDashboardScreenEnhancedState extends State<NSCDashboardScreenEnhanced>
    with AutomaticKeepAliveClientMixin, SingleTickerProviderStateMixin {
  final NSCApiService _nscApiService = NSCApiService();
  final NSCExportService _exportService = NSCExportService();
  final ScrollController _scrollController = ScrollController();

  NSCSummaryModel? _summary;
  List<NSCModel> _nscList = [];
  List<NSCModel> _filteredNSCList = [];
  bool _isLoadingSummary = true;
  bool _isLoadingList = true;
  bool _isLoadingMore = false;
  bool _isExporting = false;
  String? _error;

  int _currentOffset = 0;
  final int _limit = 50; // Increased for better filtering
  int _totalNSCs = 0;
  bool _hasMore = true;

  String _selectedStatus = 'all';
  NSCSortOption? _selectedSort;
  NSCSortOrder _sortOrder = NSCSortOrder.descending;
  bool _isFilterChanging = false;
  bool _showBreakdown = true;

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
      String? sortBy;
      String? sortOrder;

      if (_selectedSort != null) {
        switch (_selectedSort!) {
          case NSCSortOption.purchaseDate:
            sortBy = 'purchase_date';
            break;
          case NSCSortOption.maturityDate:
            sortBy = 'maturity_date';
            break;
          case NSCSortOption.principalAmount:
            sortBy = 'principal_amount';
            break;
          case NSCSortOption.maturityAmount:
            sortBy = 'maturity_amount';
            break;
          case NSCSortOption.interestRate:
            sortBy = 'interest_rate';
            break;
        }
        sortOrder = _sortOrder == NSCSortOrder.ascending ? 'ASC' : 'DESC';
      }

      final response = await _nscApiService.getNSCList(
        status: _selectedStatus == 'all' ? null : _selectedStatus,
        limit: _limit,
        offset: _currentOffset,
        sortBy: sortBy ?? 'created_at',
        sortOrder: sortOrder ?? 'DESC',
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
        _applyFilters();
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

  void _applyFilters() {
    List<NSCModel> filtered = List.from(_nscList);

    // Status filter
    if (_selectedStatus != 'all') {
      filtered = filtered.where((nsc) => nsc.status == _selectedStatus).toList();
    }

    // Sort
    if (_selectedSort != null) {
      filtered.sort((a, b) {
        int comparison = 0;
        switch (_selectedSort!) {
          case NSCSortOption.purchaseDate:
            comparison = a.purchaseDate.compareTo(b.purchaseDate);
            break;
          case NSCSortOption.maturityDate:
            comparison = a.maturityDate.compareTo(b.maturityDate);
            break;
          case NSCSortOption.principalAmount:
            comparison = a.principalAmount.compareTo(b.principalAmount);
            break;
          case NSCSortOption.maturityAmount:
            comparison = a.maturityAmount.compareTo(b.maturityAmount);
            break;
          case NSCSortOption.interestRate:
            comparison = a.interestRate.compareTo(b.interestRate);
            break;
        }
        return _sortOrder == NSCSortOrder.ascending ? comparison : -comparison;
      });
    }

    setState(() {
      _filteredNSCList = filtered;
    });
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

  void _changeSort(NSCSortOption? sort, NSCSortOrder order) {
    setState(() {
      _selectedSort = sort;
      _sortOrder = order;
    });
    _applyFilters();
  }

  Future<void> _exportToPDF() async {
    if (_summary == null || _nscList.isEmpty) return;

    setState(() {
      _isExporting = true;
    });

    try {
      final filePath = await _exportService.exportToPDF(
        nscs: _nscList,
        summary: _summary!,
      );

      if (mounted) {
        await _exportService.shareFile(filePath, subject: 'NSC Portfolio Summary');
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('PDF exported successfully')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Export failed: ${e.toString()}')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isExporting = false;
        });
      }
    }
  }

  Future<void> _exportToCSV() async {
    if (_summary == null || _nscList.isEmpty) return;

    setState(() {
      _isExporting = true;
    });

    try {
      final filePath = await _exportService.exportToCSV(
        nscs: _nscList,
        summary: _summary!,
      );

      if (mounted) {
        await _exportService.shareFile(filePath, subject: 'NSC Portfolio Summary');
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('CSV exported successfully')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Export failed: ${e.toString()}')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isExporting = false;
        });
      }
    }
  }

  void _showExportMenu() {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.picture_as_pdf),
              title: const Text('Export as PDF'),
              onTap: () {
                Navigator.pop(context);
                _exportToPDF();
              },
            ),
            ListTile(
              leading: const Icon(Icons.table_chart),
              title: const Text('Export as CSV'),
              onTap: () {
                Navigator.pop(context);
                _exportToCSV();
              },
            ),
          ],
        ),
      ),
    );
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
            tooltip: 'Refresh',
          ),
          IconButton(
            onPressed: _isExporting ? null : _showExportMenu,
            icon: _isExporting
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.download),
            tooltip: 'Export',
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

    final maturedNSCs = _nscList.where((nsc) => nsc.status == 'matured').toList();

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

          // Reinvestment Suggestions
          if (maturedNSCs.isNotEmpty)
            NSCReinvestmentSuggestions(
              maturedNSCs: maturedNSCs,
              colorScheme: colorScheme,
              onReinvest: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const CreateNSCScreen(),
                  ),
                );
              },
            ),

          // Maturity Timeline
          if (_nscList.isNotEmpty)
            NSCMaturityTimeline(
              nscs: _nscList,
              colorScheme: colorScheme,
            ),

          // Filter and Sort Bar
          NSCFilterSortBar(
            selectedStatus: _selectedStatus,
            selectedSort: _selectedSort,
            sortOrder: _sortOrder,
            onStatusChanged: _changeStatus,
            onSortChanged: _changeSort,
            colorScheme: colorScheme,
          ),

          if (_isFilterChanging)
            _buildFilterLoadingState(colorScheme)
          else if (_filteredNSCList.isEmpty)
            _buildEmptyState(theme, colorScheme)
          else
            ..._filteredNSCList.asMap().entries.map((entry) {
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
                child: _buildEnhancedNSCCard(entry.value, theme, colorScheme),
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
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                colorScheme.primaryContainer,
                colorScheme.secondaryContainer,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: colorScheme.shadow.withValues(alpha: 0.1),
                blurRadius: 10,
                offset: const Offset(0, 4),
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
                          color: colorScheme.onPrimaryContainer,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        currencyFormatter.format(summary.totalActiveAmount),
                        style: theme.textTheme.headlineMedium?.copyWith(
                          color: colorScheme.onPrimaryContainer,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: colorScheme.primary.withValues(alpha: 0.2),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.verified,
                      color: colorScheme.primary,
                      size: 32,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Icon(Icons.trending_up, color: Colors.green, size: 18),
                  const SizedBox(width: 4),
                  Text(
                    'Expected Returns: ${currencyFormatter.format(summary.expectedReturns)}',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: Colors.green,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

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
                'Matured',
                summary.maturedNSCs.toString(),
                Icons.event_available,
                Colors.orange,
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

  Widget _buildEnhancedNSCCard(NSCModel nsc, ThemeData theme, ColorScheme colorScheme) {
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
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              colorScheme.surfaceContainerHighest,
              colorScheme.surfaceContainerHigh,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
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
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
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
                            Text(
                              nsc.postOfficeName,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: colorScheme.onSurface.withValues(alpha: 0.7),
                              ),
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
                          ).withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          nsc.status.toUpperCase(),
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: _getStatusColor(nsc.status, theme),
                            fontWeight: FontWeight.w600,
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
                    ],
                  ),
                  const SizedBox(height: 12),
                  Divider(color: colorScheme.onSurface.withValues(alpha: 0.1)),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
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
                      if (daysToMaturity > 0 && nsc.status == 'active')
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: colorScheme.tertiaryContainer,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '$daysToMaturity days left',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colorScheme.onTertiaryContainer,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            // Breakdown Section
            if (_showBreakdown)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainerHigh,
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(16),
                    bottomRight: Radius.circular(16),
                  ),
                ),
                child: NSCBreakdownCard(
                  nsc: nsc,
                  colorScheme: colorScheme,
                ),
              ),
          ],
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

