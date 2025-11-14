import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import '../../../core/utils/currency_formatter.dart';
import '../data/services/ppf_api_service.dart';
import '../domain/models/ppf_model.dart';
import '../domain/models/ppf_maturity_model.dart';
import '../domain/models/ppf_fy_status_model.dart';
import '../domain/models/ppf_contribution_model.dart';
import '../presentation/widgets/ppf_yearly_growth_chart.dart';
import '../presentation/widgets/add_contribution_dialog.dart';
import '../presentation/create_ppf_screen.dart';
import '../../../shared/widgets/custom_buttons.dart';

class PPFDetailsScreen extends StatefulWidget {
  final String ppfId;

  const PPFDetailsScreen({super.key, required this.ppfId});

  @override
  State<PPFDetailsScreen> createState() => _PPFDetailsScreenState();
}

class _PPFDetailsScreenState extends State<PPFDetailsScreen>
    with SingleTickerProviderStateMixin {
  final PPFApiService _ppfApiService = PPFApiService();
  PPFModel? _ppfDetails;
  PPFMaturityModel? _maturityData;
  PPFFYStatusModel? _fyStatus;
  bool _isLoading = true;
  String? _error;
  late AnimationController _animationController;
  int _contributionPage = 0;
  final int _contributionLimit = 20;
  List<PPFContributionModel> _contributions = [];
  bool _isLoadingContributions = false;
  bool _hasMoreContributions = true;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _loadPPFDetails();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _loadPPFDetails() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final details = await _ppfApiService.getPPFDetails(widget.ppfId);
      final maturity = await _ppfApiService.getPPFMaturity(widget.ppfId);
      final fyStatus = await _ppfApiService.getFYStatus(ppfId: widget.ppfId);
      final contributions = await _ppfApiService.getContributions(
        ppfId: widget.ppfId,
        limit: _contributionLimit,
        offset: 0,
        sortBy: 'contribution_date',
        sortOrder: 'DESC',
      );

      if (mounted) {
        setState(() {
          _ppfDetails = details;
          _maturityData = maturity;
          _fyStatus = fyStatus;
          _contributions = contributions.contributions;
          _hasMoreContributions = contributions.contributions.length == _contributionLimit;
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

  Future<void> _loadMoreContributions() async {
    if (_isLoadingContributions || !_hasMoreContributions) return;

    setState(() {
      _isLoadingContributions = true;
    });

    try {
      _contributionPage++;
      final contributions = await _ppfApiService.getContributions(
        ppfId: widget.ppfId,
        limit: _contributionLimit,
        offset: _contributionPage * _contributionLimit,
        sortBy: 'contribution_date',
        sortOrder: 'DESC',
      );

      if (mounted) {
        setState(() {
          _contributions.addAll(contributions.contributions);
          _hasMoreContributions = contributions.contributions.length == _contributionLimit;
          _isLoadingContributions = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoadingContributions = false;
        });
      }
    }
  }

  Future<void> _deletePPF() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete PPF Account'),
        content: const Text(
          'Are you sure you want to delete this PPF account? This action cannot be undone.',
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
        await _ppfApiService.deletePPF(widget.ppfId);
        if (mounted) {
          Navigator.pop(context, true);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('PPF account deleted successfully'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to delete PPF: ${e.toString()}'),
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
          'PPF Account Details',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          if (_ppfDetails != null)
            PopupMenuButton<String>(
              onSelected: (value) async {
                if (value == 'edit') {
                  final result = await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => CreatePPFScreen(existingPPF: _ppfDetails),
                    ),
                  );
                  if (result == true) {
                    _loadPPFDetails();
                  }
                } else if (value == 'delete') {
                  _deletePPF();
                }
              },
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'edit',
                  child: Row(
                    children: [
                      Icon(Icons.edit_outlined),
                      SizedBox(width: 8),
                      Text('Edit PPF'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'delete',
                  child: Row(
                    children: [
                      Icon(Icons.delete_outline, color: Colors.red),
                      SizedBox(width: 8),
                      Text('Delete PPF', style: TextStyle(color: Colors.red)),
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
    final ppf = _ppfDetails!;
    final currencyFormatter = CurrencyFormatter.currency(decimalDigits: 0);
    final dateFormatter = DateFormat('dd MMM yyyy');

    return RefreshIndicator(
      onRefresh: _loadPPFDetails,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 20,
          children: [
            FadeTransition(
              opacity: _animationController,
              child: _buildHeaderCard(ppf, theme, colorScheme, currencyFormatter),
            ),

            // Quick Stats
            FadeTransition(
              opacity: Tween<double>(begin: 0, end: 1).animate(
                CurvedAnimation(
                  parent: _animationController,
                  curve: const Interval(0.1, 1.0, curve: Curves.easeOut),
                ),
              ),
              child: _buildQuickStats(ppf, theme, colorScheme, currencyFormatter),
            ),

            // Financial Year Status
            if (_fyStatus != null)
              FadeTransition(
                opacity: Tween<double>(begin: 0, end: 1).animate(
                  CurvedAnimation(
                    parent: _animationController,
                    curve: const Interval(0.2, 1.0, curve: Curves.easeOut),
                  ),
                ),
                child: _buildFYStatusCard(_fyStatus!, theme, colorScheme),
              ),

            // Account Details
            FadeTransition(
              opacity: Tween<double>(begin: 0, end: 1).animate(
                CurvedAnimation(
                  parent: _animationController,
                  curve: const Interval(0.3, 1.0, curve: Curves.easeOut),
                ),
              ),
              child: _buildSectionCard(
                'Account Details',
                Icons.account_balance,
                [
                  _buildDetailRow('Bank Name', ppf.bankName ?? 'N/A', theme, colorScheme),
                  _buildDetailRow('Interest Rate', '${ppf.interestRate}% p.a.', theme, colorScheme),
                  _buildDetailRow('Duration', '${ppf.durationYears} years', theme, colorScheme),
                  _buildDetailRow('Initial Deposit', currencyFormatter.format(ppf.initialDepositAmount), theme, colorScheme),
                  _buildDetailRow('Annual Deposit', currencyFormatter.format(ppf.annualDeposit), theme, colorScheme),
                  _buildDetailRow('Start Date', dateFormatter.format(ppf.initialDepositDate), theme, colorScheme),
                  _buildDetailRow('Maturity Date', dateFormatter.format(ppf.maturityDate), theme, colorScheme),
                  if (ppf.nomineeName != null)
                    _buildDetailRow('Nominee', ppf.nomineeName!, theme, colorScheme),
                ],
                theme,
                colorScheme,
              ),
            ),

            // Maturity Details
            if (_maturityData != null)
              FadeTransition(
                opacity: Tween<double>(begin: 0, end: 1).animate(
                  CurvedAnimation(
                    parent: _animationController,
                    curve: const Interval(0.4, 1.0, curve: Curves.easeOut),
                  ),
                ),
                child: _buildMaturitySection(_maturityData!, theme, colorScheme, currencyFormatter),
              ),

            // Yearly Growth Chart
            if (_maturityData != null)
              FadeTransition(
                opacity: Tween<double>(begin: 0, end: 1).animate(
                  CurvedAnimation(
                    parent: _animationController,
                    curve: const Interval(0.5, 1.0, curve: Curves.easeOut),
                  ),
                ),
                child: _buildChartSection(theme, colorScheme),
              ),

            // Contributions Section
            FadeTransition(
              opacity: Tween<double>(begin: 0, end: 1).animate(
                CurvedAnimation(
                  parent: _animationController,
                  curve: const Interval(0.6, 1.0, curve: Curves.easeOut),
                ),
              ),
              child: _buildContributionsSection(theme, colorScheme),
            ),

            // PPF Information & Features
            FadeTransition(
              opacity: Tween<double>(begin: 0, end: 1).animate(
                CurvedAnimation(
                  parent: _animationController,
                  curve: const Interval(0.7, 1.0, curve: Curves.easeOut),
                ),
              ),
              child: _buildPPFInfoSection(theme, colorScheme),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderCard(
    PPFModel ppf,
    ThemeData theme,
    ColorScheme colorScheme,
    NumberFormat currencyFormatter,
  ) {
    final daysToMaturity = ppf.maturityDate.difference(DateTime.now()).inDays;
    final maturityValue = _maturityData?.maturityAmount ?? 0.0;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFF1E3A5F),
            const Color(0xFF2E5984),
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
                      ppf.bankName ?? 'PPF Account',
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
                          Icons.account_balance,
                          size: 14,
                          color: Colors.white.withValues(alpha: 0.8),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Public Provident Fund',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: Colors.white.withValues(alpha: 0.8),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            'Expected Maturity Value',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: Colors.white.withValues(alpha: 0.9),
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            currencyFormatter.format(maturityValue),
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: Colors.white,
              letterSpacing: -0.5,
            ),
          ),
          if (daysToMaturity > 0) ...[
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
                    Icons.schedule_rounded,
                    size: 18,
                    color: Colors.white,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Matures in ${daysToMaturity} days',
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
    PPFModel ppf,
    ThemeData theme,
    ColorScheme colorScheme,
    NumberFormat currencyFormatter,
  ) {
    final totalInvested = _maturityData?.totalInvested ?? 0.0;
    final interestEarned = _maturityData?.totalInterest ?? 0.0;

    return Row(
      children: [
        Expanded(
          child: _buildQuickStatCard(
            'Total Invested',
            currencyFormatter.format(totalInvested),
            Icons.account_balance_wallet,
            colorScheme.primary,
            theme,
            colorScheme,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildQuickStatCard(
            'Interest Rate',
            '${ppf.interestRate}%',
            Icons.percent,
            Colors.blue,
            theme,
            colorScheme,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildQuickStatCard(
            'Interest Earned',
            currencyFormatter.format(interestEarned),
            Icons.trending_up,
            Colors.green,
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

  Widget _buildFYStatusCard(
    PPFFYStatusModel fyStatus,
    ThemeData theme,
    ColorScheme colorScheme,
  ) {
    final currencyFormatter = CurrencyFormatter.currency(decimalDigits: 0);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            colorScheme.primaryContainer,
            colorScheme.primaryContainer.withValues(alpha: 0.7),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: colorScheme.primary.withValues(alpha: 0.2),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: colorScheme.primary,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.calendar_today,
                  color: colorScheme.onPrimary,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Financial Year ${fyStatus.fyDisplayText}',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: colorScheme.onPrimaryContainer,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${DateFormat('dd MMM').format(DateTime.parse(fyStatus.fyStartDate))} - ${DateFormat('dd MMM yyyy').format(DateTime.parse(fyStatus.fyEndDate))}',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onPrimaryContainer.withValues(alpha: 0.8),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Contributed',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onPrimaryContainer.withValues(alpha: 0.8),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      currencyFormatter.format(fyStatus.currentFYContribution),
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: colorScheme.onPrimaryContainer,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'Remaining',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onPrimaryContainer.withValues(alpha: 0.8),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      currencyFormatter.format(fyStatus.remainingLimit),
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: fyStatus.isLimitReached
                            ? Colors.red.shade300
                            : fyStatus.isNearLimit
                                ? Colors.orange.shade300
                                : Colors.green.shade300,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          LinearProgressIndicator(
            value: fyStatus.percentageUsed / 100,
            backgroundColor: colorScheme.surface.withValues(alpha: 0.3),
            valueColor: AlwaysStoppedAnimation<Color>(
              fyStatus.isLimitReached
                  ? Colors.red.shade300
                  : fyStatus.isNearLimit
                      ? Colors.orange.shade300
                      : Colors.green.shade300,
            ),
            minHeight: 8,
            borderRadius: BorderRadius.circular(4),
          ),
          const SizedBox(height: 8),
          Text(
            '${fyStatus.percentageUsed.toStringAsFixed(1)}% of ₹${currencyFormatter.format(fyStatus.fyLimit)} limit used',
            style: theme.textTheme.bodySmall?.copyWith(
              color: colorScheme.onPrimaryContainer.withValues(alpha: 0.8),
              fontWeight: FontWeight.w500,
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

  Widget _buildMaturitySection(
    PPFMaturityModel maturityData,
    ThemeData theme,
    ColorScheme colorScheme,
    NumberFormat currencyFormatter,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionCard(
          'Maturity Details',
          Icons.calendar_today,
          [
            _buildDetailRow('Total Invested', currencyFormatter.format(maturityData.totalInvested), theme, colorScheme),
            _buildDetailRow('Total Interest', currencyFormatter.format(maturityData.totalInterest), theme, colorScheme),
            _buildDetailRow('Maturity Amount', currencyFormatter.format(maturityData.maturityAmount), theme, colorScheme, valueColor: Colors.green),
            const SizedBox(height: 16),
            _buildYearlyBreakdownTable(maturityData, theme, colorScheme),
          ],
          theme,
          colorScheme,
        ),
      ],
    );
  }

  Widget _buildYearlyBreakdownTable(PPFMaturityModel maturityData, ThemeData theme, ColorScheme colorScheme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Yearly Breakdown',
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: colorScheme.primaryContainer.withValues(alpha: 0.3),
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(12),
              topRight: Radius.circular(12),
            ),
          ),
          child: Row(
            children: [
              Expanded(
                flex: 1,
                child: Text(
                  'Year',
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: colorScheme.onSurface,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              Expanded(
                flex: 2,
                child: Text(
                  'Deposit',
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: colorScheme.onSurface,
                  ),
                  textAlign: TextAlign.right,
                ),
              ),
              Expanded(
                flex: 2,
                child: Text(
                  'Interest',
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: colorScheme.onSurface,
                  ),
                  textAlign: TextAlign.right,
                ),
              ),
              Expanded(
                flex: 2,
                child: Text(
                  'Total',
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: colorScheme.onSurface,
                  ),
                  textAlign: TextAlign.right,
                ),
              ),
            ],
          ),
        ),
        ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 300),
          child: ListView.separated(
            shrinkWrap: true,
            physics: const AlwaysScrollableScrollPhysics(),
            itemCount: maturityData.yearlyBreakdown.length,
            separatorBuilder: (context, index) => Divider(
              height: 1,
              color: colorScheme.outline.withValues(alpha: 0.1),
            ),
            itemBuilder: (context, index) {
              final item = maturityData.yearlyBreakdown[index];
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                color: index % 2 == 0
                    ? colorScheme.surface
                    : colorScheme.surfaceContainerHighest,
                child: Row(
                  children: [
                    Expanded(
                      flex: 1,
                      child: Text(
                        '${item.year}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurface,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: Text(
                        CurrencyFormatter.format(item.annualDeposit, decimalDigits: 0),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurface,
                        ),
                        textAlign: TextAlign.right,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: Text(
                        CurrencyFormatter.format(item.interestEarned, decimalDigits: 0),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurface,
                        ),
                        textAlign: TextAlign.right,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: Text(
                        CurrencyFormatter.format(item.closingBalance, decimalDigits: 0),
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: colorScheme.onSurface,
                        ),
                        textAlign: TextAlign.right,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        Container(
          height: 12,
          decoration: BoxDecoration(
            color: maturityData.yearlyBreakdown.length % 2 == 0
                ? colorScheme.surface
                : colorScheme.surfaceContainerHighest,
            borderRadius: const BorderRadius.only(
              bottomLeft: Radius.circular(12),
              bottomRight: Radius.circular(12),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildChartSection(ThemeData theme, ColorScheme colorScheme) {
    if (_maturityData == null) return const SizedBox.shrink();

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
                  Icons.show_chart,
                  color: colorScheme.onPrimaryContainer,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                'Yearly Growth',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: colorScheme.onSurface,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          PPFYearlyGrowthChart(
            maturityData: _maturityData!,
            colorScheme: colorScheme,
          ),
        ],
      ),
    );
  }

  Widget _buildContributionsSection(ThemeData theme, ColorScheme colorScheme) {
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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                      Icons.account_balance_wallet,
                      color: colorScheme.onPrimaryContainer,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Contributions',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: colorScheme.onSurface,
                    ),
                  ),
                ],
              ),
              IconButton(
                icon: const Icon(Icons.add_circle_outline),
                onPressed: () async {
                  await showDialog(
                    context: context,
                    builder: (context) => AddContributionDialog(
                      ppfId: widget.ppfId,
                      ppfBankName: _ppfDetails?.bankName ?? 'PPF Account',
                      onContributionAdded: () {
                        _loadPPFDetails();
                      },
                    ),
                  );
                },
                tooltip: 'Add Contribution',
              ),
            ],
          ),
          const SizedBox(height: 20),
          if (_contributions.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(32.0),
                child: Column(
                  children: [
                    Icon(
                      Icons.inbox,
                      size: 64,
                      color: colorScheme.onSurface.withValues(alpha: 0.3),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'No contributions yet',
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: colorScheme.onSurface.withValues(alpha: 0.5),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Add your first contribution to get started',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurface.withValues(alpha: 0.5),
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            ..._contributions.map((contribution) => _buildContributionItem(contribution, theme, colorScheme)),
          if (_hasMoreContributions && _contributions.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 16.0),
              child: Center(
                child: _isLoadingContributions
                    ? const CircularProgressIndicator()
                    : TextButton(
                        onPressed: _loadMoreContributions,
                        child: const Text('Load More'),
                      ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildContributionItem(PPFContributionModel contribution, ThemeData theme, ColorScheme colorScheme) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: colorScheme.outline.withValues(alpha: 0.1),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              Icons.account_balance_wallet,
              size: 20,
              color: colorScheme.onPrimaryContainer,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  DateFormat('dd MMM yyyy').format(contribution.contributionDate),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (contribution.notes != null && contribution.notes!.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    contribution.notes!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurface.withValues(alpha: 0.7),
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
          Text(
            CurrencyFormatter.format(contribution.amount, decimalDigits: 0),
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: Colors.green,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPPFInfoSection(ThemeData theme, ColorScheme colorScheme) {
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
                  Icons.info_outline,
                  color: colorScheme.onPrimaryContainer,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                'PPF Information & Features',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: colorScheme.onSurface,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          _buildInfoCard(
            'Tax Benefits',
            Icons.receipt_long,
            [
              'Contributions up to ₹1.5 lakh per year qualify for tax deduction under Section 80C',
              'Interest earned is completely tax-free',
              'Maturity amount is also tax-free',
            ],
            Colors.green,
            theme,
            colorScheme,
          ),
          const SizedBox(height: 12),
          _buildInfoCard(
            'Withdrawal Rules',
            Icons.account_balance_wallet,
            [
              'Partial withdrawal allowed after 5 years (up to 50% of balance)',
              'Complete withdrawal only at maturity (15 years)',
              'Can extend account in blocks of 5 years',
            ],
            Colors.blue,
            theme,
            colorScheme,
          ),
          const SizedBox(height: 12),
          _buildInfoCard(
            'Loan Against PPF',
            Icons.account_balance,
            [
              'Loan available from 3rd to 6th year',
              'Maximum loan: 25% of balance at end of 2nd year',
              'Interest rate: 1% above PPF rate',
            ],
            Colors.orange,
            theme,
            colorScheme,
          ),
          const SizedBox(height: 12),
          _buildInfoCard(
            'Extension Options',
            Icons.calendar_today,
            [
              'Account can be extended in blocks of 5 years',
              'No limit on number of extensions',
              'Can continue contributions during extension',
            ],
            Colors.purple,
            theme,
            colorScheme,
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard(
    String title,
    IconData icon,
    List<String> points,
    Color iconColor,
    ThemeData theme,
    ColorScheme colorScheme,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: colorScheme.outline.withValues(alpha: 0.1),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: iconColor, size: 20),
              const SizedBox(width: 8),
              Text(
                title,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: colorScheme.onSurface,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...points.map((point) => Padding(
                padding: const EdgeInsets.only(bottom: 8.0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.circle,
                      size: 6,
                      color: iconColor,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        point,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurface.withValues(alpha: 0.8),
                        ),
                      ),
                    ),
                  ],
                ),
              )),
        ],
      ),
    );
  }

  Widget _buildLoadingState(ColorScheme colorScheme) {
    return Center(
      child: LoadingAnimationWidget.staggeredDotsWave(
        color: colorScheme.primary,
        size: 50,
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
              'Failed to load PPF details',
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
              onPressed: _loadPPFDetails,
            ),
          ],
        ),
      ),
    );
  }
}

