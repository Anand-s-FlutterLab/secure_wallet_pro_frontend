import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../data/services/bank_account_api_service.dart';
import '../domain/models/bank_account_model.dart';
import '../../../shared/widgets/common_text_form_field.dart';
import '../../../core/utils/form_validators.dart';

class CreateBankAccountScreen extends StatefulWidget {
  final BankAccount? existingAccount;
  final bool isEditMode;

  const CreateBankAccountScreen({
    super.key,
    this.existingAccount,
  }) : isEditMode = existingAccount != null;

  @override
  State<CreateBankAccountScreen> createState() => _CreateBankAccountScreenState();
}

class _CreateBankAccountScreenState extends State<CreateBankAccountScreen> {
  final BankAccountApiService _apiService = BankAccountApiService();
  final _formKey = GlobalKey<FormState>();
  final _scrollController = ScrollController();

  final _accountHolderNameController = TextEditingController();
  final _accountNumberController = TextEditingController();
  final _ifscCodeController = TextEditingController();
  final _branchNameController = TextEditingController();
  final _branchAddressController = TextEditingController();
  final _branchCodeController = TextEditingController();
  final _currentBalanceController = TextEditingController();
  final _availableBalanceController = TextEditingController();
  final _minimumBalanceController = TextEditingController();
  final _notesController = TextEditingController();
  final _bankNameCustomController = TextEditingController();
  final _accountTypeCustomController = TextEditingController();

  String? _selectedBankName;
  String? _selectedAccountType;
  DateTime? _accountOpeningDate;
  bool _isPrimary = false;
  bool _isActive = true;
  bool _isLoading = false;

  final List<String> _bankNames = [
    'state_bank_of_india',
    'hdfc_bank',
    'icici_bank',
    'axis_bank',
    'kotak_mahindra_bank',
    'punjab_national_bank',
    'bank_of_baroda',
    'union_bank_of_india',
    'indian_bank',
    'canara_bank',
    'indian_overseas_bank',
    'central_bank_of_india',
    'idbi_bank',
    'yes_bank',
    'federal_bank',
    'south_indian_bank',
    'karur_vyasa_bank',
    'dcb_bank',
    'rbl_bank',
    'bandhan_bank',
    'other',
  ];

  final List<String> _accountTypes = [
    'savings',
    'current',
    'salary',
    'fixed_deposit',
    'recurring_deposit',
    'nro',
    'nre',
    'fcnr',
    'other',
  ];

  @override
  void initState() {
    super.initState();
    if (widget.isEditMode && widget.existingAccount != null) {
      _populateFieldsFromExisting(widget.existingAccount!);
    }
    _currentBalanceController.text = '0';
    _availableBalanceController.text = '0';
    _minimumBalanceController.text = '0';
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _accountHolderNameController.dispose();
    _accountNumberController.dispose();
    _ifscCodeController.dispose();
    _branchNameController.dispose();
    _branchAddressController.dispose();
    _branchCodeController.dispose();
    _currentBalanceController.dispose();
    _availableBalanceController.dispose();
    _minimumBalanceController.dispose();
    _notesController.dispose();
    _bankNameCustomController.dispose();
    _accountTypeCustomController.dispose();
    super.dispose();
  }

