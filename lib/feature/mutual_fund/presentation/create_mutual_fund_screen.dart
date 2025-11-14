import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:dio/dio.dart';
import 'package:intl/intl.dart';
import '../data/services/mutual_fund_api_service.dart';
import '../domain/models/mutual_fund_model.dart';
import '../../../shared/widgets/custom_buttons.dart';

class CreateMutualFundScreen extends StatefulWidget {
  final MutualFundModel? existingMutualFund;
  final bool isEditMode;

  const CreateMutualFundScreen({
    super.key,
    this.existingMutualFund,
  }) : isEditMode = existingMutualFund != null;

  @override
  State<CreateMutualFundScreen> createState() => _CreateMutualFundScreenState();
}

class _CreateMutualFundScreenState extends State<CreateMutualFundScreen> {
  final MutualFundApiService _mutualFundApiService = MutualFundApiService();
  final _formKey = GlobalKey<FormState>();
  final _scrollController = ScrollController();

  final _fundNameController = TextEditingController();
  final _fundCodeController = TextEditingController();
  final _isinController = TextEditingController();
  final _amfiCodeController = TextEditingController();
  final _amcNameController = TextEditingController();
  final _amcCodeController = TextEditingController();
  final _fundTypeController = TextEditingController();
  final _fundCategoryController = TextEditingController();
  final _brokerNameController = TextEditingController();
  final _distributorNameController = TextEditingController();
  final _folioNumberController = TextEditingController();
  final _brokerAccountNumberController = TextEditingController();
  final _numberOfUnitsController = TextEditingController();
  final _averagePurchaseNavController = TextEditingController();
  final _currentNavController = TextEditingController();
  final _investmentNameController = TextEditingController();
  final _notesController = TextEditingController();
  final _sipAmountController = TextEditingController();

  DateTime? _purchaseDate;
  bool _isLoading = false;
  bool _isSip = false;
  String? _sipFrequency;
  String? _dividendOption;
  bool _isFetchingNav = false;
  
  // SIP entries management
  List<Map<String, dynamic>> _sipEntries = [];
  
