import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../data/services/ppf_api_service.dart';
import '../../domain/models/ppf_fy_status_model.dart';
import '../../../../shared/widgets/custom_buttons.dart';

class AddContributionDialog extends StatefulWidget {
  final String ppfId;
  final String ppfBankName;
  final VoidCallback onContributionAdded;

  const AddContributionDialog({
    super.key,
    required this.ppfId,
    required this.ppfBankName,
    required this.onContributionAdded,
  });

  @override
  State<AddContributionDialog> createState() => _AddContributionDialogState();
}

class _AddContributionDialogState extends State<AddContributionDialog> {
  final PPFApiService _ppfApiService = PPFApiService();
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _notesController = TextEditingController();
  final _paymentReferenceController = TextEditingController();

  DateTime? _contributionDate;
  bool _isLoading = false;
  String? _error;
  PPFFYStatusModel? _fyStatus;

  @override
  void initState() {
    super.initState();
    _contributionDate = DateTime.now();
    _loadFYStatus();
  }

  @override
  void dispose() {
    _amountController.dispose();
    _notesController.dispose();
    _paymentReferenceController.dispose();
    super.dispose();
  }

  Future<void> _loadFYStatus() async {
    try {
      final status = await _ppfApiService.getFYStatus(ppfId: widget.ppfId);
      if (mounted) {
        setState(() {
          _fyStatus = status;
        });
      }
    } catch (e) {
      // Silently fail - we'll still allow adding contributions
    }
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _contributionDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        _contributionDate = picked;
      });
      // Reload FY status for the new date
      _loadFYStatus();
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_contributionDate == null) {
      setState(() {
        _error = 'Please select a contribution date';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final amount = double.parse(_amountController.text.replaceAll(',', ''));

      // Check FY limit if status is available
      if (_fyStatus != null) {
        final newTotal = _fyStatus!.currentFYContribution + amount;
        if (newTotal > _fyStatus!.fyLimit) {
          setState(() {
            _error = 'This contribution would exceed the financial year limit of ₹${CurrencyFormatter.format(_fyStatus!.fyLimit, decimalDigits: 0)}. Remaining limit: ₹${CurrencyFormatter.format(_fyStatus!.remainingLimit, decimalDigits: 0)}';
            _isLoading = false;
          });
          return;
        }
      }

      await _ppfApiService.addContribution(
        ppfId: widget.ppfId,
        contributionDate: DateFormat('yyyy-MM-dd').format(_contributionDate!),
        amount: amount,
        notes: _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
        paymentReference: _paymentReferenceController.text.trim().isEmpty
            ? null
            : _paymentReferenceController.text.trim(),
      );

      if (mounted) {
        Navigator.pop(context);
        widget.onContributionAdded();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Contribution added successfully'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString().replaceAll('Exception: ', '');
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final currencyFormatter = CurrencyFormatter.currency(decimalDigits: 0);

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
      ),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 500),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: colorScheme.primaryContainer,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(24),
                    topRight: Radius.circular(24),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: colorScheme.primary,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.add_circle_outline,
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
                            'Add Contribution',
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: colorScheme.onPrimaryContainer,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            widget.ppfBankName,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: colorScheme.onPrimaryContainer.withValues(alpha: 0.8),
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.close, color: colorScheme.onPrimaryContainer),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),
              // FY Status Card
              if (_fyStatus != null) ...[
                Container(
                  margin: const EdgeInsets.all(16),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: _fyStatus!.isNearLimit
                        ? Colors.orange.withValues(alpha: 0.1)
                        : colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: _fyStatus!.isNearLimit
                          ? Colors.orange.withValues(alpha: 0.3)
                          : colorScheme.outline.withValues(alpha: 0.2),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.info_outline,
                            size: 20,
                            color: _fyStatus!.isNearLimit ? Colors.orange : colorScheme.primary,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '${_fyStatus!.fyDisplayText} Status',
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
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
                                'Contributed',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: colorScheme.onSurface.withValues(alpha: 0.7),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                currencyFormatter.format(_fyStatus!.currentFYContribution),
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                'Remaining',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: colorScheme.onSurface.withValues(alpha: 0.7),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                currencyFormatter.format(_fyStatus!.remainingLimit),
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: _fyStatus!.isLimitReached
                                      ? Colors.red
                                      : _fyStatus!.isNearLimit
                                          ? Colors.orange
                                          : Colors.green,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      LinearProgressIndicator(
                        value: _fyStatus!.percentageUsed / 100,
                        backgroundColor: colorScheme.surfaceContainerHighest,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          _fyStatus!.isLimitReached
                              ? Colors.red
                              : _fyStatus!.isNearLimit
                                  ? Colors.orange
                                  : colorScheme.primary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${_fyStatus!.percentageUsed.toStringAsFixed(1)}% of ₹${currencyFormatter.format(_fyStatus!.fyLimit)} limit used',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurface.withValues(alpha: 0.6),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              // Form Content
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Contribution Date
                      Text(
                        'Contribution Date *',
                        style: theme.textTheme.labelLarge,
                      ),
                      const SizedBox(height: 8),
                      InkWell(
                        onTap: _selectDate,
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: colorScheme.outline.withValues(alpha: 0.5),
                            ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                _contributionDate != null
                                    ? DateFormat('dd MMM yyyy').format(_contributionDate!)
                                    : 'Select date',
                                style: theme.textTheme.bodyLarge?.copyWith(
                                  color: _contributionDate != null
                                      ? colorScheme.onSurface
                                      : colorScheme.onSurface.withValues(alpha: 0.5),
                                ),
                              ),
                              Icon(
                                Icons.calendar_today,
                                color: colorScheme.primary,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      // Amount
                      TextFormField(
                        controller: _amountController,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(RegExp(r'[\d,.]')),
                        ],
                        decoration: InputDecoration(
                          labelText: 'Amount *',
                          hintText: 'Enter amount',
                          prefixIcon: Icon(Icons.currency_rupee, color: colorScheme.primary),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter amount';
                          }
                          final amount = double.tryParse(value.replaceAll(',', ''));
                          if (amount == null || amount <= 0) {
                            return 'Please enter a valid amount';
                          }
                          if (amount < 500) {
                            return 'Minimum contribution is ₹500';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 24),
                      // Payment Reference
                      TextFormField(
                        controller: _paymentReferenceController,
                        decoration: InputDecoration(
                          labelText: 'Payment Reference (Optional)',
                          hintText: 'Transaction ID, UTR, etc.',
                          prefixIcon: Icon(Icons.receipt_long, color: colorScheme.primary),
                        ),
                      ),
                      const SizedBox(height: 24),
                      // Notes
                      TextFormField(
                        controller: _notesController,
                        maxLines: 3,
                        decoration: InputDecoration(
                          labelText: 'Notes (Optional)',
                          hintText: 'Add any notes',
                          prefixIcon: Icon(Icons.notes, color: colorScheme.primary),
                          alignLabelWithHint: true,
                        ),
                      ),
                      if (_error != null) ...[
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.red.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.red.withValues(alpha: 0.3)),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.error_outline, color: Colors.red, size: 20),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  _error!,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: Colors.red,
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
              // Footer Buttons
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(
                      color: colorScheme.outline.withValues(alpha: 0.2),
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _isLoading ? null : () => Navigator.pop(context),
                        child: const Text('Cancel'),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      flex: 2,
                      child: CommonAppButton(
                        type: CommonButtonType.primary,
                        text: _isLoading ? 'Adding...' : 'Add Contribution',
                        icon: Icons.add,
                        onPressed: _isLoading ? null : _submit,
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

