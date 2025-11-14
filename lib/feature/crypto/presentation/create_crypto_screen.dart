import 'package:flutter/material.dart';
import '../data/services/crypto_api_service.dart';
import '../domain/models/crypto_model.dart';
import '../../../shared/widgets/custom_buttons.dart';

class CreateCryptoScreen extends StatefulWidget {
  final CryptoModel? existingCrypto;
  final bool isEditMode;

  const CreateCryptoScreen({
    super.key,
    this.existingCrypto,
  }) : isEditMode = existingCrypto != null;

  @override
  State<CreateCryptoScreen> createState() => _CreateCryptoScreenState();
}

class _CreateCryptoScreenState extends State<CreateCryptoScreen> {
  final CryptoApiService _cryptoApiService = CryptoApiService();
  final _formKey = GlobalKey<FormState>();
  final _scrollController = ScrollController();

  final _cryptoSymbolController = TextEditingController();
  final _cryptoNameController = TextEditingController();
  final _exchangeController = TextEditingController();
  final _walletAddressController = TextEditingController();
  final _walletTypeController = TextEditingController();
  final _exchangeNameController = TextEditingController();
  final _quantityController = TextEditingController();
  final _averagePurchasePriceController = TextEditingController();
  final _investmentNameController = TextEditingController();
  final _notesController = TextEditingController();

  DateTime? _purchaseDate;
  bool _isLoading = false;
  bool _isFetchingPrice = false;
  double? _currentMarketPrice;
  String? _currentPriceError;

  @override
  void initState() {
    super.initState();
    if (widget.isEditMode && widget.existingCrypto != null) {
      _populateFieldsFromExistingCrypto(widget.existingCrypto!);
    } else {
      _purchaseDate = DateTime.now();
      // Listen to symbol changes to fetch price
      _cryptoSymbolController.addListener(_onSymbolChanged);
    }
  }

  void _onSymbolChanged() async {
    final symbol = _cryptoSymbolController.text.trim().toUpperCase();
    if (symbol.isEmpty || symbol.length < 2) {
      setState(() {
        _currentMarketPrice = null;
        _currentPriceError = null;
      });
      return;
    }

    // Debounce: wait 1 second after user stops typing
    await Future.delayed(const Duration(seconds: 1));
    
    if (_cryptoSymbolController.text.trim().toUpperCase() != symbol) {
      return; // User continued typing
    }

    setState(() {
      _isFetchingPrice = true;
      _currentPriceError = null;
    });

    try {
      // We'll need to create a method to fetch price from backend
      // For now, we'll update prices after creation
      // The backend will fetch the price automatically
      setState(() {
        _isFetchingPrice = false;
      });
    } catch (e) {
      setState(() {
        _isFetchingPrice = false;
        _currentPriceError = 'Could not fetch price';
      });
    }
  }