  // Controllers for new SIP entry
  final _newSipDateController = TextEditingController();
  final _newSipAmountController = TextEditingController();
  final _newSipUnitsController = TextEditingController();
  final _newSipNavController = TextEditingController();
  final _newSipNotesController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.isEditMode && widget.existingMutualFund != null) {
      _populateFieldsFromExistingMutualFund(widget.existingMutualFund!);
    }
  }

  void _populateFieldsFromExistingMutualFund(MutualFundModel mf) {
    _fundNameController.text = mf.fundName;
    _fundCodeController.text = mf.fundCode ?? '';
    _isinController.text = mf.isin ?? '';
    _amfiCodeController.text = mf.amfiCode ?? '';
    _amcNameController.text = mf.amcName ?? '';
    _amcCodeController.text = mf.amcCode ?? '';
    _fundTypeController.text = mf.fundType ?? '';
    _fundCategoryController.text = mf.fundCategory ?? '';
    _brokerNameController.text = mf.brokerName ?? '';
    _distributorNameController.text = mf.distributorName ?? '';
    _folioNumberController.text = mf.folioNumber ?? '';
    _brokerAccountNumberController.text = mf.brokerAccountNumber ?? '';
    _numberOfUnitsController.text = mf.numberOfUnits.toString();
    _averagePurchaseNavController.text = mf.averagePurchaseNav.toString();
    _currentNavController.text = mf.currentNav?.toString() ?? '';
    _investmentNameController.text = mf.investmentName;
    _notesController.text = mf.notes ?? '';
    _sipAmountController.text = mf.sipAmount?.toString() ?? '';
    _purchaseDate = mf.purchaseDate;
    _isSip = mf.isSip;
    _sipFrequency = mf.sipFrequency;
    _dividendOption = mf.dividendOption;
    
    // Populate SIP entries if available
    if (mf.isSip && mf.sipEntries != null && mf.sipEntries!.isNotEmpty) {
      _sipEntries = mf.sipEntries!.map((entry) => {
        'sipDate': entry.sipDate.toIso8601String().split('T')[0],
        'sipAmount': entry.sipAmount,
        'nav': entry.nav,
        'units': entry.units,
        'notes': entry.notes ?? '',
      }).toList();
      _calculateSipSummary();
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _fundNameController.dispose();
    _fundCodeController.dispose();
    _isinController.dispose();
    _amfiCodeController.dispose();
    _amcNameController.dispose();
    _amcCodeController.dispose();
    _fundTypeController.dispose();
    _fundCategoryController.dispose();
    _brokerNameController.dispose();
    _distributorNameController.dispose();
    _folioNumberController.dispose();
    _brokerAccountNumberController.dispose();
    _numberOfUnitsController.dispose();
    _averagePurchaseNavController.dispose();
    _currentNavController.dispose();
    _investmentNameController.dispose();
    _notesController.dispose();
    _sipAmountController.dispose();
    _newSipDateController.dispose();
    _newSipAmountController.dispose();
    _newSipUnitsController.dispose();
    _newSipNavController.dispose();
    _newSipNotesController.dispose();
    super.dispose();
  }

  Future<void> _fetchNavFromIsin() async {
    final isin = _isinController.text.trim();
    if (isin.isEmpty) {
      return;
    }

    setState(() {
      _isFetchingNav = true;
    });

    try {
      final navData = await _mutualFundApiService.getNavFromIsin(isin);
      if (mounted) {
        setState(() {
          // Prefill Fund Name
          if (navData['fundName'] != null && navData['fundName'].toString().isNotEmpty) {
            _fundNameController.text = navData['fundName'].toString();
          }
          
          // Prefill Current NAV
          if (navData['currentNav'] != null) {
            _currentNavController.text = navData['currentNav'].toString();
          }
          
          // Prefill AMFI Code (Scheme Code)
          if (navData['schemeCode'] != null && navData['schemeCode'].toString().isNotEmpty) {
            _amfiCodeController.text = navData['schemeCode'].toString();
          }
          
          // Show success message
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                navData['fundName'] != null
                    ? 'Fund details loaded: ${navData['fundName']}'
                    : 'NAV fetched successfully',
              ),
              backgroundColor: Colors.green,
              duration: const Duration(seconds: 2),
            ),
          );
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to fetch fund details: ${e.toString()}'),
            backgroundColor: Colors.orange,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isFetchingNav = false;
        });
      }
    }
  }
  
  void _addSipEntry() {
    DateTime? date;
    try {
      if (_newSipDateController.text.isNotEmpty) {
        date = DateFormat('dd MMM yyyy').parse(_newSipDateController.text);
      }
    } catch (e) {
      // Try alternative format
      try {
        date = DateTime.parse(_newSipDateController.text);
      } catch (e2) {
        date = null;
      }
    }
    
    final amount = double.tryParse(_newSipAmountController.text);
    final units = double.tryParse(_newSipUnitsController.text);
    final nav = double.tryParse(_newSipNavController.text);
    
    if (date == null || amount == null || amount <= 0 || units == null || units <= 0 || nav == null || nav <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter valid SIP date, investment amount, units, and purchased NAV'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    
    setState(() {
      _sipEntries.add({
        'sipDate': date!.toIso8601String().split('T')[0],
        'sipAmount': amount,
        'units': units,
        'nav': nav,
        'notes': _newSipNotesController.text.trim(),
      });
      
      // Clear form
      _newSipDateController.clear();
      _newSipAmountController.clear();
      _newSipUnitsController.clear();
      _newSipNavController.clear();
      _newSipNotesController.clear();
      
      // Calculate and update average NAV and units
      _calculateSipSummary();
    });
  }
  
  void _removeSipEntry(int index) {
    setState(() {
      _sipEntries.removeAt(index);
      _calculateSipSummary();
    });
  }
  
  void _calculateSipSummary() {
    if (_sipEntries.isEmpty) {
      _numberOfUnitsController.clear();
      _averagePurchaseNavController.clear();
      return;
    }
    
    double totalNavTimesUnits = 0;
    double totalUnits = 0;
    
    for (var entry in _sipEntries) {
      final nav = entry['nav'] as double;
      final units = entry['units'] as double;
      
      totalNavTimesUnits += nav * units;
      totalUnits += units;
    }
    
    if (totalUnits > 0) {
      final averageNav = totalNavTimesUnits / totalUnits;
      setState(() {
        _numberOfUnitsController.text = totalUnits.toStringAsFixed(4);
        _averagePurchaseNavController.text = averageNav.toStringAsFixed(2);
      });
      
      // Set purchase date to earliest SIP date
      DateTime? earliestDate;
      for (var entry in _sipEntries) {
        final date = DateTime.parse(entry['sipDate'] as String);
        if (earliestDate == null || date.isBefore(earliestDate)) {
          earliestDate = date;
        }
      }
      if (earliestDate != null) {
        _purchaseDate = earliestDate;
      }
    }
  }
  
  Future<void> _selectNewSipDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    
    if (picked != null) {
      setState(() {
        _newSipDateController.text = DateFormat('dd MMM yyyy').format(picked);
      });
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

    // Validate ISIN is provided
    if (_isinController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('ISIN is required'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Validate SIP entries if SIP is enabled
    if (_isSip) {
      if (_sipEntries.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please add at least one SIP entry'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final Map<String, dynamic> data = {
        'fundName': _fundNameController.text.trim(),
        'isin': _isinController.text.trim(), // ISIN is now mandatory
        'isSip': _isSip,
      };

      if (_investmentNameController.text.isNotEmpty) {
        data['investmentName'] = _investmentNameController.text.trim();
      }
      if (_fundCodeController.text.isNotEmpty) {
        data['fundCode'] = _fundCodeController.text.trim();
      }
      if (_amfiCodeController.text.isNotEmpty) {
        data['amfiCode'] = _amfiCodeController.text.trim();
      }
      if (_amcNameController.text.isNotEmpty) {
        data['amcName'] = _amcNameController.text.trim();
      }
      if (_amcCodeController.text.isNotEmpty) {
        data['amcCode'] = _amcCodeController.text.trim();
      }
      if (_fundTypeController.text.isNotEmpty) {
        data['fundType'] = _fundTypeController.text.trim();
      }
      if (_fundCategoryController.text.isNotEmpty) {
        data['fundCategory'] = _fundCategoryController.text.trim();
      }
      if (_brokerNameController.text.isNotEmpty) {
        data['brokerName'] = _brokerNameController.text.trim();
      }
      if (_distributorNameController.text.isNotEmpty) {
        data['distributorName'] = _distributorNameController.text.trim();
      }
      if (_folioNumberController.text.isNotEmpty) {
        data['folioNumber'] = _folioNumberController.text.trim();
      }
      if (_brokerAccountNumberController.text.isNotEmpty) {
        data['brokerAccountNumber'] = _brokerAccountNumberController.text.trim();
      }
      if (_currentNavController.text.isNotEmpty) {
        data['currentNav'] = double.parse(_currentNavController.text);
      }
      if (_purchaseDate != null) {
        data['purchaseDate'] = DateFormat('yyyy-MM-dd').format(_purchaseDate!);
      }
      if (_notesController.text.isNotEmpty) {
        data['notes'] = _notesController.text.trim();
      }
      if (_isSip && _sipFrequency != null) {
        data['sipFrequency'] = _sipFrequency;
      }
      if (_isSip && _sipEntries.isNotEmpty) {
        data['sipEntries'] = _sipEntries;
        // Calculate and include numberOfUnits and averagePurchaseNav from SIP entries
        if (_numberOfUnitsController.text.isNotEmpty) {
          data['numberOfUnits'] = double.parse(_numberOfUnitsController.text);
        }
        if (_averagePurchaseNavController.text.isNotEmpty) {
          data['averagePurchaseNav'] = double.parse(_averagePurchaseNavController.text);
        }
      } else if (!_isSip) {
        // For non-SIP, these are still required (backward compatibility)
        if (_numberOfUnitsController.text.isNotEmpty) {
          data['numberOfUnits'] = double.parse(_numberOfUnitsController.text);
        }
        if (_averagePurchaseNavController.text.isNotEmpty) {
          data['averagePurchaseNav'] = double.parse(_averagePurchaseNavController.text);
        }
      }
      if (_dividendOption != null) {
        data['dividendOption'] = _dividendOption;
      }

      if (widget.isEditMode) {
        await _mutualFundApiService.updateMutualFund(widget.existingMutualFund!.id, data);
      } else {
        await _mutualFundApiService.createMutualFund(data);
      }

      if (mounted) {
        Navigator.pop(context, true);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(widget.isEditMode
                ? 'Mutual fund updated successfully'
                : 'Mutual fund created successfully'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } on DioException catch (e) {
      if (mounted) {
        String errorMessage = widget.isEditMode
            ? 'Failed to update mutual fund'
            : 'Failed to create mutual fund';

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
          widget.isEditMode ? 'Edit Mutual Fund' : 'Add Mutual Fund',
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
                  _buildSectionHeader('Fund Information', Icons.info, theme, colorScheme),
                  TextFormField(
                    controller: _fundNameController,
                    decoration: const InputDecoration(
                      labelText: 'Fund Name *',
                      hintText: 'e.g., HDFC Equity Fund',
                      prefixIcon: Icon(Icons.account_balance),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Fund name is required';
                      }
                      return null;
                    },
                  ),
                  TextFormField(
                    controller: _fundCodeController,
                    decoration: const InputDecoration(
                      labelText: 'Fund Code',
                      hintText: 'Fund code',
                      prefixIcon: Icon(Icons.numbers),
                    ),
                  ),
                  TextFormField(
                    controller: _isinController,
                    decoration: InputDecoration(
                      labelText: 'ISIN *',
                      hintText: 'International Securities Identification Number',
                      prefixIcon: const Icon(Icons.qr_code),
                      suffixIcon: _isFetchingNav
                          ? const Padding(
                              padding: EdgeInsets.all(12.0),
                              child: SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              ),
                            )
                          : IconButton(
                              icon: const Icon(Icons.search),
                              onPressed: _fetchNavFromIsin,
                              tooltip: 'Fetch current NAV',
                            ),
                    ),
                    onChanged: (value) {
                      // Auto-fetch NAV when ISIN is entered (debounced)
                      if (value.trim().length >= 12) {
                        Future.delayed(const Duration(milliseconds: 800), () {
                          if (_isinController.text.trim() == value.trim()) {
                            _fetchNavFromIsin();
                          }
                        });
                      }
                    },
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'ISIN is required';
                      }
                      return null;
                    },
                  ),
                  if (_currentNavController.text.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: colorScheme.primaryContainer.withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: colorScheme.primary.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.info_outline, color: colorScheme.primary, size: 20),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Current NAV: ₹${_currentNavController.text}',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: colorScheme.primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  TextFormField(
                    controller: _amfiCodeController,
                    decoration: const InputDecoration(
                      labelText: 'AMFI Code',
                      hintText: 'AMFI code',
                      prefixIcon: Icon(Icons.code),
                    ),
                  ),
                  TextFormField(
                    controller: _amcNameController,
                    decoration: const InputDecoration(
                      labelText: 'AMC Name',
                      hintText: 'Asset Management Company name',
                      prefixIcon: Icon(Icons.business),
                    ),
                  ),
                  TextFormField(
                    controller: _amcCodeController,
                    decoration: const InputDecoration(
                      labelText: 'AMC Code',
                      hintText: 'AMC code',
                      prefixIcon: Icon(Icons.tag),
                    ),
                  ),
                  DropdownButtonFormField<String>(
                    value: _fundTypeController.text.isNotEmpty ? _fundTypeController.text : null,
                    decoration: const InputDecoration(
                      labelText: 'Fund Type',
                      hintText: 'Select fund type',
                      prefixIcon: Icon(Icons.category),
                    ),
                    items: const [
                      DropdownMenuItem(value: 'equity', child: Text('Equity')),
                      DropdownMenuItem(value: 'debt', child: Text('Debt')),
                      DropdownMenuItem(value: 'hybrid', child: Text('Hybrid')),
                      DropdownMenuItem(value: 'money_market', child: Text('Money Market')),
                      DropdownMenuItem(value: 'balanced', child: Text('Balanced')),
                      DropdownMenuItem(value: 'sectoral', child: Text('Sectoral')),
                      DropdownMenuItem(value: 'index', child: Text('Index')),
                      DropdownMenuItem(value: 'etf', child: Text('ETF')),
                      DropdownMenuItem(value: 'elss', child: Text('ELSS')),
                      DropdownMenuItem(value: 'others', child: Text('Others')),
                    ],
                    onChanged: (value) {
                      setState(() {
                        _fundTypeController.text = value ?? '';
                      });
                    },
                  ),
                  TextFormField(
                    controller: _fundCategoryController,
                    decoration: const InputDecoration(
                      labelText: 'Fund Category',
                      hintText: 'Fund category',
                      prefixIcon: Icon(Icons.label),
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
                  // Display calculated values from SIP entries (read-only)
                  if (_isSip && _sipEntries.isNotEmpty) ...[
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: colorScheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: colorScheme.outline.withValues(alpha: 0.2),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.calculate, color: colorScheme.primary, size: 20),
                              const SizedBox(width: 8),
                              Text(
                                'Calculated Summary',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: colorScheme.primary,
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
                                    'Total Units',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: colorScheme.onSurface.withValues(alpha: 0.6),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    _numberOfUnitsController.text.isEmpty 
                                        ? '0.0000' 
                                        : _numberOfUnitsController.text,
                                    style: theme.textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    'Average NAV',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: colorScheme.onSurface.withValues(alpha: 0.6),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    _averagePurchaseNavController.text.isEmpty 
                                        ? '₹0.00' 
                                        : '₹${_averagePurchaseNavController.text}',
                                    style: theme.textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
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

                  _buildSectionHeader('SIP Details (Optional)', Icons.repeat, theme, colorScheme),
                  SwitchListTile(
                    title: const Text('Is SIP Investment'),
                    subtitle: const Text('Enable to add multiple SIP entries'),
                    value: _isSip,
                    onChanged: (value) {
                      setState(() {
                        _isSip = value;
                        if (!value) {
                          _sipEntries.clear();
                          _calculateSipSummary();
                        }
                      });
                    },
                  ),
                  if (_isSip) ...[
                    DropdownButtonFormField<String>(
                      value: _sipFrequency,
                      decoration: const InputDecoration(
                        labelText: 'SIP Frequency',
                        prefixIcon: Icon(Icons.schedule),
                      ),
                      items: const [
                        DropdownMenuItem(value: 'weekly', child: Text('Weekly')),
                        DropdownMenuItem(value: 'monthly', child: Text('Monthly')),
                        DropdownMenuItem(value: 'quarterly', child: Text('Quarterly')),
                      ],
                      onChanged: (value) {
                        setState(() {
                          _sipFrequency = value;
                        });
                      },
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: colorScheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: colorScheme.outline.withValues(alpha: 0.2),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'SIP Entries',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              TextButton.icon(
                                onPressed: _addSipEntry,
                                icon: const Icon(Icons.add, size: 18),
                                label: const Text('Add Entry'),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          // New SIP entry form
                          Column(
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: GestureDetector(
                                      onTap: _selectNewSipDate,
                                      child: AbsorbPointer(
                                        child: TextFormField(
                                          controller: _newSipDateController,
                                          decoration: const InputDecoration(
                                            labelText: 'SIP Date *',
                                            hintText: 'Select date',
                                            prefixIcon: Icon(Icons.calendar_today, size: 18),
                                            isDense: true,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: TextFormField(
                                      controller: _newSipAmountController,
                                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                      inputFormatters: [
                                        FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
                                      ],
                                      decoration: const InputDecoration(
                                        labelText: 'Investment *',
                                        hintText: '₹',
                                        prefixIcon: Icon(Icons.currency_rupee, size: 18),
                                        isDense: true,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Expanded(
                                    child: TextFormField(
                                      controller: _newSipUnitsController,
                                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                      inputFormatters: [
                                        FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,4}')),
                                      ],
                                      decoration: const InputDecoration(
                                        labelText: 'Units Allocated *',
                                        hintText: 'Units',
                                        prefixIcon: Icon(Icons.numbers, size: 18),
                                        isDense: true,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: TextFormField(
                                      controller: _newSipNavController,
                                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                      inputFormatters: [
                                        FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
                                      ],
                                      decoration: const InputDecoration(
                                        labelText: 'Purchased NAV *',
                                        hintText: 'NAV',
                                        prefixIcon: Icon(Icons.trending_up, size: 18),
                                        isDense: true,
                                      ),
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.add_circle),
                                    onPressed: _addSipEntry,
                                    color: colorScheme.primary,
                                  ),
                                ],
                              ),
                            ],
                          ),
                          if (_sipEntries.isNotEmpty) ...[
                            const SizedBox(height: 16),
                            const Divider(),
                            const SizedBox(height: 8),
                            ..._sipEntries.asMap().entries.map((entry) {
                              final index = entry.key;
                              final sipEntry = entry.value;
                              final date = DateTime.parse(sipEntry['sipDate'] as String);
                              final amount = sipEntry['sipAmount'] as double;
                              final nav = sipEntry['nav'] as double;
                              final units = sipEntry['units'] as double;
                              
                              return Card(
                                margin: const EdgeInsets.only(bottom: 8),
                                child: ListTile(
                                  title: Text(
                                    DateFormat('dd MMM yyyy').format(date),
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  subtitle: Text(
                                    'Investment: ₹${amount.toStringAsFixed(2)} | Units: ${units.toStringAsFixed(4)} | NAV: ₹${nav.toStringAsFixed(2)}',
                                  ),
                                  trailing: IconButton(
                                    icon: const Icon(Icons.delete, color: Colors.red),
                                    onPressed: () => _removeSipEntry(index),
                                  ),
                                ),
                              );
                            }).toList(),
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: colorScheme.primaryContainer.withValues(alpha: 0.3),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Total Entries: ${_sipEntries.length}',
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Text(
                                    'Total Investment: ₹${_sipEntries.fold<double>(0, (sum, e) => sum + (e['sipAmount'] as double)).toStringAsFixed(2)}',
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      fontWeight: FontWeight.w600,
                                      color: colorScheme.primary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],

                  _buildSectionHeader('Broker/Distributor Details (Optional)', Icons.business, theme, colorScheme),
                  TextFormField(
                    controller: _brokerNameController,
                    decoration: const InputDecoration(
                      labelText: 'Broker Name',
                      hintText: 'e.g., Zerodha, Groww',
                      prefixIcon: Icon(Icons.business_center),
                    ),
                  ),
                  TextFormField(
                    controller: _distributorNameController,
                    decoration: const InputDecoration(
                      labelText: 'Distributor Name',
                      hintText: 'Distributor name',
                      prefixIcon: Icon(Icons.store),
                    ),
                  ),
                  TextFormField(
                    controller: _folioNumberController,
                    decoration: const InputDecoration(
                      labelText: 'Folio Number',
                      hintText: 'Folio number',
                      prefixIcon: Icon(Icons.numbers),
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

                  _buildSectionHeader('Dividend Information (Optional)', Icons.payments, theme, colorScheme),
                  DropdownButtonFormField<String>(
                    value: _dividendOption,
                    decoration: const InputDecoration(
                      labelText: 'Dividend Option',
                      prefixIcon: Icon(Icons.payments),
                    ),
                    items: const [
                      DropdownMenuItem(value: 'growth', child: Text('Growth')),
                      DropdownMenuItem(value: 'dividend', child: Text('Dividend')),
                      DropdownMenuItem(value: 'dividend_reinvestment', child: Text('Dividend Reinvestment')),
                    ],
                    onChanged: (value) {
                      setState(() {
                        _dividendOption = value;
                      });
                    },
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
                text: widget.isEditMode ? 'Update Mutual Fund' : 'Create Mutual Fund',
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

