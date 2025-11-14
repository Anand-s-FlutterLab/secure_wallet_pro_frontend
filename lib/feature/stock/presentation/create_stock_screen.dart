import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:dio/dio.dart';
import 'package:intl/intl.dart';
import '../data/services/stock_api_service.dart';
import '../domain/models/stock_model.dart';
import '../domain/models/stock_summary_model.dart';
import '../../../shared/widgets/custom_buttons.dart';

class CreateStockScreen extends StatefulWidget {
  final StockModel? existingStock;
  final bool isEditMode;

  const CreateStockScreen({
    super.key,
    this.existingStock,
  }) : isEditMode = existingStock != null;

  @override
  State<CreateStockScreen> createState() => _CreateStockScreenState();
}

class _CreateStockScreenState extends State<CreateStockScreen> {
  final StockApiService _stockApiService = StockApiService();
  final _formKey = GlobalKey<FormState>();
  final _scrollController = ScrollController();

  final _stockSymbolController = TextEditingController();
  final _stockNameController = TextEditingController();
  final _exchangeController = TextEditingController();
  final _isinController = TextEditingController();
  final _brokerNameController = TextEditingController();
  final _brokerAccountNumberController = TextEditingController();
  final _dematAccountNumberController = TextEditingController();
  final _numberOfSharesController = TextEditingController();
  final _averagePurchasePriceController = TextEditingController();
  final _investmentNameController = TextEditingController();
  final _notesController = TextEditingController();

  DateTime? _purchaseDate;
  bool _isLoading = false;
  bool _isSearchingSymbol = false;
  List<SymbolSearchResult> _searchResults = [];
  bool _showSearchResults = false;

  @override
  void initState() {
    super.initState();
    if (widget.isEditMode && widget.existingStock != null) {
      _populateFieldsFromExistingStock(widget.existingStock!);
    }
  }

