import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/utils/currency_formatter.dart';
import '../data/services/nsc_api_service.dart';
import '../domain/models/nsc_model.dart';
import '../../../shared/widgets/custom_buttons.dart';
import '../../../shared/widgets/documents_section_widget.dart';
import '../../../shared/models/document_model_extensions.dart';
import 'create_nsc_screen.dart';

class NSCDetailsScreen extends StatefulWidget {
  final String nscId;

  const NSCDetailsScreen({super.key, required this.nscId});

  @override
  State<NSCDetailsScreen> createState() => _NSCDetailsScreenState();
}

class _NSCDetailsScreenState extends State<NSCDetailsScreen>
    with SingleTickerProviderStateMixin {
  final NSCApiService _nscApiService = NSCApiService();
  NSCModel? _nscDetails;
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
    _loadNSCDetails();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _loadNSCDetails() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final details = await _nscApiService.getNSCDetails(widget.nscId);
      if (mounted) {
        setState(() {
          _nscDetails = details;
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

  Future<void> _deleteNSC() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete NSC'),
        content: const Text(
          'Are you sure you want to delete this National Savings Certificate? This action cannot be undone.',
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
        await _nscApiService.deleteNSC(widget.nscId);
        if (mounted) {
          Navigator.pop(context, true);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('NSC deleted successfully'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to delete NSC: ${e.toString()}'),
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
          'NSC Details',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          if (_nscDetails != null)
            PopupMenuButton<String>(
              onSelected: (value) async {
                if (value == 'edit') {
                  final result = await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          CreateNSCScreen(existingNSC: _nscDetails),
                    ),
                  );
                  if (result == true) {
                    _loadNSCDetails();
                  }
                } else if (value == 'delete') {
                  _deleteNSC();
                }
              },
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'edit',
                  child: Row(
                    children: [
                      Icon(Icons.edit_outlined),
                      SizedBox(width: 8),
                      Text('Edit NSC'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'delete',
                  child: Row(
                    children: [
                      Icon(Icons.delete_outline, color: Colors.red),
                      SizedBox(width: 8),
                      Text('Delete NSC', style: TextStyle(color: Colors.red)),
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
    final nsc = _nscDetails!;
    final currencyFormatter = CurrencyFormatter.currency(decimalDigits: 0);
    final dateFormatter = DateFormat('dd MMM yyyy');

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 20,
        children: [
          FadeTransition(
            opacity: _animationController,
            child: _buildHeaderCard(nsc, theme, colorScheme, currencyFormatter),
          ),

          // Quick Stats Cards
          FadeTransition(
            opacity: Tween<double>(begin: 0, end: 1).animate(
              CurvedAnimation(
                parent: _animationController,
                curve: const Interval(0.1, 1.0, curve: Curves.easeOut),
              ),
            ),
            child: _buildQuickStats(nsc, theme, colorScheme, currencyFormatter),
          ),

          FadeTransition(
            opacity: Tween<double>(begin: 0, end: 1).animate(
              CurvedAnimation(
                parent: _animationController,
                curve: const Interval(0.2, 1.0, curve: Curves.easeOut),
              ),
            ),
            child: _buildSectionCard(
              'Post Office Details',
              Icons.local_post_office,
              [
                _buildDetailRow('Post Office Name', nsc.postOfficeName, theme, colorScheme),
                if (nsc.postOfficeCode != null)
                  _buildDetailRow('Post Office Code', nsc.postOfficeCode!, theme, colorScheme),
                if (nsc.postOfficeAddress != null)
                  _buildDetailRow('Address', nsc.postOfficeAddress!, theme, colorScheme),
                if (nsc.district != null)
                  _buildDetailRow('District', nsc.district!, theme, colorScheme),
                if (nsc.state != null)
                  _buildDetailRow('State', nsc.state!, theme, colorScheme),
                if (nsc.pinCode != null)
                  _buildDetailRow('PIN Code', nsc.pinCode!, theme, colorScheme),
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
              Icons.savings,
              [
                _buildDetailRow(
                  'Certificate Number',
                  nsc.certificateNumber,
                  theme,
                  colorScheme,
                ),
                _buildDetailRow(
                  'Principal Amount',
                  currencyFormatter.format(nsc.principalAmount),
                  theme,
                  colorScheme,
                ),
                _buildDetailRow(
                  'Interest Rate',
                  '${nsc.interestRate}% p.a.',
                  theme,
                  colorScheme,
                ),
                _buildDetailRow(
                  'Tenure',
                  '${nsc.tenureYears} years',
                  theme,
                  colorScheme,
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
                curve: const Interval(0.4, 1.0, curve: Curves.easeOut),
              ),
            ),
            child: _buildSectionCard(
              'Maturity Details',
              Icons.calendar_today,
              [
                _buildDetailRow(
                  'Purchase Date',
                  dateFormatter.format(nsc.purchaseDate),
                  theme,
                  colorScheme,
                ),
                _buildDetailRow(
                  'Maturity Date',
                  dateFormatter.format(nsc.maturityDate),
                  theme,
                  colorScheme,
                ),
                _buildDetailRow(
                  'Maturity Amount',
                  currencyFormatter.format(nsc.maturityAmount),
                  theme,
                  colorScheme,
                ),
                _buildDetailRow(
                  'Expected Returns',
                  currencyFormatter.format(nsc.getExpectedReturns()),
                  theme,
                  colorScheme,
                  valueColor: Colors.green,
                ),
                _buildDetailRow(
                  'Premature Withdrawal',
                  nsc.prematureWithdrawalAllowed ? 'Allowed' : 'Not Allowed',
                  theme,
                  colorScheme,
                ),
              ],
              theme,
              colorScheme,
            ),
          ),

          if (nsc.nomineeName != null)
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
                  _buildDetailRow('Name', nsc.nomineeName!, theme, colorScheme),
                  if (nsc.nomineeRelationship != null)
                    _buildDetailRow(
                      'Relationship',
                      nsc.nomineeRelationship!,
                      theme,
                      colorScheme,
                    ),
                  _buildDetailRow(
                    'Share Percentage',
                    '${nsc.nomineeSharePercentage.toStringAsFixed(1)}%',
                    theme,
                    colorScheme,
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
                curve: const Interval(0.6, 1.0, curve: Curves.easeOut),
              ),
            ),
            child: _buildDocumentsSection(nsc.documents ?? [], theme, colorScheme),
          ),

          if (nsc.specialInstructions != null)
            FadeTransition(
              opacity: Tween<double>(begin: 0, end: 1).animate(
                CurvedAnimation(
                  parent: _animationController,
                  curve: const Interval(0.7, 1.0, curve: Curves.easeOut),
                ),
              ),
              child: _buildSectionCard(
                'Special Instructions',
                Icons.notes,
                [
                  Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Text(
                      nsc.specialInstructions!,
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
    NSCModel nsc,
    ThemeData theme,
    ColorScheme colorScheme,
    NumberFormat currencyFormatter,
  ) {
    final daysToMaturity = nsc.getDaysToMaturity();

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
                      nsc.investmentName,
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
                          Icons.local_post_office,
                          size: 14,
                          color: Colors.white.withValues(alpha: 0.8),
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            nsc.postOfficeName,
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
                  nsc.status.toUpperCase(),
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
            'Maturity Amount',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: Colors.white.withValues(alpha: 0.9),
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            currencyFormatter.format(nsc.maturityAmount),
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: Colors.white,
              letterSpacing: -0.5,
            ),
          ),
          if (daysToMaturity > 0 && nsc.status == 'active') ...[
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
    NSCModel nsc,
    ThemeData theme,
    ColorScheme colorScheme,
    NumberFormat currencyFormatter,
  ) {
    return Row(
      children: [
        Expanded(
          child: _buildQuickStatCard(
            'Principal',
            currencyFormatter.format(nsc.principalAmount),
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
            '${nsc.interestRate}%',
            Icons.percent,
            Colors.blue,
            theme,
            colorScheme,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildQuickStatCard(
            'Returns',
            currencyFormatter.format(nsc.getExpectedReturns()),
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

  Widget _buildDocumentsSection(
    List<NSCDocument> documents,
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
              'Failed to load NSC details',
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
              onPressed: _loadNSCDetails,
            ),
          ],
        ),
      ),
    );
  }
}

