import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/utils/currency_formatter.dart';
import '../data/services/mutual_fund_api_service.dart';
import '../domain/models/mutual_fund_model.dart';
import '../../../shared/widgets/documents_section_widget.dart';
import '../../../shared/models/document_model_extensions.dart';
import '../../../shared/widgets/charts/common_line_chart.dart';
import 'create_mutual_fund_screen.dart';

class MutualFundDetailsScreen extends StatefulWidget {
  final String mutualFundId;

  const MutualFundDetailsScreen({super.key, required this.mutualFundId});

  @override
  State<MutualFundDetailsScreen> createState() => _MutualFundDetailsScreenState();
}

class _MutualFundDetailsScreenState extends State<MutualFundDetailsScreen>
    with SingleTickerProviderStateMixin {
  final MutualFundApiService _mutualFundApiService = MutualFundApiService();
  MutualFundModel? _mutualFundDetails;
  bool _isLoading = true;
  String? _error;
  late AnimationController _animationController;
  bool _isUpdatingNav = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _loadMutualFundDetails();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _loadMutualFundDetails() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final details = await _mutualFundApiService.getMutualFundDetails(widget.mutualFundId);
      if (mounted) {
        setState(() {
          _mutualFundDetails = details;
          _isLoading = false;
        });
        _animationController.forward();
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

  Future<void> _updateNav() async {
    setState(() {
      _isUpdatingNav = true;
    });

    try {
      await _mutualFundApiService.updateMutualFundNav(mutualFundId: widget.mutualFundId);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Mutual fund NAV updated successfully'),
            backgroundColor: Colors.green,
          ),
        );
        _loadMutualFundDetails();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to update NAV: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isUpdatingNav = false;
        });
      }
    }
  }

  Future<void> _deleteMutualFund() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Mutual Fund'),
        content: const Text(
          'Are you sure you want to delete this mutual fund? This action cannot be undone.',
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
        await _mutualFundApiService.deleteMutualFund(widget.mutualFundId);
        if (mounted) {
          Navigator.pop(context, true);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Mutual fund deleted successfully'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to delete mutual fund: ${e.toString()}'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  List<LineChartDataPoint> _generateNavHistory() {
    if (_mutualFundDetails == null || _mutualFundDetails!.currentNav == null) {
      return [];
    }

    final currentNav = _mutualFundDetails!.currentNav!;
    final purchaseNav = _mutualFundDetails!.averagePurchaseNav;
    final daysSincePurchase = DateTime.now()
        .difference(_mutualFundDetails!.purchaseDate)
        .inDays
        .clamp(0, 30);

    final points = <LineChartDataPoint>[];
    for (int i = 0; i <= daysSincePurchase; i++) {
      final date = _mutualFundDetails!.purchaseDate.add(Duration(days: i));
      final progress = i / daysSincePurchase.clamp(1, 30);
      final nav = purchaseNav + (currentNav - purchaseNav) * progress;
      points.add(LineChartDataPoint(
        x: i.toDouble(),
        y: nav,
        label: DateFormat('MMM dd').format(date),
      ));
    }
    return points;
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
          'Mutual Fund Details',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          if (_mutualFundDetails != null)
            IconButton(
              icon: _isUpdatingNav
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.refresh),
              onPressed: _isUpdatingNav ? null : _updateNav,
              tooltip: 'Update NAV',
            ),
          if (_mutualFundDetails != null)
            PopupMenuButton<String>(
              onSelected: (value) async {
                if (value == 'edit') {
                  final result = await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          CreateMutualFundScreen(existingMutualFund: _mutualFundDetails),
                    ),
                  );
                  if (result == true) {
                    _loadMutualFundDetails();
                  }
                } else if (value == 'delete') {
                  _deleteMutualFund();
                }
              },
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'edit',
                  child: Row(
                    children: [
                      Icon(Icons.edit_outlined),
                      SizedBox(width: 8),
                      Text('Edit Mutual Fund'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'delete',
                  child: Row(
                    children: [
                      Icon(Icons.delete_outline, color: Colors.red),
                      SizedBox(width: 8),
                      Text('Delete Mutual Fund', style: TextStyle(color: Colors.red)),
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
    final mf = _mutualFundDetails!;
    final currencyFormatter = CurrencyFormatter.currency(decimalDigits: 2);
    final dateFormatter = DateFormat('dd MMM yyyy');
    final navHistory = _generateNavHistory();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 20,
        children: [
          FadeTransition(
            opacity: _animationController,
            child: _buildHeaderCard(mf, theme, colorScheme, currencyFormatter),
          ),

          if (navHistory.isNotEmpty)
            FadeTransition(
              opacity: Tween<double>(begin: 0, end: 1).animate(
                CurvedAnimation(
                  parent: _animationController,
                  curve: const Interval(0.1, 1.0, curve: Curves.easeOut),
                ),
              ),
              child: _buildNavChartSection(theme, colorScheme, navHistory),
            ),

          FadeTransition(
            opacity: Tween<double>(begin: 0, end: 1).animate(
              CurvedAnimation(
                parent: _animationController,
                curve: const Interval(0.2, 1.0, curve: Curves.easeOut),
              ),
            ),
            child: _buildSectionCard(
              'Fund Information',
              Icons.info,
              [
                _buildDetailRow('Fund Name', mf.fundName, theme, colorScheme),
                if (mf.fundCode != null)
                  _buildDetailRow('Fund Code', mf.fundCode!, theme, colorScheme),
                if (mf.isin != null)
                  _buildDetailRow('ISIN', mf.isin!, theme, colorScheme),
                if (mf.amfiCode != null)
                  _buildDetailRow('AMFI Code', mf.amfiCode!, theme, colorScheme),
                if (mf.amcName != null)
                  _buildDetailRow('AMC Name', mf.amcName!, theme, colorScheme),
                if (mf.fundType != null)
                  _buildDetailRow('Fund Type', mf.fundType!, theme, colorScheme),
                if (mf.fundCategory != null)
                  _buildDetailRow('Fund Category', mf.fundCategory!, theme, colorScheme),
                _buildDetailRow(
                  'Number of Units',
                  mf.numberOfUnits.toStringAsFixed(4),
                  theme,
                  colorScheme,
                ),
                _buildDetailRow(
                  'Avg Purchase NAV',
                  currencyFormatter.format(mf.averagePurchaseNav),
                  theme,
                  colorScheme,
                ),
                if (mf.currentNav != null)
                  _buildDetailRow(
                    'Current NAV',
                    currencyFormatter.format(mf.currentNav!),
                    theme,
                    colorScheme,
                  ),
                if (mf.navChangePercent != null)
                  _buildDetailRow(
                    'NAV Change',
                    '${mf.navChangePercent! >= 0 ? '+' : ''}${mf.navChangePercent!.toStringAsFixed(2)}%',
                    theme,
                    colorScheme,
                    valueColor: mf.navChangePercent! >= 0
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
                  currencyFormatter.format(mf.totalInvestment),
                  theme,
                  colorScheme,
                ),
                if (mf.currentValue != null)
                  _buildDetailRow(
                    'Current Value',
                    currencyFormatter.format(mf.currentValue!),
                    theme,
                    colorScheme,
                  ),
                if (mf.unrealizedGainLoss != null)
                  _buildDetailRow(
                    'Gain/Loss',
                    '${mf.isGain() ? '+' : ''}${currencyFormatter.format(mf.unrealizedGainLoss!)}',
                    theme,
                    colorScheme,
                    valueColor: mf.isGain() ? Colors.green : Colors.red,
                  ),
                if (mf.unrealizedGainLossPercent != null)
                  _buildDetailRow(
                    'Gain/Loss %',
                    '${mf.isGain() ? '+' : ''}${mf.unrealizedGainLossPercent!.toStringAsFixed(2)}%',
                    theme,
                    colorScheme,
                    valueColor: mf.isGain() ? Colors.green : Colors.red,
                  ),
                _buildDetailRow(
                  'Purchase Date',
                  dateFormatter.format(mf.purchaseDate),
                  theme,
                  colorScheme,
                ),
              ],
              theme,
              colorScheme,
            ),
          ),

          if (mf.isSip)
            FadeTransition(
              opacity: Tween<double>(begin: 0, end: 1).animate(
                CurvedAnimation(
                  parent: _animationController,
                  curve: const Interval(0.4, 1.0, curve: Curves.easeOut),
                ),
              ),
              child: _buildSectionCard(
                'SIP Details',
                Icons.repeat,
                [
                  if (mf.sipAmount != null)
                    _buildDetailRow(
                      'SIP Amount',
                      currencyFormatter.format(mf.sipAmount!),
                      theme,
                      colorScheme,
                    ),
                  if (mf.sipFrequency != null)
                    _buildDetailRow('SIP Frequency', mf.sipFrequency!, theme, colorScheme),
                  if (mf.sipStartDate != null)
                    _buildDetailRow(
                      'SIP Start Date',
                      dateFormatter.format(mf.sipStartDate!),
                      theme,
                      colorScheme,
                    ),
                  if (mf.sipEndDate != null)
                    _buildDetailRow(
                      'SIP End Date',
                      dateFormatter.format(mf.sipEndDate!),
                      theme,
                      colorScheme,
                    ),
                ],
                theme,
                colorScheme,
              ),
            ),

          if (mf.isSip && mf.sipEntries != null && mf.sipEntries!.isNotEmpty)
            FadeTransition(
              opacity: Tween<double>(begin: 0, end: 1).animate(
                CurvedAnimation(
                  parent: _animationController,
                  curve: const Interval(0.45, 1.0, curve: Curves.easeOut),
                ),
              ),
              child: _buildSipTransactionsSection(mf.sipEntries!, theme, colorScheme, currencyFormatter, dateFormatter),
            ),

          if (mf.brokerName != null || mf.folioNumber != null)
            FadeTransition(
              opacity: Tween<double>(begin: 0, end: 1).animate(
                CurvedAnimation(
                  parent: _animationController,
                  curve: const Interval(0.55, 1.0, curve: Curves.easeOut),
                ),
              ),
              child: _buildSectionCard(
                'Broker/Distributor Details',
                Icons.business,
                [
                  if (mf.brokerName != null)
                    _buildDetailRow('Broker Name', mf.brokerName!, theme, colorScheme),
                  if (mf.distributorName != null)
                    _buildDetailRow('Distributor Name', mf.distributorName!, theme, colorScheme),
                  if (mf.folioNumber != null)
                    _buildDetailRow('Folio Number', mf.folioNumber!, theme, colorScheme),
                  if (mf.brokerAccountNumber != null)
                    _buildDetailRow(
                      'Account Number',
                      mf.brokerAccountNumber!,
                      theme,
                      colorScheme,
                    ),
                ],
                theme,
                colorScheme,
              ),
            ),

          if (mf.dividendOption != null || mf.lastDividendAmount != null)
            FadeTransition(
              opacity: Tween<double>(begin: 0, end: 1).animate(
                CurvedAnimation(
                  parent: _animationController,
                  curve: const Interval(0.65, 1.0, curve: Curves.easeOut),
                ),
              ),
              child: _buildSectionCard(
                'Dividend Information',
                Icons.payments,
                [
                  if (mf.dividendOption != null)
                    _buildDetailRow('Dividend Option', mf.dividendOption!, theme, colorScheme),
                  if (mf.lastDividendAmount != null)
                    _buildDetailRow(
                      'Last Dividend',
                      currencyFormatter.format(mf.lastDividendAmount!),
                      theme,
                      colorScheme,
                    ),
                  if (mf.lastDividendDate != null)
                    _buildDetailRow(
                      'Last Dividend Date',
                      dateFormatter.format(mf.lastDividendDate!),
                      theme,
                      colorScheme,
                    ),
                ],
                theme,
                colorScheme,
              ),
            ),

          if (mf.notes != null && mf.notes!.isNotEmpty)
            FadeTransition(
              opacity: Tween<double>(begin: 0, end: 1).animate(
                CurvedAnimation(
                  parent: _animationController,
                  curve: const Interval(0.75, 1.0, curve: Curves.easeOut),
                ),
              ),
              child: _buildSectionCard(
                'Notes',
                Icons.notes,
                [
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      mf.notes!,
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
                curve: const Interval(0.85, 1.0, curve: Curves.easeOut),
              ),
            ),
            child: DocumentsSectionWidget(
              documents: (mf.documents ?? []).toDocumentModelList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavChartSection(
    ThemeData theme,
    ColorScheme colorScheme,
    List<LineChartDataPoint> navHistory,
  ) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: colorScheme.outline.withValues(alpha: 0.1),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: colorScheme.shadow.withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
            spreadRadius: 0,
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
                  color: colorScheme.primaryContainer.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.show_chart_rounded,
                  color: colorScheme.primary,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                'NAV History',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: colorScheme.onSurface,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          CustomLineChart(
            data: navHistory,
            lineColor: _mutualFundDetails!.isGain() ? Colors.green : Colors.red,
            fillColor: _mutualFundDetails!.isGain() ? Colors.green : Colors.red,
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderCard(MutualFundModel mf, ThemeData theme,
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
                    Tooltip(
                      message: mf.getDisplayName(),
                      child: Text(
                        mf.getDisplayName(),
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          letterSpacing: -0.5,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Tooltip(
                      message: mf.fundName,
                      child: Text(
                        mf.fundName,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: Colors.white.withValues(alpha: 0.9),
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.3),
                    width: 1,
                  ),
                ),
                child: Text(
                  mf.status.toUpperCase(),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _buildHeaderStat(
                  'Investment',
                  currencyFormatter.format(mf.totalInvestment),
                  theme,
                  colorScheme,
                ),
              ),
              Container(
                width: 1,
                height: 40,
                color: Colors.white.withValues(alpha: 0.3),
              ),
              Expanded(
                child: _buildHeaderStat(
                  'Current Value',
                  mf.currentValue != null
                      ? currencyFormatter.format(mf.currentValue!)
                      : 'N/A',
                  theme,
                  colorScheme,
                ),
              ),
            ],
          ),
          if (mf.unrealizedGainLoss != null) ...[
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
                    mf.isGain() ? Icons.trending_up_rounded : Icons.trending_down_rounded,
                    color: mf.isGain() ? Colors.greenAccent : Colors.redAccent,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${mf.isGain() ? '+' : ''}${currencyFormatter.format(mf.unrealizedGainLoss!)} (${mf.unrealizedGainLossPercent?.toStringAsFixed(2) ?? '0.00'}%)',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: mf.isGain() ? Colors.greenAccent : Colors.redAccent,
                      fontWeight: FontWeight.bold,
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

  Widget _buildHeaderStat(
      String label, String value, ThemeData theme, ColorScheme colorScheme) {
    return Column(
      children: [
        Text(
          value,
          style: theme.textTheme.titleLarge?.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: Colors.white.withValues(alpha: 0.8),
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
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
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: colorScheme.outline.withValues(alpha: 0.1),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: colorScheme.shadow.withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
            spreadRadius: 0,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
              ),
              gradient: LinearGradient(
                colors: [
                  colorScheme.primaryContainer.withValues(alpha: 0.3),
                  colorScheme.secondaryContainer.withValues(alpha: 0.2),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: colorScheme.primary.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: colorScheme.primary, size: 24),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: colorScheme.onSurface,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: children,
            ),
          ),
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
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurface.withValues(alpha: 0.7),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Flexible(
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
              'Failed to load mutual fund details',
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
              onPressed: _loadMutualFundDetails,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSipTransactionsSection(
    List<SipEntry> sipEntries,
    ThemeData theme,
    ColorScheme colorScheme,
    NumberFormat currencyFormatter,
    DateFormat dateFormatter,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: colorScheme.outline.withValues(alpha: 0.1),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: colorScheme.shadow.withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
            spreadRadius: 0,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
              ),
              gradient: LinearGradient(
                colors: [
                  colorScheme.primaryContainer.withValues(alpha: 0.3),
                  colorScheme.secondaryContainer.withValues(alpha: 0.2),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: colorScheme.primary.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(Icons.list_alt, color: colorScheme.primary, size: 24),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'SIP Transactions',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: colorScheme.onSurface,
                    ),
                  ),
                ),
                Text(
                  '${sipEntries.length} ${sipEntries.length == 1 ? 'entry' : 'entries'}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurface.withValues(alpha: 0.7),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: sipEntries.asMap().entries.map((entry) {
                final index = entry.key;
                final sipEntry = entry.value;
                return _buildSipEntryCard(
                  sipEntry,
                  index,
                  sipEntries.length,
                  theme,
                  colorScheme,
                  currencyFormatter,
                  dateFormatter,
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSipEntryCard(
    SipEntry sipEntry,
    int index,
    int totalEntries,
    ThemeData theme,
    ColorScheme colorScheme,
    NumberFormat currencyFormatter,
    DateFormat dateFormatter,
  ) {
    return Card(
      margin: EdgeInsets.only(bottom: index < totalEntries - 1 ? 12 : 0),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: colorScheme.outline.withValues(alpha: 0.1),
        ),
      ),
      child: InkWell(
        onTap: () => _showEditSipEntryDialog(sipEntry),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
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
                          dateFormatter.format(sipEntry.sipDate),
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: colorScheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'NAV: ${currencyFormatter.format(sipEntry.nav)}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurface.withValues(alpha: 0.7),
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.edit_outlined, color: colorScheme.primary),
                    onPressed: () => _showEditSipEntryDialog(sipEntry),
                    tooltip: 'Edit SIP Entry',
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _buildSipEntryInfo(
                      'Amount',
                      currencyFormatter.format(sipEntry.sipAmount),
                      theme,
                      colorScheme,
                    ),
                  ),
                  Container(
                    width: 1,
                    height: 30,
                    color: colorScheme.outline.withValues(alpha: 0.2),
                  ),
                  Expanded(
                    child: _buildSipEntryInfo(
                      'Units',
                      sipEntry.units.toStringAsFixed(4),
                      theme,
                      colorScheme,
                    ),
                  ),
                ],
              ),
              if (sipEntry.notes != null && sipEntry.notes!.isNotEmpty) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.note_outlined,
                        size: 16,
                        color: colorScheme.onSurface.withValues(alpha: 0.6),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          sipEntry.notes!,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurface.withValues(alpha: 0.7),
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

  Widget _buildSipEntryInfo(String label, String value, ThemeData theme, ColorScheme colorScheme) {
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
            color: colorScheme.onSurface,
          ),
        ),
      ],
    );
  }

  Future<void> _showEditSipEntryDialog(SipEntry sipEntry) async {
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => _EditSipEntryDialog(sipEntry: sipEntry),
    );

    if (result != null) {
      if (result['action'] == 'delete') {
        await _deleteSipEntry(sipEntry.id);
      } else if (result['action'] == 'update') {
        await _updateSipEntry(sipEntry.id, result['data'] as Map<String, dynamic>);
      }
    }
  }

  Future<void> _updateSipEntry(String sipEntryId, Map<String, dynamic> updateData) async {
    try {
      await _mutualFundApiService.updateSipEntry(
        sipEntryId: sipEntryId,
        sipDate: updateData['sipDate'] as DateTime?,
        sipAmount: updateData['sipAmount'] as double?,
        nav: updateData['nav'] as double?,
        units: updateData['units'] as double?,
        notes: updateData['notes'] as String?,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('SIP entry updated successfully'),
            backgroundColor: Colors.green,
          ),
        );
        _loadMutualFundDetails();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to update SIP entry: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _deleteSipEntry(String sipEntryId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete SIP Entry'),
        content: const Text(
          'Are you sure you want to delete this SIP entry? This action cannot be undone.',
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
        await _mutualFundApiService.deleteSipEntry(sipEntryId);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('SIP entry deleted successfully'),
              backgroundColor: Colors.green,
            ),
          );
          _loadMutualFundDetails();
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to delete SIP entry: ${e.toString()}'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

}

class _EditSipEntryDialog extends StatefulWidget {
  final SipEntry sipEntry;

  const _EditSipEntryDialog({required this.sipEntry});

  @override
  State<_EditSipEntryDialog> createState() => _EditSipEntryDialogState();
}

class _EditSipEntryDialogState extends State<_EditSipEntryDialog> {
  late TextEditingController _sipDateController;
  late TextEditingController _sipAmountController;
  late TextEditingController _navController;
  late TextEditingController _unitsController;
  late TextEditingController _notesController;
  late DateTime _selectedDate;

  @override
  void initState() {
    super.initState();
    _selectedDate = widget.sipEntry.sipDate;
    _sipDateController = TextEditingController(
      text: DateFormat('yyyy-MM-dd').format(widget.sipEntry.sipDate),
    );
    _sipAmountController = TextEditingController(
      text: widget.sipEntry.sipAmount.toString(),
    );
    _navController = TextEditingController(
      text: widget.sipEntry.nav.toString(),
    );
    _unitsController = TextEditingController(
      text: widget.sipEntry.units.toString(),
    );
    _notesController = TextEditingController(
      text: widget.sipEntry.notes ?? '',
    );
  }

  @override
  void dispose() {
    _sipDateController.dispose();
    _sipAmountController.dispose();
    _navController.dispose();
    _unitsController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
        _sipDateController.text = DateFormat('yyyy-MM-dd').format(picked);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Edit SIP Entry'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _sipDateController,
              decoration: const InputDecoration(
                labelText: 'SIP Date',
                suffixIcon: Icon(Icons.calendar_today),
              ),
              readOnly: true,
              onTap: () => _selectDate(context),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _sipAmountController,
              decoration: const InputDecoration(
                labelText: 'SIP Amount',
                prefixText: '₹ ',
              ),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _navController,
              decoration: const InputDecoration(
                labelText: 'NAV',
                prefixText: '₹ ',
              ),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _unitsController,
              decoration: const InputDecoration(
                labelText: 'Units',
              ),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _notesController,
              decoration: const InputDecoration(
                labelText: 'Notes (Optional)',
              ),
              maxLines: 3,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, {'action': 'delete'}),
          style: TextButton.styleFrom(foregroundColor: Colors.red),
          child: const Text('Delete'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            final updateData = <String, dynamic>{
              'sipDate': _selectedDate,
              'sipAmount': double.tryParse(_sipAmountController.text),
              'nav': double.tryParse(_navController.text),
              'units': double.tryParse(_unitsController.text),
              'notes': _notesController.text.isEmpty ? null : _notesController.text,
            };
            Navigator.pop(context, {'action': 'update', 'data': updateData});
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}