  void _populateFieldsFromExistingStock(StockModel stock) {
    _stockSymbolController.text = stock.stockSymbol;
    _stockNameController.text = stock.stockName ?? '';
    _exchangeController.text = stock.exchange ?? '';
    _isinController.text = stock.isin ?? '';
    _brokerNameController.text = stock.brokerName ?? '';
    _brokerAccountNumberController.text = stock.brokerAccountNumber ?? '';
    _dematAccountNumberController.text = stock.dematAccountNumber ?? '';
    _numberOfSharesController.text = stock.numberOfShares.toString();
    _averagePurchasePriceController.text = stock.averagePurchasePrice.toString();
    _investmentNameController.text = stock.investmentName;
    _notesController.text = stock.notes ?? '';
    _purchaseDate = stock.purchaseDate;
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _stockSymbolController.dispose();
    _stockNameController.dispose();
    _exchangeController.dispose();
    _isinController.dispose();
    _brokerNameController.dispose();
    _brokerAccountNumberController.dispose();
    _dematAccountNumberController.dispose();
    _numberOfSharesController.dispose();
    _averagePurchasePriceController.dispose();
    _investmentNameController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _searchSymbol(String query) async {
    if (query.length < 2) {
      setState(() {
        _showSearchResults = false;
        _searchResults = [];
      });
      return;
    }

    setState(() {
      _isSearchingSymbol = true;
      _showSearchResults = true;
    });

    try {
      final results = await _stockApiService.searchSymbol(query);
      if (mounted) {
        setState(() {
          _searchResults = results;
          _isSearchingSymbol = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isSearchingSymbol = false;
          _searchResults = [];
        });
      }
    }
  }

  void _selectSymbol(SymbolSearchResult result) {
    setState(() {
      _stockSymbolController.text = result.symbol;
      _stockNameController.text = result.name;
      _exchangeController.text = result.exchange ?? '';
      _showSearchResults = false;
      _searchResults = [];
    });
    FocusScope.of(context).unfocus();
  }

  Future<void> _validateSymbol() async {
    final symbol = _stockSymbolController.text.trim().toUpperCase();
    if (symbol.isEmpty) return;

    try {
      final isValid = await _stockApiService.validateSymbol(symbol);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(isValid
                ? 'Symbol is valid'
                : 'Symbol not found. Please verify.'),
            backgroundColor: isValid ? Colors.green : Colors.orange,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error validating symbol: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _selectPurchaseDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _purchaseDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );

    if (picked != null) {
      setState(() {
        _purchaseDate = picked;
      });
    }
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
        'stockSymbol': _stockSymbolController.text.trim().toUpperCase(),
        'numberOfShares': double.parse(_numberOfSharesController.text),
        'averagePurchasePrice': double.parse(_averagePurchasePriceController.text),
        if (_investmentNameController.text.isNotEmpty)
          'investmentName': _investmentNameController.text.trim(),
        if (_stockNameController.text.isNotEmpty)
          'stockName': _stockNameController.text.trim(),
        if (_exchangeController.text.isNotEmpty)
          'exchange': _exchangeController.text.trim(),
        if (_isinController.text.isNotEmpty) 'isin': _isinController.text.trim(),
        if (_brokerNameController.text.isNotEmpty)
          'brokerName': _brokerNameController.text.trim(),
        if (_brokerAccountNumberController.text.isNotEmpty)
          'brokerAccountNumber': _brokerAccountNumberController.text.trim(),
        if (_dematAccountNumberController.text.isNotEmpty)
          'dematAccountNumber': _dematAccountNumberController.text.trim(),
        if (_purchaseDate != null)
          'purchaseDate': DateFormat('yyyy-MM-dd').format(_purchaseDate!),
        if (_notesController.text.isNotEmpty)
          'notes': _notesController.text.trim(),
      };

      if (widget.isEditMode) {
        await _stockApiService.updateStock(widget.existingStock!.id, data);
      } else {
        await _stockApiService.createStock(data);
      }

      if (mounted) {
        Navigator.pop(context, true);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(widget.isEditMode
                ? 'Stock updated successfully'
                : 'Stock created successfully'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } on DioException catch (e) {
      if (mounted) {
        String errorMessage = widget.isEditMode
            ? 'Failed to update stock'
            : 'Failed to create stock';

        if (e.response != null) {
          final responseData = e.response!.data;
          if (responseData is Map && responseData['message'] != null) {
            errorMessage = responseData['message'];
          }
        }

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMessage),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Unexpected error: ${e.toString()}'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 4),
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
        elevation: 0,
        backgroundColor: Colors.transparent,
        title: Text(
          widget.isEditMode ? 'Edit Stock' : 'Add Stock',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: Stack(
        children: [
          Form(
            key: _formKey,
            child: SingleChildScrollView(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 20,
                children: [
                  _buildSectionHeader('Stock Symbol', Icons.label, theme, colorScheme),
                  Stack(
                    children: [
                      TextFormField(
                        controller: _stockSymbolController,
                        textCapitalization: TextCapitalization.characters,
                        decoration: InputDecoration(
                          labelText: 'Stock Symbol *',
                          hintText: 'e.g., AAPL, GOOGL',
                          prefixIcon: const Icon(Icons.label_outline),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Stock symbol is required';
                          }
                          return null;
                        },
                        onChanged: (value) {
                          if (value.length >= 2) {
                            _searchSymbol(value);
                          } else {
                            setState(() {
                              _showSearchResults = false;
                            });
                          }
                        },
                      ),
                      if (_showSearchResults)
                        Positioned(
                          top: 60,
                          left: 0,
                          right: 0,
                          child: Container(
                            constraints: const BoxConstraints(maxHeight: 200),
                            decoration: BoxDecoration(
                              color: colorScheme.surface,
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(
                                  color: colorScheme.shadow.withValues(alpha: 0.2),
                                  blurRadius: 8,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: _isSearchingSymbol
                                ? const Padding(
                                    padding: EdgeInsets.all(16),
                                    child: Center(child: CircularProgressIndicator()),
                                  )
                                : _searchResults.isEmpty
                                    ? Padding(
                                        padding: const EdgeInsets.all(16),
                                        child: Text(
                                          'No results found',
                                          style: theme.textTheme.bodyMedium?.copyWith(
                                            color: colorScheme.onSurface.withValues(alpha: 0.6),
                                          ),
                                        ),
                                      )
                                    : ListView.builder(
                                        shrinkWrap: true,
                                        itemCount: _searchResults.length,
                                        itemBuilder: (context, index) {
                                          final result = _searchResults[index];
                                          return ListTile(
                                            title: Text(result.symbol),
                                            subtitle: Text(result.name),
                                            trailing: result.exchange != null
                                                ? Text(
                                                    result.exchange!,
                                                    style: theme.textTheme.bodySmall,
                                                  )
                                                : null,
                                            onTap: () => _selectSymbol(result),
                                          );
                                        },
                                      ),
                          ),
                        ),
                    ],
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _validateSymbol,
                          icon: const Icon(Icons.verified_user, size: 18),
                          label: const Text('Validate'),
                        ),
                      ),
                    ],
                  ),

                  _buildSectionHeader('Stock Information', Icons.info, theme, colorScheme),
                  TextFormField(
                    controller: _stockNameController,
                    decoration: const InputDecoration(
                      labelText: 'Stock Name',
                      hintText: 'Company name',
                      prefixIcon: Icon(Icons.business),
                    ),
                  ),
                  TextFormField(
                    controller: _exchangeController,
                    decoration: const InputDecoration(
                      labelText: 'Exchange',
                      hintText: 'e.g., NASDAQ, NYSE',
                      prefixIcon: Icon(Icons.swap_horiz),
                    ),
                  ),
                  TextFormField(
                    controller: _isinController,
                    decoration: const InputDecoration(
                      labelText: 'ISIN',
                      hintText: 'International Securities Identification Number',
                      prefixIcon: Icon(Icons.numbers),
                    ),
                  ),

                  _buildSectionHeader('Investment Details', Icons.account_balance_wallet, theme, colorScheme),
                  TextFormField(
                    controller: _investmentNameController,
                    decoration: const InputDecoration(
                      labelText: 'Investment Name',
                      hintText: 'Custom name for this investment',
                      prefixIcon: Icon(Icons.label),
                    ),
                  ),
                  TextFormField(
                    controller: _numberOfSharesController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
                    ],
                    decoration: const InputDecoration(
                      labelText: 'Number of Shares *',
                      hintText: 'e.g., 10',
                      prefixIcon: Icon(Icons.numbers),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Number of shares is required';
                      }
                      final shares = double.tryParse(value);
                      if (shares == null || shares <= 0) {
                        return 'Enter a valid number of shares';
                      }
                      return null;
                    },
                  ),
                  TextFormField(
                    controller: _averagePurchasePriceController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
                    ],
                    decoration: const InputDecoration(
                      labelText: 'Average Purchase Price *',
                      hintText: 'e.g., 150.50',
                      prefixIcon: Icon(Icons.currency_rupee),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Average purchase price is required';
                      }
                      final price = double.tryParse(value);
                      if (price == null || price <= 0) {
                        return 'Enter a valid price';
                      }
                      return null;
                    },
                  ),
                  GestureDetector(
                    onTap: _selectPurchaseDate,
                    child: AbsorbPointer(
                      child: TextFormField(
                        controller: TextEditingController(
                          text: _purchaseDate != null
                              ? DateFormat('dd MMM yyyy').format(_purchaseDate!)
                              : '',
                        ),
                        decoration: InputDecoration(
                          labelText: 'Purchase Date',
                          hintText: 'Select purchase date',
                          prefixIcon: const Icon(Icons.calendar_today),
                          suffixIcon: const Icon(Icons.arrow_drop_down),
                        ),
                        validator: (value) {
                          if (_purchaseDate == null) {
                            return 'Please select purchase date';
                          }
                          return null;
                        },
                      ),
                    ),
                  ),

                  _buildSectionHeader('Broker Details (Optional)', Icons.business, theme, colorScheme),
                  TextFormField(
                    controller: _brokerNameController,
                    decoration: const InputDecoration(
                      labelText: 'Broker Name',
                      hintText: 'e.g., Zerodha, ICICI Direct',
                      prefixIcon: Icon(Icons.business_center),
                    ),
                  ),
                  TextFormField(
                    controller: _brokerAccountNumberController,
                    decoration: const InputDecoration(
                      labelText: 'Broker Account Number',
                      hintText: 'Your broker account number',
                      prefixIcon: Icon(Icons.account_circle),
                    ),
                  ),
                  TextFormField(
                    controller: _dematAccountNumberController,
                    decoration: const InputDecoration(
                      labelText: 'Demat Account Number',
                      hintText: 'Your demat account number',
                      prefixIcon: Icon(Icons.account_box),
                    ),
                  ),

                  _buildSectionHeader('Additional Information', Icons.notes, theme, colorScheme),
                  TextFormField(
                    controller: _notesController,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Notes',
                      hintText: 'Any additional notes',
                      prefixIcon: Icon(Icons.notes),
                    ),
                  ),

                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: colorScheme.surface,
                boxShadow: [
                  BoxShadow(
                    color: colorScheme.shadow.withValues(alpha: 0.1),
                    blurRadius: 8,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: CommonAppButton(
                type: CommonButtonType.primary,
                text: widget.isEditMode ? 'Update Stock' : 'Create Stock',
                onPressed: _isLoading ? null : _submitForm,
                isLoading: _isLoading,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(
    String title,
    IconData icon,
    ThemeData theme,
    ColorScheme colorScheme,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(icon, color: colorScheme.primary, size: 20),
          const SizedBox(width: 8),
          Text(
            title,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: colorScheme.primary,
            ),
          ),
        ],
      ),
    );
  }
}

