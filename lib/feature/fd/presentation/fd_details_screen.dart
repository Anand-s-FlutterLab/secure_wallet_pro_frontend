import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/utils/currency_formatter.dart';
import '../data/services/fd_api_service.dart';
import '../domain/models/fd_model.dart';
import '../../../shared/widgets/custom_buttons.dart';
import '../../../shared/widgets/documents_section_widget.dart';
import '../../../shared/models/document_model_extensions.dart';
import 'create_fd_screen.dart';

class FDDetailsScreen extends StatefulWidget {
  final String fdId;

  const FDDetailsScreen({super.key, required this.fdId});

  @override
  State<FDDetailsScreen> createState() => _FDDetailsScreenState();
}

class _FDDetailsScreenState extends State<FDDetailsScreen>
    with SingleTickerProviderStateMixin {
  final FDApiService _fdApiService = FDApiService();
  FDModel? _fdDetails;
  bool _isLoading = true;
  String? _error;
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _loadFDDetails();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _loadFDDetails() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final details = await _fdApiService.getFDDetails(widget.fdId);
      if (mounted) {
        setState(() {
          _fdDetails = details;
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

  Future<void> _deleteFD() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete FD'),
        content: const Text(
          'Are you sure you want to delete this Fixed Deposit? This action cannot be undone.',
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
        await _fdApiService.deleteFD(widget.fdId);
        if (mounted) {
          Navigator.pop(context, true);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('FD deleted successfully'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to delete FD: ${e.toString()}'),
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
          'FD Details',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          if (_fdDetails != null)
            PopupMenuButton<String>(
              onSelected: (value) async {
                if (value == 'edit') {
                  final result = await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          CreateFDScreen(existingFD: _fdDetails),
                    ),
                  );
                  if (result == true) {
                    _loadFDDetails(); // Refresh data after edit
                  }
                } else if (value == 'delete') {
                  _deleteFD();
                }
              },
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'edit',
                  child: Row(
                    children: [
                      Icon(Icons.edit_outlined),
                      SizedBox(width: 8),
                      Text('Edit FD'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'delete',
                  child: Row(
                    children: [
                      Icon(Icons.delete_outline, color: Colors.red),
                      SizedBox(width: 8),
                      Text('Delete FD', style: TextStyle(color: Colors.red)),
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
    final fd = _fdDetails!;
    final currencyFormatter = CurrencyFormatter.currency(decimalDigits: 0);
    final dateFormatter = DateFormat('dd MMM yyyy');

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 20,
        children: [
          // Header Card - Enhanced
          FadeTransition(
            opacity: _animationController,
            child: _buildHeaderCard(fd, theme, colorScheme, currencyFormatter),
          ),

          // Quick Stats Cards
          FadeTransition(
            opacity: Tween<double>(begin: 0, end: 1).animate(
              CurvedAnimation(
                parent: _animationController,
                curve: const Interval(0.1, 1.0, curve: Curves.easeOut),
              ),
            ),
            child: _buildQuickStats(fd, theme, colorScheme, currencyFormatter),
          ),

          // Bank Details
          FadeTransition(
            opacity: Tween<double>(begin: 0, end: 1).animate(
              CurvedAnimation(
                parent: _animationController,
                curve: const Interval(0.2, 1.0, curve: Curves.easeOut),
              ),
            ),
            child: _buildSectionCard(
              'Bank Details',
              Icons.account_balance,
              [
                _buildDetailRow('Bank Name', fd.bankName, theme, colorScheme),
                _buildDetailRow('Branch', fd.branchName, theme, colorScheme),
                _buildDetailRow('IFSC Code', fd.ifscCode, theme, colorScheme),
                if (fd.branchCode != null)
                  _buildDetailRow(
                    'Branch Code',
                    fd.branchCode!,
                    theme,
                    colorScheme,
                  ),
              ],
              theme,
              colorScheme,
            ),
          ),

          // Investment Details
          FadeTransition(
            opacity: Tween<double>(begin: 0, end: 1).animate(
              CurvedAnimation(
                parent: _animationController,
                curve: const Interval(0.3, 1.0, curve: Curves.easeOut),
              ),
            ),
            child: _buildSectionCard(
              'Investment Details',
              Icons.trending_up,
              [
                _buildDetailRow('FD Number', fd.fdNumber, theme, colorScheme),
                _buildDetailRow(
                  'Certificate Number',
                  fd.certificateNumber,
                  theme,
                  colorScheme,
                ),
                _buildDetailRow(
                  'FD Type',
                  fd.fdType.toUpperCase(),
                  theme,
                  colorScheme,
                ),
                _buildDetailRow(
                  'Principal Amount',
                  currencyFormatter.format(fd.principalAmount),
                  theme,
                  colorScheme,
                ),
                _buildDetailRow(
                  'Interest Rate',
                  '${fd.interestRate}% p.a.',
                  theme,
                  colorScheme,
                ),
                _buildDetailRow(
                  'Tenure',
                  '${fd.tenureMonths} months',
                  theme,
                  colorScheme,
                ),
                if (fd.compoundingFrequency != null)
                  _buildDetailRow(
                    'Compounding',
                    fd.compoundingFrequency!,
                    theme,
                    colorScheme,
                  ),
              ],
              theme,
              colorScheme,
            ),
          ),

          // Maturity Details
          FadeTransition(
            opacity: Tween<double>(begin: 0, end: 1).animate(
              CurvedAnimation(
                parent: _animationController,
                curve: const Interval(0.4, 1.0, curve: Curves.easeOut),
              ),
            ),
            child: _buildSectionCard(
              'Maturity Details',
              Icons.calendar_today,
              [
                _buildDetailRow(
                  'Purchase Date',
                  dateFormatter.format(fd.purchaseDate),
                  theme,
                  colorScheme,
                ),
                _buildDetailRow(
                  'Maturity Date',
                  dateFormatter.format(fd.maturityDate),
                  theme,
                  colorScheme,
                ),
                _buildDetailRow(
                  'Maturity Amount',
                  currencyFormatter.format(fd.maturityAmount),
                  theme,
                  colorScheme,
                ),
                _buildDetailRow(
                  'Expected Returns',
                  currencyFormatter.format(fd.getExpectedReturns()),
                  theme,
                  colorScheme,
                  valueColor: Colors.green,
                ),
                _buildDetailRow(
                  'Auto Renewal',
                  fd.autoRenewal ? 'Enabled' : 'Disabled',
                  theme,
                  colorScheme,
                ),
              ],
              theme,
              colorScheme,
            ),
          ),

          // Nominee Details
          FadeTransition(
            opacity: Tween<double>(begin: 0, end: 1).animate(
              CurvedAnimation(
                parent: _animationController,
                curve: const Interval(0.5, 1.0, curve: Curves.easeOut),
              ),
            ),
            child: _buildSectionCard(
              'Nominee Details',
              Icons.person,
              [
                _buildDetailRow(
                  'Nominee Name',
                  fd.nomineeName,
                  theme,
                  colorScheme,
                ),
                if (fd.nomineeRelationship != null)
                  _buildDetailRow(
                    'Relationship',
                    fd.nomineeRelationship!,
                    theme,
                    colorScheme,
                  ),
                _buildDetailRow(
                  'Share Percentage',
                  '${fd.nomineeSharePercentage}%',
                  theme,
                  colorScheme,
                ),
              ],
              theme,
              colorScheme,
            ),
          ),

          // Premature Withdrawal Details
          if (fd.prematureWithdrawalAllowed != null)
            FadeTransition(
              opacity: Tween<double>(begin: 0, end: 1).animate(
                CurvedAnimation(
                  parent: _animationController,
                  curve: const Interval(0.6, 1.0, curve: Curves.easeOut),
                ),
              ),
              child: _buildSectionCard(
                'Premature Withdrawal',
                Icons.warning_amber_rounded,
                [
                  _buildDetailRow(
                    'Allowed',
                    fd.prematureWithdrawalAllowed! ? 'Yes' : 'No',
                    theme,
                    colorScheme,
                  ),
                  if (fd.penaltyRate != null)
                    _buildDetailRow(
                      'Penalty Rate',
                      '${fd.penaltyRate}%',
                      theme,
                      colorScheme,
                    ),
                  if (fd.minTenureForPremature != null)
                    _buildDetailRow(
                      'Min Tenure',
                      '${fd.minTenureForPremature} months',
                      theme,
                      colorScheme,
                    ),
                ],
                theme,
                colorScheme,
              ),
            ),

          // Documents
          FadeTransition(
            opacity: Tween<double>(begin: 0, end: 1).animate(
              CurvedAnimation(
                parent: _animationController,
                curve: const Interval(0.7, 1.0, curve: Curves.easeOut),
              ),
            ),
            child: _buildDocumentsSection(fd.documents ?? [], theme, colorScheme),
          ),

          // Special Instructions
          if (fd.specialInstructions != null)
            FadeTransition(
              opacity: Tween<double>(begin: 0, end: 1).animate(
                CurvedAnimation(
                  parent: _animationController,
                  curve: const Interval(0.8, 1.0, curve: Curves.easeOut),
                ),
              ),
              child: _buildSectionCard(
                'Special Instructions',
                Icons.notes,
                [
                  Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Text(
                      fd.specialInstructions!,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurface,
                      ),
                    ),
                  ),
                ],
                theme,
                colorScheme,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildHeaderCard(
    FDModel fd,
    ThemeData theme,
    ColorScheme colorScheme,
    NumberFormat currencyFormatter,
  ) {
    final daysToMaturity = fd.getDaysToMaturity();
    final expectedReturns = fd.getExpectedReturns();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFF1E3A5F),
            const Color(0xFF2E5984),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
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
                      fd.investmentName,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      fd.bankName,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: Colors.white.withValues(alpha: 0.8),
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
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.3),
                  ),
                ),
                child: Text(
                  fd.status.toUpperCase(),
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Maturity Amount',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: Colors.white.withValues(alpha: 0.8),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      currencyFormatter.format(fd.maturityAmount),
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
              if (fd.status == 'active')
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Expected Returns',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: Colors.white.withValues(alpha: 0.8),
                          fontSize: 11,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        currencyFormatter.format(expectedReturns),
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Colors.greenAccent,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          if (daysToMaturity > 0 && fd.status == 'active') ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.schedule,
                    size: 18,
                    color: Colors.white,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Matures in $daysToMaturity days',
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
    FDModel fd,
    ThemeData theme,
    ColorScheme colorScheme,
    NumberFormat currencyFormatter,
  ) {
    return Row(
      children: [
        Expanded(
          child: _buildQuickStatCard(
            'Principal',
            currencyFormatter.format(fd.principalAmount),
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
            '${fd.interestRate}%',
            Icons.percent,
            Colors.blue,
            theme,
            colorScheme,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildQuickStatCard(
            'Tenure',
            '${fd.tenureMonths} months',
            Icons.calendar_today,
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
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  icon,
                  color: colorScheme.onPrimaryContainer,
                  size: 18,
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
          const SizedBox(height: 16),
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

  Widget _buildDocumentsSection(
    List<FDDocument> documents,
    ThemeData theme,
    ColorScheme colorScheme,
  ) {
    return DocumentsSectionWidget(
      documents: documents.toDocumentModelList(),
    );
  }

  Widget _buildLoadingState(ColorScheme colorScheme) {
    return Center(child: CircularProgressIndicator(color: colorScheme.primary));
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
              'Failed to load FD details',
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
              onPressed: _loadFDDetails,
            ),
          ],
        ),
      ),
    );
  }

}
