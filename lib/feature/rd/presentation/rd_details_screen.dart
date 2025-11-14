import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/utils/currency_formatter.dart';
import '../data/services/rd_api_service.dart';
import '../domain/models/rd_model.dart';
import '../../../shared/widgets/custom_buttons.dart';
import '../../../shared/widgets/documents_section_widget.dart';
import '../../../shared/models/document_model_extensions.dart';
import 'create_rd_screen.dart';

class RDDetailsScreen extends StatefulWidget {
  final String rdId;

  const RDDetailsScreen({super.key, required this.rdId});

  @override
  State<RDDetailsScreen> createState() => _RDDetailsScreenState();
}

class _RDDetailsScreenState extends State<RDDetailsScreen>
    with SingleTickerProviderStateMixin {
  final RDApiService _rdApiService = RDApiService();
  RDModel? _rdDetails;
  bool _isLoading = true;
  String? _error;
  late AnimationController _animationController;
  List<Map<String, dynamic>> _installments = [];
  bool _isLoadingInstallments = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _loadRDDetails();
    _loadInstallments();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _loadRDDetails() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final details = await _rdApiService.getRDDetails(widget.rdId);
      if (mounted) {
        setState(() {
          _rdDetails = details;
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

  Future<void> _loadInstallments() async {
    setState(() {
      _isLoadingInstallments = true;
    });

    try {
      final installments = await _rdApiService.getInstallments(widget.rdId);
      if (mounted) {
        setState(() {
          _installments = installments;
          _isLoadingInstallments = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoadingInstallments = false;
        });
      }
    }
  }

  int _safeInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  Future<void> _updateInstallment(Map<String, dynamic> installment) async {
    await showDialog(
      context: context,
      builder: (context) => _EditInstallmentDialog(
        installment: installment,
        rdId: widget.rdId,
        onUpdated: () {
          _loadInstallments();
          _loadRDDetails();
        },
        rdApiService: _rdApiService,
      ),
    );
  }

  Future<void> _deleteRD() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete RD'),
        content: const Text(
          'Are you sure you want to delete this Recurring Deposit? This action cannot be undone.',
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
        await _rdApiService.deleteRD(widget.rdId);
        if (mounted) {
          Navigator.pop(context, true);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('RD deleted successfully'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to delete RD: ${e.toString()}'),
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
          'RD Details',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          if (_rdDetails != null)
            PopupMenuButton<String>(
              onSelected: (value) async {
                if (value == 'edit') {
                  final result = await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          CreateRDScreen(existingRD: _rdDetails),
                    ),
                  );
                  if (result == true) {
                    _loadRDDetails();
                  }
                } else if (value == 'delete') {
                  _deleteRD();
                }
              },
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'edit',
                  child: Row(
                    children: [
                      Icon(Icons.edit_outlined),
                      SizedBox(width: 8),
                      Text('Edit RD'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'delete',
                  child: Row(
                    children: [
                      Icon(Icons.delete_outline, color: Colors.red),
                      SizedBox(width: 8),
                      Text('Delete RD', style: TextStyle(color: Colors.red)),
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
    final rd = _rdDetails!;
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
            child: _buildHeaderCard(rd, theme, colorScheme, currencyFormatter),
          ),

          // Quick Stats Cards
          FadeTransition(
            opacity: Tween<double>(begin: 0, end: 1).animate(
              CurvedAnimation(
                parent: _animationController,
                curve: const Interval(0.1, 1.0, curve: Curves.easeOut),
              ),
            ),
            child: _buildQuickStats(rd, theme, colorScheme, currencyFormatter),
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
                _buildDetailRow('Bank Name', rd.bankName, theme, colorScheme),
                _buildDetailRow('Branch', rd.branchName, theme, colorScheme),
                _buildDetailRow('IFSC Code', rd.ifscCode, theme, colorScheme),
                if (rd.branchCode != null)
                  _buildDetailRow(
                    'Branch Code',
                    rd.branchCode!,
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
                curve: const Interval(0.3, 1.0, curve: Curves.easeOut),
              ),
            ),
            child: _buildSectionCard(
              'RD Details',
              Icons.savings,
              [
                _buildDetailRow('RD Number', rd.rdNumber, theme, colorScheme),
                _buildDetailRow(
                  'Certificate Number',
                  rd.certificateNumber,
                  theme,
                  colorScheme,
                ),
                _buildDetailRow(
                  'Installment Amount',
                  currencyFormatter.format(rd.installmentAmount),
                  theme,
                  colorScheme,
                ),
                _buildDetailRow(
                  'Frequency',
                  rd.frequency.toUpperCase(),
                  theme,
                  colorScheme,
                ),
                _buildDetailRow(
                  'Interest Rate',
                  '${rd.interestRate}% p.a.',
                  theme,
                  colorScheme,
                ),
                _buildDetailRow(
                  'Tenure',
                  '${rd.tenureMonths} months',
                  theme,
                  colorScheme,
                ),
                _buildDetailRow(
                  'Total Installments',
                  rd.totalInstallments.toString(),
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
              'Progress',
              Icons.timeline,
              [
                _buildDetailRow(
                  'Paid Installments',
                  '${rd.paidInstallmentsCount} / ${rd.totalInstallments}',
                  theme,
                  colorScheme,
                ),
                _buildDetailRow(
                  'Overdue',
                  rd.overdueInstallmentsCount.toString(),
                  theme,
                  colorScheme,
                ),
                _buildDetailRow(
                  'Total Paid',
                  currencyFormatter.format(rd.totalAmountPaid),
                  theme,
                  colorScheme,
                ),
                _buildDetailRow(
                  'Completion',
                  '${rd.getCompletionPercentage().toStringAsFixed(1)}%',
                  theme,
                  colorScheme,
                ),
                if (rd.nextInstallmentDate != null)
                  _buildDetailRow(
                    'Next Installment',
                    dateFormatter.format(rd.nextInstallmentDate!),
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
                curve: const Interval(0.5, 1.0, curve: Curves.easeOut),
              ),
            ),
            child: _buildSectionCard(
              'Maturity Details',
              Icons.calendar_today,
              [
                _buildDetailRow(
                  'Start Date',
                  dateFormatter.format(rd.startDate),
                  theme,
                  colorScheme,
                ),
                _buildDetailRow(
                  'Maturity Date',
                  dateFormatter.format(rd.maturityDate),
                  theme,
                  colorScheme,
                ),
                _buildDetailRow(
                  'Maturity Amount',
                  currencyFormatter.format(rd.getEffectiveMaturityAmount()),
                  theme,
                  colorScheme,
                ),
                _buildDetailRow(
                  'Expected Returns',
                  currencyFormatter.format(rd.getExpectedReturns()),
                  theme,
                  colorScheme,
                  valueColor: Colors.green,
                ),
              ],
              theme,
              colorScheme,
            ),
          ),

          if (rd.nomineeName.isNotEmpty)
            FadeTransition(
              opacity: Tween<double>(begin: 0, end: 1).animate(
                CurvedAnimation(
                  parent: _animationController,
                  curve: const Interval(0.6, 1.0, curve: Curves.easeOut),
                ),
              ),
              child: _buildSectionCard(
                'Nominee Details',
                Icons.person,
                [
                  _buildDetailRow('Name', rd.nomineeName, theme, colorScheme),
                  if (rd.nomineeRelationship != null)
                    _buildDetailRow(
                      'Relationship',
                      rd.nomineeRelationship!,
                      theme,
                      colorScheme,
                    ),
                  _buildDetailRow(
                    'Share',
                    '${rd.nomineeSharePercentage.toStringAsFixed(1)}%',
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
                curve: const Interval(0.65, 1.0, curve: Curves.easeOut),
              ),
            ),
            child: _buildInstallmentsSection(theme, colorScheme, currencyFormatter, dateFormatter),
          ),

          FadeTransition(
            opacity: Tween<double>(begin: 0, end: 1).animate(
              CurvedAnimation(
                parent: _animationController,
                curve: const Interval(0.7, 1.0, curve: Curves.easeOut),
              ),
            ),
            child: DocumentsSectionWidget(
              documents: (rd.documents ?? []).toDocumentModelList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInstallmentsSection(
    ThemeData theme,
    ColorScheme colorScheme,
    NumberFormat currencyFormatter,
    DateFormat dateFormatter,
  ) {
    return Container(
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
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(Icons.payment, color: colorScheme.primary, size: 24),
                const SizedBox(width: 12),
                Text(
                  'Installments',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                IconButton(
                  icon: Icon(Icons.refresh, size: 20),
                  onPressed: _loadInstallments,
                  tooltip: 'Refresh installments',
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          if (_isLoadingInstallments)
            const Padding(
              padding: EdgeInsets.all(32.0),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_installments.isEmpty)
            Padding(
              padding: const EdgeInsets.all(32.0),
              child: Center(
                child: Text(
                  'No installments found',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurface.withValues(alpha: 0.6),
                  ),
                ),
              ),
            )
          else
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: _installments.map((installment) {
                  return _buildInstallmentCard(
                    installment,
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

  Widget _buildInstallmentCard(
    Map<String, dynamic> installment,
    ThemeData theme,
    ColorScheme colorScheme,
    NumberFormat currencyFormatter,
    DateFormat dateFormatter,
  ) {
    final status = installment['status']?.toString().toLowerCase() ?? 'pending';
    final isPaid = status == 'paid';
    final isOverdue = status == 'overdue';
    
    final installmentNumber = _safeInt(installment['installmentNumber']);
    
    final amount = (installment['amount'] as num?)?.toDouble() ?? 0.0;
    final paidAmount = (installment['paidAmount'] as num?)?.toDouble();
    
    final dueDate = installment['dueDate'] != null
        ? DateTime.tryParse(installment['dueDate'].toString())
        : null;
    final paidDate = installment['paidDate'] != null
        ? DateTime.tryParse(installment['paidDate'].toString())
        : null;
    
    final penaltyAmount = (installment['penaltyAmount'] as num?)?.toDouble() ?? 0.0;
    
    final daysOverdue = _safeInt(installment['daysOverdue']);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isPaid
              ? Colors.green.withValues(alpha: 0.3)
              : isOverdue
                  ? Colors.red.withValues(alpha: 0.3)
                  : colorScheme.outline.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Installment #$installmentNumber',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    if (dueDate != null)
                      Text(
                        'Due: ${dateFormatter.format(dueDate)}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurface.withValues(alpha: 0.7),
                        ),
                      ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: isPaid
                      ? Colors.green.withValues(alpha: 0.2)
                      : isOverdue
                          ? Colors.red.withValues(alpha: 0.2)
                          : colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  status.toUpperCase(),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: isPaid
                        ? Colors.green
                        : isOverdue
                            ? Colors.red
                            : colorScheme.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                icon: Icon(Icons.edit_outlined, size: 20),
                onPressed: () => _updateInstallment(installment),
                tooltip: 'Edit installment',
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Amount',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurface.withValues(alpha: 0.6),
                    ),
                  ),
                  Text(
                    currencyFormatter.format(amount),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              if (paidAmount != null)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'Paid',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurface.withValues(alpha: 0.6),
                      ),
                    ),
                    Text(
                      currencyFormatter.format(paidAmount),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: Colors.green,
                      ),
                    ),
                  ],
                ),
            ],
          ),
          if (penaltyAmount > 0)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Penalty',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: Colors.red,
                    ),
                  ),
                  Text(
                    currencyFormatter.format(penaltyAmount),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: Colors.red,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          if (daysOverdue > 0)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Days Overdue',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: Colors.red,
                    ),
                  ),
                  Text(
                    '$daysOverdue days',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: Colors.red,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          if (paidDate != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                'Paid on: ${dateFormatter.format(paidDate)}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurface.withValues(alpha: 0.6),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildHeaderCard(
    RDModel rd,
    ThemeData theme,
    ColorScheme colorScheme,
    NumberFormat currencyFormatter,
  ) {
    final daysToMaturity = rd.getDaysToMaturity();
    final expectedReturns = rd.getExpectedReturns();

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
                      rd.investmentName,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      rd.bankName,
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
                  rd.status.toUpperCase(),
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
                      currencyFormatter.format(rd.getEffectiveMaturityAmount()),
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
              if (rd.status == 'active')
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
          if (daysToMaturity > 0 && rd.status == 'active') ...[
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
    RDModel rd,
    ThemeData theme,
    ColorScheme colorScheme,
    NumberFormat currencyFormatter,
  ) {
    return Row(
      children: [
        Expanded(
          child: _buildQuickStatCard(
            'Installment',
            currencyFormatter.format(rd.installmentAmount),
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
            '${rd.interestRate}%',
            Icons.percent,
            Colors.blue,
            theme,
            colorScheme,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildQuickStatCard(
            'Progress',
            '${rd.paidInstallmentsCount}/${rd.totalInstallments}',
            Icons.timeline,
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
              'Failed to load RD details',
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
              onPressed: _loadRDDetails,
            ),
          ],
        ),
      ),
    );
  }
}

class _EditInstallmentDialog extends StatefulWidget {
  final Map<String, dynamic> installment;
  final String rdId;
  final VoidCallback onUpdated;
  final RDApiService rdApiService;

  const _EditInstallmentDialog({
    required this.installment,
    required this.rdId,
    required this.onUpdated,
    required this.rdApiService,
  });

  @override
  State<_EditInstallmentDialog> createState() => _EditInstallmentDialogState();
}

class _EditInstallmentDialogState extends State<_EditInstallmentDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _notesController;
  late TextEditingController _penaltyAmountController;
  late TextEditingController _paymentReferenceController;
  late DateTime? _selectedDueDate;
  late bool _penaltyWaived;
  bool _isLoading = false;
  final List<String> _statusOptions = ['pending', 'paid', 'overdue'];
  late String _selectedStatus;

  @override
  void initState() {
    super.initState();
    _notesController = TextEditingController(
      text: widget.installment['notes']?.toString() ?? '',
    );
    final penaltyValue = widget.installment['penaltyAmount'];
    final penaltyString = penaltyValue is num
        ? penaltyValue.toString()
        : (penaltyValue is String
            ? penaltyValue
            : '0');
    _penaltyAmountController = TextEditingController(text: penaltyString);
    _paymentReferenceController = TextEditingController(
      text: widget.installment['paymentReference']?.toString() ?? '',
    );
    _selectedDueDate = widget.installment['dueDate'] != null
        ? DateTime.tryParse(widget.installment['dueDate'].toString())
        : null;
    _penaltyWaived = widget.installment['penaltyWaived'] == true;
    _selectedStatus = widget.installment['status']?.toString().toLowerCase() ?? 'pending';
  }

  @override
  void dispose() {
    _notesController.dispose();
    _penaltyAmountController.dispose();
    _paymentReferenceController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDueDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        _selectedDueDate = picked;
      });
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final installmentIdValue = widget.installment['id'];
      final installmentId = installmentIdValue?.toString() ?? '';
      
      if (installmentId.isEmpty) {
        throw Exception('Installment ID is missing');
      }
      
      final updateData = <String, dynamic>{};

      if (_selectedDueDate != null) {
        updateData['dueDate'] = DateFormat('yyyy-MM-dd').format(_selectedDueDate!);
      }

      final penaltyAmount = double.tryParse(_penaltyAmountController.text);
      if (penaltyAmount != null && penaltyAmount >= 0) {
        updateData['penaltyAmount'] = penaltyAmount;
      }

      updateData['penaltyWaived'] = _penaltyWaived;
      updateData['status'] = _selectedStatus;

      if (_paymentReferenceController.text.isNotEmpty) {
        updateData['paymentReference'] = _paymentReferenceController.text;
      }

      if (_notesController.text.isNotEmpty) {
        updateData['notes'] = _notesController.text;
      }

      await widget.rdApiService.updateInstallment(
        widget.rdId,
        installmentId,
        dueDate: updateData['dueDate'] as String?,
        penaltyAmount: updateData['penaltyAmount'] as double?,
        penaltyWaived: updateData['penaltyWaived'] as bool?,
        status: updateData['status'] as String?,
        paymentReference: updateData['paymentReference'] as String?,
        notes: updateData['notes'] as String?,
      );

      if (mounted) {
        Navigator.pop(context);
        widget.onUpdated();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Installment updated successfully'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to update installment: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'paid':
        return Colors.green;
      case 'overdue':
        return Colors.red;
      case 'pending':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final installmentNumber = widget.installment['installmentNumber'] ?? 0;
    final installmentAmount = (widget.installment['amount'] as num?)?.toDouble() ?? 0.0;
    final currencyFormatter = CurrencyFormatter.currency(decimalDigits: 2);
    final statusColor = _getStatusColor(_selectedStatus);

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 25),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(28),
      ),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 500),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: colorScheme.primaryContainer,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(28),
                    topRight: Radius.circular(28),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: colorScheme.primary,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Icon(
                        Icons.edit_document,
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
                            'Edit Installment',
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: colorScheme.onPrimaryContainer,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Installment #$installmentNumber',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: colorScheme.onPrimaryContainer.withValues(alpha: 0.8),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        _selectedStatus.toUpperCase(),
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: statusColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: colorScheme.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.account_balance_wallet,
                              color: colorScheme.primary,
                              size: 20,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Installment Amount',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: colorScheme.onSurface.withValues(alpha: 0.6),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    currencyFormatter.format(installmentAmount),
                                    style: theme.textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w600,
                                      color: colorScheme.onSurface,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        'Basic Information',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: colorScheme.primary,
                        ),
                      ),
                      const SizedBox(height: 16),
                      GestureDetector(
                        onTap: _selectDate,
                        child: AbsorbPointer(
                          child: TextFormField(
                            controller: TextEditingController(
                              text: _selectedDueDate != null
                                  ? DateFormat('dd MMM yyyy').format(_selectedDueDate!)
                                  : '',
                            ),
                            decoration: InputDecoration(
                              labelText: 'Due Date',
                              prefixIcon: Icon(Icons.calendar_today, color: colorScheme.primary),
                              suffixIcon: Icon(Icons.arrow_drop_down, color: colorScheme.onSurface.withValues(alpha: 0.6)),
                            ),
                            validator: (value) {
                              if (_selectedDueDate == null) {
                                return 'Please select a due date';
                              }
                              return null;
                            },
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<String>(
                        value: _selectedStatus,
                        decoration: InputDecoration(
                          labelText: 'Status',
                          prefixIcon: Icon(Icons.info_outline, color: colorScheme.primary),
                        ),
                        items: _statusOptions.map((status) {
                          final itemStatusColor = _getStatusColor(status);
                          return DropdownMenuItem(
                            value: status,
                            child: Row(
                              children: [
                                Container(
                                  width: 12,
                                  height: 12,
                                  decoration: BoxDecoration(
                                    color: itemStatusColor,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Text(status.toUpperCase()),
                              ],
                            ),
                          );
                        }).toList(),
                        onChanged: (value) {
                          if (value != null) {
                            setState(() {
                              _selectedStatus = value;
                            });
                          }
                        },
                      ),
                      const SizedBox(height: 32),
                      Container(
                        height: 1,
                        color: colorScheme.outline.withValues(alpha: 0.2),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        'Penalty Details',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: colorScheme.primary,
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _penaltyAmountController,
                        decoration: InputDecoration(
                          labelText: 'Penalty Amount (₹)',
                          prefixIcon: Icon(Icons.currency_rupee, color: colorScheme.primary),
                        ),
                        keyboardType: TextInputType.numberWithOptions(decimal: true),
                        validator: (value) {
                          if (value != null && value.isNotEmpty) {
                            final amount = double.tryParse(value);
                            if (amount == null || amount < 0) {
                              return 'Enter a valid penalty amount';
                            }
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: _penaltyWaived
                              ? Colors.green.withValues(alpha: 0.1)
                              : colorScheme.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: _penaltyWaived
                                ? Colors.green.withValues(alpha: 0.3)
                                : colorScheme.outline.withValues(alpha: 0.2),
                          ),
                        ),
                        child: SwitchListTile(
                          title: Row(
                            children: [
                              Icon(
                                Icons.check_circle_outline,
                                size: 20,
                                color: _penaltyWaived
                                    ? Colors.green
                                    : colorScheme.onSurface.withValues(alpha: 0.7),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Penalty Waived',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w500,
                                  color: _penaltyWaived
                                      ? Colors.green
                                      : colorScheme.onSurface,
                                ),
                              ),
                            ],
                          ),
                          value: _penaltyWaived,
                          onChanged: (value) {
                            setState(() {
                              _penaltyWaived = value;
                            });
                          },
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                      const SizedBox(height: 32),
                      Container(
                        height: 1,
                        color: colorScheme.outline.withValues(alpha: 0.2),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        'Additional Information',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: colorScheme.primary,
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _paymentReferenceController,
                        decoration: InputDecoration(
                          labelText: 'Payment Reference (Optional)',
                          prefixIcon: Icon(Icons.receipt_long, color: colorScheme.primary),
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _notesController,
                        decoration: InputDecoration(
                          labelText: 'Notes (Optional)',
                          prefixIcon: Icon(Icons.notes, color: colorScheme.primary),
                          alignLabelWithHint: true,
                        ),
                        maxLines: 3,
                      ),
                    ],
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainerHighest,
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(28),
                    bottomRight: Radius.circular(28),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: _isLoading ? null : () => Navigator.pop(context),
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        minimumSize: const Size(0, 36),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: Text(
                        'Cancel',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colorScheme.onSurface.withValues(alpha: 0.7),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    FilledButton(
                      onPressed: _isLoading ? null : _save,
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                        minimumSize: const Size(0, 36),
                        elevation: 0,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: _isLoading
                          ? SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  colorScheme.onPrimary,
                                ),
                              ),
                            )
                          : Text(
                              'Save',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: colorScheme.onPrimary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

