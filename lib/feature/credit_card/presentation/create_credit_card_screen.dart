import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../data/services/credit_card_api_service.dart';
import '../domain/models/credit_card_model.dart';
import '../../../shared/widgets/common_text_form_field.dart';
import '../../../core/utils/form_validators.dart';

class CreateCreditCardScreen extends StatefulWidget {
  final CreditCard? existingCard;
  final bool isEditMode;

  const CreateCreditCardScreen({
    super.key,
    this.existingCard,
  }) : isEditMode = existingCard != null;

  @override
  State<CreateCreditCardScreen> createState() => _CreateCreditCardScreenState();
}

class _CreateCreditCardScreenState extends State<CreateCreditCardScreen> {
  final CreditCardApiService _apiService = CreditCardApiService();
  final _formKey = GlobalKey<FormState>();
  final _scrollController = ScrollController();

  final _cardHolderNameController = TextEditingController();
  final _cardNumberController = TextEditingController();
  final _cvvController = TextEditingController();
  final _pinController = TextEditingController();
  final _creditLimitController = TextEditingController();
  final _availableCreditController = TextEditingController();
  final _currentBalanceController = TextEditingController();
  final _minimumPaymentDueController = TextEditingController();
  final _notesController = TextEditingController();
  final _bankNameCustomController = TextEditingController();

  String? _selectedBankName;
  String? _selectedCardType;
  String? _selectedCardNetwork;
  int? _selectedExpiryMonth;
  int? _selectedExpiryYear;
  int? _selectedBillingDate;
  int? _selectedPaymentDueDate;
  DateTime? _cardIssueDate;
  bool _isPrimary = false;
  bool _isActive = true;
  bool _isBlocked = false;
  bool _isLoading = false;
  bool _showCvv = false;
  bool _showPin = false;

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

  final List<String> _cardTypes = ['credit', 'debit', 'prepaid', 'virtual'];
  final List<String> _cardNetworks = ['visa', 'mastercard', 'rupay', 'amex', 'diners_club', 'discover', 'other'];
  final List<int> _months = List.generate(12, (index) => index + 1);
  final List<int> _years = List.generate(30, (index) => DateTime.now().year + index);
  final List<int> _days = List.generate(31, (index) => index + 1);

  @override
  void initState() {
    super.initState();
    if (widget.isEditMode && widget.existingCard != null) {
      _populateFieldsFromExisting(widget.existingCard!);
    }
    _creditLimitController.text = '0';
    _availableCreditController.text = '0';
    _currentBalanceController.text = '0';
    _minimumPaymentDueController.text = '0';
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _cardHolderNameController.dispose();
    _cardNumberController.dispose();
    _cvvController.dispose();
    _pinController.dispose();
    _creditLimitController.dispose();
    _availableCreditController.dispose();
    _currentBalanceController.dispose();
    _minimumPaymentDueController.dispose();
    _notesController.dispose();
    _bankNameCustomController.dispose();
    super.dispose();
  }