  void _populateFieldsFromExistingCrypto(CryptoModel crypto) {
    _cryptoSymbolController.text = crypto.cryptoSymbol;
    _cryptoNameController.text = crypto.cryptoName ?? '';
    _exchangeController.text = crypto.exchange ?? '';
    _walletAddressController.text = crypto.walletAddress ?? '';
    _walletTypeController.text = crypto.walletType ?? '';
    _exchangeNameController.text = crypto.exchangeName ?? '';
    _quantityController.text = crypto.quantity.toString();
    _averagePurchasePriceController.text = crypto.averagePurchasePrice.toString();
    _investmentNameController.text = crypto.investmentName;
    _notesController.text = crypto.notes ?? '';
    _purchaseDate = crypto.purchaseDate;
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _cryptoSymbolController.dispose();
    _cryptoNameController.dispose();
    _exchangeController.dispose();
    _walletAddressController.dispose();
    _walletTypeController.dispose();
    _exchangeNameController.dispose();
    _quantityController.dispose();
    _averagePurchasePriceController.dispose();
    _investmentNameController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final data = {
        'cryptoSymbol': _cryptoSymbolController.text.trim().toUpperCase(),
        'cryptoName': _cryptoNameController.text.trim().isEmpty
            ? null
            : _cryptoNameController.text.trim(),
        'exchange': _exchangeController.text.trim().isEmpty
            ? null
            : _exchangeController.text.trim(),
        'walletAddress': _walletAddressController.text.trim().isEmpty
            ? null
            : _walletAddressController.text.trim(),
        'walletType': _walletTypeController.text.trim().isEmpty
            ? null
            : _walletTypeController.text.trim(),
        'exchangeName': _exchangeNameController.text.trim().isEmpty
            ? null
            : _exchangeNameController.text.trim(),
        'quantity': double.parse(_quantityController.text.trim()),
        'averagePurchasePrice': double.parse(_averagePurchasePriceController.text.trim()),
        'investmentName': _investmentNameController.text.trim().isEmpty
            ? null
            : _investmentNameController.text.trim(),
        'purchaseDate': _purchaseDate?.toIso8601String().split('T')[0],
        'notes': _notesController.text.trim().isEmpty
            ? null
            : _notesController.text.trim(),
      };

      if (widget.isEditMode && widget.existingCrypto != null) {
        await _cryptoApiService.updateCrypto(widget.existingCrypto!.id, data);
      } else {
        await _cryptoApiService.createCrypto(data);
      }

      if (mounted) {
        Navigator.pop(context, true);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(widget.isEditMode
                ? 'Cryptocurrency updated successfully'
                : 'Cryptocurrency added successfully'),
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
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _purchaseDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != _purchaseDate) {
      setState(() {
        _purchaseDate = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEditMode ? 'Edit Cryptocurrency' : 'Add Cryptocurrency'),
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          controller: _scrollController,
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 16,
            children: [
              TextFormField(
                controller: _cryptoSymbolController,
                decoration: InputDecoration(
                  labelText: 'Crypto Symbol *',
                  hintText: 'BTC, ETH, etc.',
                  prefixIcon: const Icon(Icons.currency_bitcoin),
                  suffixIcon: _isFetchingPrice
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: Padding(
                            padding: EdgeInsets.all(12.0),
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        )
                      : null,
                ),
                textCapitalization: TextCapitalization.characters,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Crypto symbol is required';
                  }
                  return null;
                },
              ),
              if (_currentMarketPrice != null && !widget.isEditMode)
                Container(
                  padding: const EdgeInsets.all(12),
                  margin: const EdgeInsets.only(bottom: 8),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primaryContainer.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: theme.colorScheme.primary.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.info_outline,
                        size: 20,
                        color: theme.colorScheme.primary,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Current Market Price: \$${_currentMarketPrice!.toStringAsFixed(2)}',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onPrimaryContainer,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              if (_currentPriceError != null && !widget.isEditMode)
                Container(
                  padding: const EdgeInsets.all(12),
                  margin: const EdgeInsets.only(bottom: 8),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.errorContainer.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.error_outline,
                        size: 20,
                        color: theme.colorScheme.error,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _currentPriceError!,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onErrorContainer,
                          ),
                        ),
                      ),
                    ],
                  ),
              ),
              TextFormField(
                controller: _cryptoNameController,
                decoration: const InputDecoration(
                  labelText: 'Crypto Name',
                  hintText: 'Bitcoin, Ethereum, etc.',
                  prefixIcon: Icon(Icons.label),
                ),
              ),
              TextFormField(
                controller: _quantityController,
                decoration: const InputDecoration(
                  labelText: 'Quantity *',
                  hintText: '0.00000000',
                  prefixIcon: Icon(Icons.numbers),
                ),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Quantity is required';
                  }
                  final quantity = double.tryParse(value.trim());
                  if (quantity == null || quantity <= 0) {
                    return 'Quantity must be greater than 0';
                  }
                  return null;
                },
              ),
              TextFormField(
                controller: _averagePurchasePriceController,
                decoration: const InputDecoration(
                  labelText: 'Average Purchase Price *',
                  hintText: '0.00',
                  prefixIcon: Icon(Icons.attach_money),
                ),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Average purchase price is required';
                  }
                  final price = double.tryParse(value.trim());
                  if (price == null || price <= 0) {
                    return 'Price must be greater than 0';
                  }
                  return null;
                },
              ),
              TextFormField(
                controller: _exchangeNameController,
                decoration: const InputDecoration(
                  labelText: 'Exchange Name',
                  hintText: 'Binance, Coinbase, etc.',
                  prefixIcon: Icon(Icons.account_balance),
                ),
              ),
              TextFormField(
                controller: _walletTypeController,
                decoration: const InputDecoration(
                  labelText: 'Wallet Type',
                  hintText: 'exchange, hardware, software, paper',
                  prefixIcon: Icon(Icons.wallet),
                ),
              ),
              TextFormField(
                controller: _walletAddressController,
                decoration: const InputDecoration(
                  labelText: 'Wallet Address',
                  hintText: 'Wallet address (optional)',
                  prefixIcon: Icon(Icons.qr_code),
                ),
              ),
              TextFormField(
                controller: _investmentNameController,
                decoration: const InputDecoration(
                  labelText: 'Investment Name',
                  hintText: 'Custom name for this investment',
                  prefixIcon: Icon(Icons.business),
                ),
              ),
              InkWell(
                onTap: _selectDate,
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Purchase Date *',
                    prefixIcon: Icon(Icons.calendar_today),
                  ),
                  child: Text(
                    _purchaseDate != null
                        ? '${_purchaseDate!.day}/${_purchaseDate!.month}/${_purchaseDate!.year}'
                        : 'Select date',
                    style: theme.textTheme.bodyLarge,
                  ),
                ),
              ),
              TextFormField(
                controller: _notesController,
                decoration: const InputDecoration(
                  labelText: 'Notes',
                  hintText: 'Additional notes (optional)',
                  prefixIcon: Icon(Icons.note),
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 24),
              CommonAppButton(
                type: CommonButtonType.primary,
                text: widget.isEditMode ? 'Update Cryptocurrency' : 'Add Cryptocurrency',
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

