import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import '../data/services/jewelry_api_service.dart';
import '../domain/models/jewelry_valuation_model.dart';
import '../../../core/utils/currency_formatter.dart';

class JewelryValuationScreen extends StatefulWidget {
  const JewelryValuationScreen({super.key});

  @override
  State<JewelryValuationScreen> createState() => _JewelryValuationScreenState();
}

class _JewelryValuationScreenState extends State<JewelryValuationScreen> {
  final JewelryApiService _apiService = JewelryApiService();
  final _formKey = GlobalKey<FormState>();
  final _scrollController = ScrollController();

  // Form controllers
  String _selectedMetalType = 'gold';
  String? _selectedPurity;
  final _weightController = TextEditingController();
  final _wastageController = TextEditingController();
  String _makingChargesType = 'flat';
  final _makingChargesAmountController = TextEditingController();
  final _stonesValueController = TextEditingController();
  final _taxController = TextEditingController();
  String _priceUnit = 'gram';

  // State
  bool _isLoading = false;
  bool _isLoadingPrices = false;
  bool _isLoadingPurityOptions = false;
  JewelryValuationModel? _valuationResult;
  MetalPriceModel? _currentGoldPrice;
  MetalPriceModel? _currentSilverPrice;
  List<PurityOption> _goldPurityOptions = [];
  List<PurityOption> _silverPurityOptions = [];
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    await Future.wait([
      _loadPurityOptions('gold'),
      _loadPurityOptions('silver'),
      _loadCurrentPrices(),
    ]);
  }

  Future<void> _loadPurityOptions(String metalType) async {
    setState(() {
      _isLoadingPurityOptions = true;
    });

    try {
      final response = await _apiService.getPurityOptions(metalType);
      setState(() {
        if (metalType == 'gold') {
          _goldPurityOptions = response.options;
          if (_selectedMetalType == 'gold' && _goldPurityOptions.isNotEmpty) {
            _selectedPurity = _goldPurityOptions.first.value;
          }
        } else {
          _silverPurityOptions = response.options;
          if (_selectedMetalType == 'silver' && _silverPurityOptions.isNotEmpty) {
            _selectedPurity = _silverPurityOptions.first.value;
          }
        }
      });
    } catch (e) {
      // Handle error silently or show a snackbar
      debugPrint('Error loading purity options: $e');
    } finally {
      setState(() {
        _isLoadingPurityOptions = false;
      });
    }
  }

  Future<void> _loadCurrentPrices() async {
    setState(() {
      _isLoadingPrices = true;
    });

    try {
      final prices = await _apiService.getAllPrices(unit: _priceUnit, currency: 'INR');
      setState(() {
        _currentGoldPrice = prices.gold;
        _currentSilverPrice = prices.silver;
      });
    } catch (e) {
      debugPrint('Error loading prices: $e');
    } finally {
      setState(() {
        _isLoadingPrices = false;
      });
    }
  }

  Future<void> _calculateValuation() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _valuationResult = null;
    });

    try {
      final input = JewelryInput(
        metalType: _selectedMetalType,
        purity: _selectedPurity ?? '',
        weight: double.parse(_weightController.text.trim()),
        wastagePercent: _wastageController.text.trim().isEmpty
            ? null
            : double.parse(_wastageController.text.trim()),
        makingCharges: _makingChargesAmountController.text.trim().isEmpty
            ? null
            : MakingCharges(
                type: _makingChargesType,
                amount: double.parse(_makingChargesAmountController.text.trim()),
              ),
        additionalStonesValue: _stonesValueController.text.trim().isEmpty
            ? null
            : double.parse(_stonesValueController.text.trim()),
        taxPercent: _taxController.text.trim().isEmpty
            ? null
            : double.parse(_taxController.text.trim()),
        priceUnit: _priceUnit,
        currency: 'INR',
      );

      final result = await _apiService.calculateValuation(input);
      setState(() {
        _valuationResult = result;
      });

      // Scroll to results
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeOut,
        );
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString().replaceAll('Exception: ', '');
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _onMetalTypeChanged(String? value) {
    if (value == null) return;
    setState(() {
      _selectedMetalType = value;
      _selectedPurity = null;
    });
    _loadPurityOptions(value);
  }

  void _onPriceUnitChanged(String? value) {
    if (value == null) return;
    setState(() {
      _priceUnit = value;
    });
    _loadCurrentPrices();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _weightController.dispose();
    _wastageController.dispose();
    _makingChargesAmountController.dispose();
    _stonesValueController.dispose();
    _taxController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Jewelry Valuation'),
        elevation: 0,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          controller: _scrollController,
          padding: const EdgeInsets.all(16),
          children: [
            // Current Prices Card
            _buildCurrentPricesCard(),

            const SizedBox(height: 24),

            // Metal Type Selection
            _buildMetalTypeSelector(),

            const SizedBox(height: 16),

            // Purity Selection
            _buildPuritySelector(),

            const SizedBox(height: 16),

            // Weight Input
            _buildWeightInput(),

            const SizedBox(height: 16),

            // Price Unit Toggle
            _buildPriceUnitToggle(),

            const SizedBox(height: 24),

            // Optional Fields Section
            _buildOptionalFieldsSection(),

            const SizedBox(height: 24),

            // Calculate Button
            _buildCalculateButton(),

            const SizedBox(height: 24),

            // Error Message
            if (_errorMessage != null) _buildErrorMessage(),

            // Results Section
            if (_valuationResult != null) _buildResultsSection(),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildCurrentPricesCard() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Current Metal Prices',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (_isLoadingPrices)
                  const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                else
                  IconButton(
                    icon: const Icon(Icons.refresh),
                    onPressed: _loadCurrentPrices,
                    tooltip: 'Refresh Prices',
                  ),
              ],
            ),
            const SizedBox(height: 12),
            if (_currentGoldPrice != null)
              _buildPriceRow(
                'Gold',
                _currentGoldPrice!.price,
                _currentGoldPrice!.currency,
                _priceUnit,
                _currentGoldPrice!.isStale,
              ),
            if (_currentSilverPrice != null)
              _buildPriceRow(
                'Silver',
                _currentSilverPrice!.price,
                _currentSilverPrice!.currency,
                _priceUnit,
                _currentSilverPrice!.isStale,
              ),
            if (_currentGoldPrice == null && _currentSilverPrice == null && !_isLoadingPrices)
              const Text(
                'Unable to fetch prices. Please try again.',
                style: TextStyle(color: Colors.red),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildPriceRow(String metal, double price, String currency, String unit, bool isStale) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Text(
                metal,
                style: const TextStyle(fontWeight: FontWeight.w500),
              ),
              if (isStale) ...[
                const SizedBox(width: 8),
                const Icon(Icons.warning_amber, size: 16, color: Colors.orange),
                const Text(
                  'Stale',
                  style: TextStyle(fontSize: 12, color: Colors.orange),
                ),
              ],
            ],
          ),
            Text(
              '${CurrencyFormatter.format(price)} / $unit',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildMetalTypeSelector() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Metal Type *',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(
                  value: 'gold',
                  label: Text('Gold'),
                  icon: Icon(Icons.diamond),
                ),
                ButtonSegment(
                  value: 'silver',
                  label: Text('Silver'),
                  icon: Icon(Icons.circle),
                ),
              ],
              selected: {_selectedMetalType},
              onSelectionChanged: (Set<String> selection) {
                _onMetalTypeChanged(selection.first);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPuritySelector() {
    final options = _selectedMetalType == 'gold' ? _goldPurityOptions : _silverPurityOptions;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Purity *',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            if (_isLoadingPurityOptions)
              const Center(child: CircularProgressIndicator())
            else if (options.isEmpty)
              const Text('Loading purity options...', style: TextStyle(color: Colors.grey))
            else
              DropdownButtonFormField<String>(
                value: _selectedPurity,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: 'Select Purity',
                ),
                items: options.map((PurityOption option) {
                  return DropdownMenuItem<String>(
                    value: option.value,
                    child: Text('${option.label} (${option.percentage})'),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedPurity = value;
                  });
                },
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please select purity';
                  }
                  return null;
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildWeightInput() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: TextFormField(
          controller: _weightController,
          decoration: const InputDecoration(
            labelText: 'Weight (grams) *',
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.scale),
          ),
          keyboardType: TextInputType.numberWithOptions(decimal: true),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Please enter weight';
            }
            final weight = double.tryParse(value.trim());
            if (weight == null || weight <= 0) {
              return 'Weight must be greater than 0';
            }
            return null;
          },
        ),
      ),
    );
  }

  Widget _buildPriceUnitToggle() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Price Unit',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'gram', label: Text('Per Gram')),
                ButtonSegment(value: 'ounce', label: Text('Per Ounce')),
              ],
              selected: {_priceUnit},
              onSelectionChanged: (Set<String> selection) {
                _onPriceUnitChanged(selection.first);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOptionalFieldsSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Additional Details (Optional)',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 16),

            // Wastage %
            TextFormField(
              controller: _wastageController,
              decoration: const InputDecoration(
                labelText: 'Wastage %',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.percent),
                helperText: 'Percentage of metal value (0-100)',
              ),
              keyboardType: TextInputType.numberWithOptions(decimal: true),
              validator: (value) {
                if (value != null && value.trim().isNotEmpty) {
                  final wastage = double.tryParse(value.trim());
                  if (wastage == null || wastage < 0 || wastage > 100) {
                    return 'Wastage must be between 0 and 100';
                  }
                }
                return null;
              },
            ),

            const SizedBox(height: 16),

            // Making Charges
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: SegmentedButton<String>(
                    segments: const [
                      ButtonSegment(value: 'flat', label: Text('Flat')),
                      ButtonSegment(value: 'per_gram', label: Text('Per Gram')),
                    ],
                    selected: {_makingChargesType},
                    onSelectionChanged: (Set<String> selection) {
                      setState(() {
                        _makingChargesType = selection.first;
                      });
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 3,
                  child: TextFormField(
                    controller: _makingChargesAmountController,
                    decoration: InputDecoration(
                      labelText: 'Making Charges Amount',
                      border: const OutlineInputBorder(),
                      prefixIcon: const Icon(Icons.currency_rupee),
                      helperText: _makingChargesType == 'flat' ? 'Flat amount' : 'Per gram',
                    ),
                    keyboardType: TextInputType.numberWithOptions(decimal: true),
                    validator: (value) {
                      if (value != null && value.trim().isNotEmpty) {
                        final amount = double.tryParse(value.trim());
                        if (amount == null || amount < 0) {
                          return 'Amount must be positive';
                        }
                      }
                      return null;
                    },
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Additional Stones Value
            TextFormField(
              controller: _stonesValueController,
              decoration: const InputDecoration(
                labelText: 'Additional Stones Value',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.diamond_outlined),
                helperText: 'Value of diamonds/stones if any',
              ),
              keyboardType: TextInputType.numberWithOptions(decimal: true),
              validator: (value) {
                if (value != null && value.trim().isNotEmpty) {
                  final stones = double.tryParse(value.trim());
                  if (stones == null || stones < 0) {
                    return 'Stones value must be positive';
                  }
                }
                return null;
              },
            ),

            const SizedBox(height: 16),

            // Tax %
            TextFormField(
              controller: _taxController,
              decoration: const InputDecoration(
                labelText: 'Tax % (GST/VAT)',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.receipt),
                helperText: 'Tax percentage (0-100)',
              ),
              keyboardType: TextInputType.numberWithOptions(decimal: true),
              validator: (value) {
                if (value != null && value.trim().isNotEmpty) {
                  final tax = double.tryParse(value.trim());
                  if (tax == null || tax < 0 || tax > 100) {
                    return 'Tax must be between 0 and 100';
                  }
                }
                return null;
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCalculateButton() {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        onPressed: _isLoading ? null : _calculateValuation,
        style: ElevatedButton.styleFrom(
          backgroundColor: Theme.of(context).primaryColor,
          foregroundColor: Colors.white,
        ),
        child: _isLoading
            ? LoadingAnimationWidget.staggeredDotsWave(
                color: Colors.white,
                size: 30,
              )
            : const Text(
                'Calculate Valuation',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
      ),
    );
  }

  Widget _buildErrorMessage() {
    return Card(
      color: Colors.red.shade50,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.red),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                _errorMessage ?? 'An error occurred',
                style: const TextStyle(color: Colors.red),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultsSection() {
    if (_valuationResult == null) return const SizedBox.shrink();

    final breakdown = _valuationResult!.breakdown;

    return Card(
      elevation: 4,
      color: Theme.of(context).primaryColor.withOpacity(0.1),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.calculate, color: Theme.of(context).primaryColor),
                const SizedBox(width: 8),
                const Text(
                  'Valuation Results',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Final Value (Highlighted)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Theme.of(context).primaryColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  const Text(
                    'Final Jewelry Value',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    CurrencyFormatter.format(breakdown.total),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Breakdown
            const Text(
              'Breakdown',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),

            _buildBreakdownRow('Metal Value', breakdown.metalValue),
            if (breakdown.wastage > 0)
              _buildBreakdownRow('Wastage', breakdown.wastage),
            if (breakdown.makingCharges > 0)
              _buildBreakdownRow('Making Charges', breakdown.makingCharges),
            if (breakdown.stones > 0)
              _buildBreakdownRow('Stones Value', breakdown.stones),
            _buildBreakdownRow('Subtotal', breakdown.subtotal),
            if (breakdown.tax > 0)
              _buildBreakdownRow('Tax', breakdown.tax, isTax: true),

            const Divider(height: 32),

            // Metal Price Info
            if (_valuationResult!.metalPrice.isStale)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.orange.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.orange),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.warning_amber, color: Colors.orange, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Note: Prices may be stale. Please refresh for latest rates.',
                        style: TextStyle(
                          color: Colors.orange.shade900,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

            const SizedBox(height: 12),

            Text(
              'Calculated at: ${DateFormat('dd MMM yyyy, hh:mm a').format(_valuationResult!.calculatedAt)}',
              style: TextStyle(
                color: Colors.grey.shade600,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBreakdownRow(String label, double amount, {bool isTax = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 16,
              color: isTax ? Colors.red.shade700 : null,
              fontWeight: isTax ? FontWeight.bold : FontWeight.w500,
            ),
          ),
          Text(
            CurrencyFormatter.format(amount),
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: isTax ? Colors.red.shade700 : null,
            ),
          ),
        ],
      ),
    );
  }
}