  void _populateFieldsFromExisting(BankAccount account) {
    _accountHolderNameController.text = account.accountHolderName;
    _accountNumberController.text = account.accountNumber ?? '';
    _ifscCodeController.text = account.ifscCode;
    _selectedBankName = account.bankName;
    _bankNameCustomController.text = account.bankNameCustom ?? '';
    _branchNameController.text = account.branchName ?? '';
    _branchAddressController.text = account.branchAddress ?? '';
    _branchCodeController.text = account.branchCode ?? '';
    _selectedAccountType = account.accountType;
    _accountTypeCustomController.text = account.accountTypeCustom ?? '';
    _currentBalanceController.text = account.currentBalance.toString();
    _availableBalanceController.text = account.availableBalance.toString();
    _minimumBalanceController.text = account.minimumBalance.toString();
    _isPrimary = account.isPrimary;
    _isActive = account.isActive;
    _accountOpeningDate = account.accountOpeningDate;
    _notesController.text = account.notes ?? '';
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final bankAccount = BankAccount(
        id: widget.existingAccount?.id ?? '',
        userId: widget.existingAccount?.userId ?? '',
        accountHolderName: _accountHolderNameController.text.trim(),
        accountNumber: _accountNumberController.text.trim(),
        ifscCode: _ifscCodeController.text.trim().toUpperCase(),
        bankName: _selectedBankName!,
        bankNameCustom: _selectedBankName == 'other' 
            ? _bankNameCustomController.text.trim()
            : null,
        branchName: _branchNameController.text.trim().isEmpty
            ? null
            : _branchNameController.text.trim(),
        branchAddress: _branchAddressController.text.trim().isEmpty
            ? null
            : _branchAddressController.text.trim(),
        branchCode: _branchCodeController.text.trim().isEmpty
            ? null
            : _branchCodeController.text.trim(),
        accountType: _selectedAccountType!,
        accountTypeCustom: _selectedAccountType == 'other'
            ? _accountTypeCustomController.text.trim()
            : null,
        currentBalance: double.tryParse(_currentBalanceController.text) ?? 0.0,
        availableBalance: double.tryParse(_availableBalanceController.text) ?? 
                          double.tryParse(_currentBalanceController.text) ?? 0.0,
        minimumBalance: double.tryParse(_minimumBalanceController.text) ?? 0.0,
        isActive: _isActive,
        isPrimary: _isPrimary,
        accountOpeningDate: _accountOpeningDate,
        notes: _notesController.text.trim().isEmpty
            ? null
            : _notesController.text.trim(),
        tags: const [],
        createdAt: widget.existingAccount?.createdAt ?? DateTime.now(),
        updatedAt: DateTime.now(),
      );

      if (widget.isEditMode) {
        final updateData = bankAccount.toJson();
        await _apiService.updateBankAccount(bankAccount.id, updateData);
      } else {
        await _apiService.createBankAccount(bankAccount);
      }

      if (mounted) {
        Navigator.pop(context, true);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.isEditMode
                  ? 'Bank account updated successfully'
                  : 'Bank account created successfully',
            ),
            backgroundColor: Colors.green,
          ),
        );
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

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _accountOpeningDate ?? DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        _accountOpeningDate = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        title: Text(
          widget.isEditMode ? 'Edit Bank Account' : 'Add Bank Account',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          controller: _scrollController,
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Account Holder Information
              Text(
                'Account Holder Information',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 16),

              CommonTextFormField(
                controller: _accountHolderNameController,
                labelText: 'Account Holder Name *',
                hintText: 'Enter account holder name',
                validator: (value) => FormValidators.required(value, fieldName: 'Account holder name'),
              ),
              const SizedBox(height: 24),

              // Bank Details
              Text(
                'Bank Details',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 16),

              DropdownButtonFormField<String>(
                value: _selectedBankName,
                decoration: InputDecoration(
                  labelText: 'Bank Name *',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                items: _bankNames.map((bank) {
                  return DropdownMenuItem<String>(
                    value: bank,
                    child: Text(_formatBankName(bank)),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedBankName = value;
                    if (value != 'other') {
                      _bankNameCustomController.clear();
                    }
                  });
                },
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Bank name is required';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              if (_selectedBankName == 'other')
                CommonTextFormField(
                  controller: _bankNameCustomController,
                  labelText: 'Custom Bank Name *',
                  hintText: 'Enter bank name',
                  validator: (value) {
                    if (_selectedBankName == 'other' && (value == null || value.trim().isEmpty)) {
                      return 'Custom bank name is required';
                    }
                    return null;
                  },
                ),
              if (_selectedBankName == 'other') const SizedBox(height: 16),

              CommonTextFormField(
                controller: _branchNameController,
                labelText: 'Branch Name (Optional)',
                hintText: 'Enter branch name',
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _branchAddressController,
                decoration: InputDecoration(
                  labelText: 'Branch Address (Optional)',
                  hintText: 'Enter branch address',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 16),

              CommonTextFormField(
                controller: _branchCodeController,
                labelText: 'Branch Code (Optional)',
                hintText: 'Enter branch code',
              ),
              const SizedBox(height: 24),

              // Account Details
              Text(
                'Account Details',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 16),

              CommonTextFormField(
                controller: _accountNumberController,
                labelText: 'Account Number *',
                hintText: 'Enter account number',
                validator: (value) => FormValidators.required(value, fieldName: 'Account number'),
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                ],
              ),
              const SizedBox(height: 16),

              CommonTextFormField(
                controller: _ifscCodeController,
                labelText: 'IFSC Code *',
                hintText: 'e.g., HDFC0000001',
                validator: FormValidators.ifscCode,
                inputFormatters: [
                  UpperCaseTextFormatter(),
                  LengthLimitingTextInputFormatter(11),
                ],
              ),
              const SizedBox(height: 16),

              DropdownButtonFormField<String>(
                value: _selectedAccountType,
                decoration: InputDecoration(
                  labelText: 'Account Type *',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                items: _accountTypes.map((type) {
                  return DropdownMenuItem<String>(
                    value: type,
                    child: Text(_formatAccountType(type)),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedAccountType = value;
                    if (value != 'other') {
                      _accountTypeCustomController.clear();
                    }
                  });
                },
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Account type is required';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              if (_selectedAccountType == 'other')
                CommonTextFormField(
                  controller: _accountTypeCustomController,
                  labelText: 'Custom Account Type *',
                  hintText: 'Enter account type',
                  validator: (value) {
                    if (_selectedAccountType == 'other' && (value == null || value.trim().isEmpty)) {
                      return 'Custom account type is required';
                    }
                    return null;
                  },
                ),
              if (_selectedAccountType == 'other') const SizedBox(height: 16),

              InkWell(
                onTap: _selectDate,
                child: InputDecorator(
                  decoration: InputDecoration(
                    labelText: 'Account Opening Date (Optional)',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    suffixIcon: const Icon(Icons.calendar_today),
                  ),
                  child: Text(
                    _accountOpeningDate != null
                        ? DateFormat('yyyy-MM-dd').format(_accountOpeningDate!)
                        : 'Select date',
                    style: theme.textTheme.bodyLarge,
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Balance Information
              Text(
                'Balance Information',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _currentBalanceController,
                decoration: InputDecoration(
                  labelText: 'Current Balance',
                  hintText: '0.00',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                validator: (value) => FormValidators.number(
                  value,
                  fieldName: 'Current balance',
                  min: 0,
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
                ],
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _availableBalanceController,
                decoration: InputDecoration(
                  labelText: 'Available Balance',
                  hintText: '0.00',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                validator: (value) => FormValidators.number(
                  value,
                  fieldName: 'Available balance',
                  min: 0,
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
                ],
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _minimumBalanceController,
                decoration: InputDecoration(
                  labelText: 'Minimum Balance',
                  hintText: '0.00',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                validator: (value) => FormValidators.number(
                  value,
                  fieldName: 'Minimum balance',
                  min: 0,
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
                ],
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
              ),
              const SizedBox(height: 24),

              // Additional Settings
              Text(
                'Additional Settings',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 16),

              SwitchListTile(
                title: const Text('Set as Primary Account'),
                subtitle: const Text('Mark this as your primary bank account'),
                value: _isPrimary,
                onChanged: (value) {
                  setState(() {
                    _isPrimary = value;
                  });
                },
              ),

              SwitchListTile(
                title: const Text('Active Account'),
                subtitle: const Text('Account is currently active'),
                value: _isActive,
                onChanged: (value) {
                  setState(() {
                    _isActive = value;
                  });
                },
              ),
              const SizedBox(height: 24),

              // Notes
              TextFormField(
                controller: _notesController,
                decoration: InputDecoration(
                  labelText: 'Notes (Optional)',
                  hintText: 'Add any additional notes',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 32),

              // Submit Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _submitForm,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(
                          widget.isEditMode ? 'Update Account' : 'Create Account',
                          style: const TextStyle(fontSize: 16),
                        ),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  String _formatBankName(String bankName) {
    return bankName
        .split('_')
        .map((word) => word[0].toUpperCase() + word.substring(1))
        .join(' ');
  }

  String _formatAccountType(String accountType) {
    return accountType
        .split('_')
        .map((word) => word[0].toUpperCase() + word.substring(1))
        .join(' ');
  }
}

class UpperCaseTextFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    return TextEditingValue(
      text: newValue.text.toUpperCase(),
      selection: newValue.selection,
    );
  }
}

