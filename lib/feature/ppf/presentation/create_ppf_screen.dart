import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../data/services/ppf_api_service.dart';
import '../domain/models/ppf_model.dart';
import '../../../shared/widgets/custom_buttons.dart';
import '../../../shared/widgets/common_text_form_field.dart';

class CreatePPFScreen extends StatefulWidget {
  final PPFModel? existingPPF;

  const CreatePPFScreen({
    super.key,
    this.existingPPF,
  });

  @override
  State<CreatePPFScreen> createState() => _CreatePPFScreenState();
}

class _CreatePPFScreenState extends State<CreatePPFScreen> {
  final PPFApiService _ppfApiService = PPFApiService();
  final _formKey = GlobalKey<FormState>();

  // Form Controllers
  final _initialDepositAmountController = TextEditingController();
  final _annualDepositController = TextEditingController();
  final _interestRateController = TextEditingController();
  final _durationYearsController = TextEditingController();
  final _nomineeNameController = TextEditingController();
  final _bankNameController = TextEditingController();

  DateTime? _initialDepositDate;
  bool _isLoading = false;
  bool _isEditMode = false;

  @override
  void initState() {
    super.initState();
    _isEditMode = widget.existingPPF != null;
    if (_isEditMode && widget.existingPPF != null) {
      _populateFieldsFromExistingPPF(widget.existingPPF!);
    } else {
      // Set defaults
      _interestRateController.text = '7.1';
      _durationYearsController.text = '15';
    }
  }

  void _populateFieldsFromExistingPPF(PPFModel ppf) {
    _initialDepositDate = ppf.initialDepositDate;
    _initialDepositAmountController.text = ppf.initialDepositAmount.toString();
    _annualDepositController.text = ppf.annualDeposit.toString();
    _interestRateController.text = ppf.interestRate.toString();
    _durationYearsController.text = ppf.durationYears.toString();
    _nomineeNameController.text = ppf.nomineeName ?? '';
    _bankNameController.text = ppf.bankName ?? '';
  }

  @override
  void dispose() {
    _initialDepositAmountController.dispose();
    _annualDepositController.dispose();
    _interestRateController.dispose();
    _durationYearsController.dispose();
    _nomineeNameController.dispose();
    _bankNameController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _initialDepositDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
      helpText: 'Select Initial Deposit Date',
    );
    if (picked != null && picked != _initialDepositDate) {
      setState(() {
        _initialDepositDate = picked;
      });
    }
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_initialDepositDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select initial deposit date'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final initialDepositDate = _initialDepositDate!.toIso8601String();
      final initialDepositAmount = double.parse(_initialDepositAmountController.text);
      final annualDeposit = double.parse(_annualDepositController.text);
      final interestRate = double.parse(_interestRateController.text);
      final durationYears = int.parse(_durationYearsController.text);
      final nomineeName = _nomineeNameController.text.trim().isEmpty
          ? null
          : _nomineeNameController.text.trim();
      final bankName = _bankNameController.text.trim().isEmpty
          ? null
          : _bankNameController.text.trim();

      if (_isEditMode && widget.existingPPF != null) {
        await _ppfApiService.updatePPF(
          widget.existingPPF!.id,
          {
            'initialDepositDate': initialDepositDate,
            'initialDepositAmount': initialDepositAmount,
            'annualDeposit': annualDeposit,
            'interestRate': interestRate,
            'durationYears': durationYears,
            if (nomineeName != null) 'nomineeName': nomineeName,
            if (bankName != null) 'bankName': bankName,
          },
        );
      } else {
        await _ppfApiService.createPPF(
          initialDepositDate: initialDepositDate,
          initialDepositAmount: initialDepositAmount,
          annualDeposit: annualDeposit,
          interestRate: interestRate,
          durationYears: durationYears,
          nomineeName: nomineeName,
          bankName: bankName,
        );
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_isEditMode
                ? 'PPF account updated successfully'
                : 'PPF account created successfully'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditMode ? 'Edit PPF Account' : 'Add PPF Account'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Initial Deposit Date
              Text(
                'Initial Deposit Date *',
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
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _initialDepositDate != null
                            ? DateFormat('dd MMM yyyy').format(_initialDepositDate!)
                            : 'Select date',
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: _initialDepositDate != null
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
              // Initial Deposit Amount
              CommonTextFormField(
                labelText: 'Initial Deposit Amount *',
                controller: _initialDepositAmountController,
                hintText: 'Enter initial deposit amount',
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Initial deposit amount is required';
                  }
                  final amount = double.tryParse(value);
                  if (amount == null || amount < 0) {
                    return 'Please enter a valid amount';
                  }
                  return null;
                },
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
                ],
              ),
              const SizedBox(height: 16),
              // Annual Deposit
              CommonTextFormField(
                labelText: 'Annual Deposit *',
                controller: _annualDepositController,
                hintText: 'Enter annual deposit amount',
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Annual deposit is required';
                  }
                  final amount = double.tryParse(value);
                  if (amount == null || amount < 0) {
                    return 'Please enter a valid amount';
                  }
                  return null;
                },
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
                ],
              ),
              const SizedBox(height: 16),
              // Interest Rate
              CommonTextFormField(
                labelText: 'Interest Rate (%) *',
                controller: _interestRateController,
                hintText: 'Enter interest rate (default: 7.1%)',
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Interest rate is required';
                  }
                  final rate = double.tryParse(value);
                  if (rate == null || rate < 0 || rate > 100) {
                    return 'Please enter a valid interest rate (0-100)';
                  }
                  return null;
                },
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
                ],
              ),
              const SizedBox(height: 16),
              // Duration Years
              CommonTextFormField(
                labelText: 'Duration (Years) *',
                controller: _durationYearsController,
                hintText: 'Enter duration in years (default: 15)',
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Duration is required';
                  }
                  final years = int.tryParse(value);
                  if (years == null || years < 1 || years > 50) {
                    return 'Please enter a valid duration (1-50 years)';
                  }
                  return null;
                },
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                ],
              ),
              const SizedBox(height: 16),
              // Nominee Name (Optional)
              CommonTextFormField(
                labelText: 'Nominee Name (Optional)',
                controller: _nomineeNameController,
                hintText: 'Enter nominee name',
                isOptional: true,
              ),
              const SizedBox(height: 16),
              // Bank Name (Optional)
              CommonTextFormField(
                labelText: 'Bank Name (Optional)',
                controller: _bankNameController,
                hintText: 'Enter bank name',
                isOptional: true,
              ),
              const SizedBox(height: 32),
              // Submit Button
              CommonAppButton(
                type: CommonButtonType.primary,
                text: _isEditMode ? 'Update PPF Account' : 'Create PPF Account',
                icon: _isEditMode ? Icons.update : Icons.add,
                onPressed: _isLoading ? null : _submitForm,
                isLoading: _isLoading,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