  void _populateFieldsFromExisting(CreditCard card) {
    _cardHolderNameController.text = card.cardHolderName;
    _cardNumberController.text = card.cardNumber ?? '';
    _cvvController.text = card.cvv ?? '';
    _pinController.text = card.pin ?? '';
    _selectedBankName = card.bankName;
    _bankNameCustomController.text = card.bankNameCustom ?? '';
    _selectedCardType = card.cardType;
    _selectedCardNetwork = card.cardNetwork;
    _selectedExpiryMonth = card.expiryMonth;
    _selectedExpiryYear = card.expiryYear;
    _creditLimitController.text = card.creditLimit.toString();
    _availableCreditController.text = card.availableCredit.toString();
    _currentBalanceController.text = card.currentBalance.toString();
    _minimumPaymentDueController.text = card.minimumPaymentDue.toString();
    _selectedBillingDate = card.billingDate;
    _selectedPaymentDueDate = card.paymentDueDate;
    _isPrimary = card.isPrimary;
    _isActive = card.isActive;
    _isBlocked = card.isBlocked;
    _cardIssueDate = card.cardIssueDate;
    _notesController.text = card.notes ?? '';
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final creditCard = CreditCard(
        id: widget.existingCard?.id ?? '',
        userId: widget.existingCard?.userId ?? '',
        cardHolderName: _cardHolderNameController.text.trim(),
        cardNumber: _cardNumberController.text.trim().replaceAll(RegExp(r'\s+'), ''),
        cvv: _cvvController.text.trim().isEmpty ? null : _cvvController.text.trim(),
        expiryMonth: _selectedExpiryMonth!,
        expiryYear: _selectedExpiryYear!,
        cardType: _selectedCardType!,
        cardNetwork: _selectedCardNetwork!,
        bankName: _selectedBankName!,
        bankNameCustom: _selectedBankName == 'other'
            ? _bankNameCustomController.text.trim()
            : null,
        creditLimit: double.tryParse(_creditLimitController.text) ?? 0.0,
        availableCredit: double.tryParse(_availableCreditController.text) ??
            double.tryParse(_creditLimitController.text) ?? 0.0,
        currentBalance: double.tryParse(_currentBalanceController.text) ?? 0.0,
        minimumPaymentDue: double.tryParse(_minimumPaymentDueController.text) ?? 0.0,
        billingDate: _selectedBillingDate,
        paymentDueDate: _selectedPaymentDueDate,
        isActive: _isActive,
        isPrimary: _isPrimary,
        isBlocked: _isBlocked,
        cardIssueDate: _cardIssueDate,
        pin: _pinController.text.trim().isEmpty ? null : _pinController.text.trim(),
        notes: _notesController.text.trim().isEmpty
            ? null
            : _notesController.text.trim(),
        tags: const [],
        createdAt: widget.existingCard?.createdAt ?? DateTime.now(),
        updatedAt: DateTime.now(),
      );

      if (widget.isEditMode) {
        final updateData = creditCard.toJson();
        await _apiService.updateCreditCard(creditCard.id, updateData);
      } else {
        await _apiService.createCreditCard(creditCard);
      }

      if (mounted) {
        Navigator.pop(context, true);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.isEditMode
                  ? 'Credit card updated successfully'
                  : 'Credit card created successfully',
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
      initialDate: _cardIssueDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        _cardIssueDate = picked;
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
          widget.isEditMode ? 'Edit Credit Card' : 'Add Credit Card',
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
              // Card Holder Information
              Text(
                'Card Holder Information',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 16),

              CommonTextFormField(
                controller: _cardHolderNameController,
                labelText: 'Card Holder Name *',
                hintText: 'Enter card holder name',
                validator: (value) => FormValidators.required(value, fieldName: 'Card holder name'),
              ),
              const SizedBox(height: 24),

              // Card Details
              Text(
                'Card Details',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 16),

              CommonTextFormField(
                controller: _cardNumberController,
                labelText: 'Card Number *',
                hintText: '1234 5678 9012 3456',
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Card number is required';
                  }
                  final cleaned = value.replaceAll(RegExp(r'\s+'), '');
                  if (cleaned.length < 13 || cleaned.length > 19) {
                    return 'Card number must be between 13 and 19 digits';
                  }
                  return null;
                },
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(19),
                  CardNumberFormatter(),
                ],
              ),
              const SizedBox(height: 16),

              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<int>(
                      value: _selectedExpiryMonth,
                      decoration: InputDecoration(
                        labelText: 'Expiry Month *',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      items: _months.map((month) {
                        return DropdownMenuItem<int>(
                          value: month,
                          child: Text(month.toString().padLeft(2, '0')),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          _selectedExpiryMonth = value;
                        });
                      },
                      validator: (value) {
                        if (value == null) {
                          return 'Expiry month is required';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DropdownButtonFormField<int>(
                      value: _selectedExpiryYear,
                      decoration: InputDecoration(
                        labelText: 'Expiry Year *',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      items: _years.map((year) {
                        return DropdownMenuItem<int>(
                          value: year,
                          child: Text(year.toString()),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          _selectedExpiryYear = value;
                        });
                      },
                      validator: (value) {
                        if (value == null) {
                          return 'Expiry year is required';
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              CommonTextFormField(
                controller: _cvvController,
                labelText: 'CVV (Optional)',
                hintText: '123',
                isPassword: !_showCvv,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(4),
                ],
                validator: (value) {
                  if (value != null && value.isNotEmpty) {
                    if (value.length < 3 || value.length > 4) {
                      return 'CVV must be 3 or 4 digits';
                    }
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),

              // Bank and Card Type
              Text(
                'Bank and Card Type',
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

              DropdownButtonFormField<String>(
                value: _selectedCardType,
                decoration: InputDecoration(
                  labelText: 'Card Type *',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                items: _cardTypes.map((type) {
                  return DropdownMenuItem<String>(
                    value: type,
                    child: Text(_formatCardType(type)),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedCardType = value;
                  });
                },
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Card type is required';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              DropdownButtonFormField<String>(
                value: _selectedCardNetwork,
                decoration: InputDecoration(
                  labelText: 'Card Network *',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                items: _cardNetworks.map((network) {
                  return DropdownMenuItem<String>(
                    value: network,
                    child: Text(_formatCardNetwork(network)),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedCardNetwork = value;
                  });
                },
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Card network is required';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),

              // Credit Information
              Text(
                'Credit Information',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _creditLimitController,
                decoration: InputDecoration(
                  labelText: 'Credit Limit',
                  hintText: '0.00',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                validator: (value) => FormValidators.number(
                  value,
                  fieldName: 'Credit limit',
                  min: 0,
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
                ],
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _availableCreditController,
                decoration: InputDecoration(
                  labelText: 'Available Credit',
                  hintText: '0.00',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                validator: (value) => FormValidators.number(
                  value,
                  fieldName: 'Available credit',
                  min: 0,
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
                ],
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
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
                controller: _minimumPaymentDueController,
                decoration: InputDecoration(
                  labelText: 'Minimum Payment Due',
                  hintText: '0.00',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                validator: (value) => FormValidators.number(
                  value,
                  fieldName: 'Minimum payment due',
                  min: 0,
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
                ],
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
              ),
              const SizedBox(height: 16),

              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<int>(
                      value: _selectedBillingDate,
                      decoration: InputDecoration(
                        labelText: 'Billing Date (Optional)',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      items: [
                        const DropdownMenuItem<int>(
                          value: null,
                          child: Text('Not set'),
                        ),
                        ..._days.map((day) {
                          return DropdownMenuItem<int>(
                            value: day,
                            child: Text('Day $day'),
                          );
                        }),
                      ],
                      onChanged: (value) {
                        setState(() {
                          _selectedBillingDate = value;
                        });
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DropdownButtonFormField<int>(
                      value: _selectedPaymentDueDate,
                      decoration: InputDecoration(
                        labelText: 'Payment Due Date (Optional)',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      items: [
                        const DropdownMenuItem<int>(
                          value: null,
                          child: Text('Not set'),
                        ),
                        ..._days.map((day) {
                          return DropdownMenuItem<int>(
                            value: day,
                            child: Text('Day $day'),
                          );
                        }),
                      ],
                      onChanged: (value) {
                        setState(() {
                          _selectedPaymentDueDate = value;
                        });
                      },
                    ),
                  ),
                ],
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

              InkWell(
                onTap: _selectDate,
                child: InputDecorator(
                  decoration: InputDecoration(
                    labelText: 'Card Issue Date (Optional)',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    suffixIcon: const Icon(Icons.calendar_today),
                  ),
                  child: Text(
                    _cardIssueDate != null
                        ? DateFormat('yyyy-MM-dd').format(_cardIssueDate!)
                        : 'Select date',
                    style: theme.textTheme.bodyLarge,
                  ),
                ),
              ),
              const SizedBox(height: 16),

              CommonTextFormField(
                controller: _pinController,
                labelText: 'PIN (Optional)',
                hintText: 'Enter PIN',
                isPassword: !_showPin,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(6),
                ],
                validator: (value) {
                  if (value != null && value.isNotEmpty) {
                    if (value.length != 4 && value.length != 6) {
                      return 'PIN must be 4 or 6 digits';
                    }
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              SwitchListTile(
                title: const Text('Set as Primary Card'),
                subtitle: const Text('Mark this as your primary credit card'),
                value: _isPrimary,
                onChanged: (value) {
                  setState(() {
                    _isPrimary = value;
                  });
                },
              ),

              SwitchListTile(
                title: const Text('Active Card'),
                subtitle: const Text('Card is currently active'),
                value: _isActive,
                onChanged: (value) {
                  setState(() {
                    _isActive = value;
                  });
                },
              ),

              SwitchListTile(
                title: const Text('Blocked Card'),
                subtitle: const Text('Card is currently blocked'),
                value: _isBlocked,
                onChanged: (value) {
                  setState(() {
                    _isBlocked = value;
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
                          widget.isEditMode ? 'Update Card' : 'Create Card',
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

  String _formatCardType(String cardType) {
    return cardType[0].toUpperCase() + cardType.substring(1);
  }

  String _formatCardNetwork(String network) {
    return network
        .split('_')
        .map((word) => word[0].toUpperCase() + word.substring(1))
        .join(' ');
  }
}

class CardNumberFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = newValue.text.replaceAll(RegExp(r'\s+'), '');
    final buffer = StringBuffer();
    for (int i = 0; i < text.length; i++) {
      if (i > 0 && i % 4 == 0) {
        buffer.write(' ');
      }
      buffer.write(text[i]);
    }
    return TextEditingValue(
      text: buffer.toString(),
      selection: TextSelection.collapsed(offset: buffer.length),
    );
  }
}

