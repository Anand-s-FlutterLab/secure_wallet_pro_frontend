import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../data/services/jewelry_api_service.dart';
import '../domain/models/jewelry_item_model.dart';
import '../../../shared/widgets/common_text_form_field.dart';
import '../../../core/utils/form_validators.dart';

class CreateJewelryItemScreen extends StatefulWidget {
  final JewelryItem? existingJewelry;
  final bool isEditMode;

  const CreateJewelryItemScreen({
    super.key,
    this.existingJewelry,
  }) : isEditMode = existingJewelry != null;

  @override
  State<CreateJewelryItemScreen> createState() => _CreateJewelryItemScreenState();
}

class _CreateJewelryItemScreenState extends State<CreateJewelryItemScreen> {
  final JewelryApiService _apiService = JewelryApiService();
  final _formKey = GlobalKey<FormState>();
  final _scrollController = ScrollController();

  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _weightController = TextEditingController();
  final _wastageController = TextEditingController();
  final _makingChargesAmountController = TextEditingController();
  final _stonesValueController = TextEditingController();
  final _taxController = TextEditingController();
  final _purchasePriceController = TextEditingController();
  final _purchaseLocationController = TextEditingController();
  final _notesController = TextEditingController();

  String _selectedMetalType = 'gold';
  String? _selectedPurity;
  String? _selectedJewelryType;
  String _makingChargesType = 'flat';
  DateTime? _purchaseDate;

  List<String> _goldPurityOptions = [];
  List<String> _silverPurityOptions = [];
  bool _isLoadingPurityOptions = false;
  bool _isLoading = false;

  final List<String> _jewelryTypes = [
    'necklace',
    'ring',
    'earring',
    'bracelet',
    'bangle',
    'chain',
    'pendant',
    'anklet',
    'nose_pin',
    'other',
  ];

  @override
  void initState() {
    super.initState();
    if (widget.isEditMode && widget.existingJewelry != null) {
      _populateFieldsFromExisting(widget.existingJewelry!);
    }
    _loadPurityOptions();
    _wastageController.text = '0';
    _makingChargesAmountController.text = '0';
    _stonesValueController.text = '0';
    _taxController.text = '0';
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _nameController.dispose();
    _descriptionController.dispose();
    _weightController.dispose();
    _wastageController.dispose();
    _makingChargesAmountController.dispose();
    _stonesValueController.dispose();
    _taxController.dispose();
    _purchasePriceController.dispose();
    _purchaseLocationController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _populateFieldsFromExisting(JewelryItem item) {
    _nameController.text = item.name;
    _descriptionController.text = item.description ?? '';
    _selectedMetalType = item.metalType;
    _selectedPurity = item.purity;
    _selectedJewelryType = item.jewelryType;
    _weightController.text = item.weightGrams.toString();
    _wastageController.text = item.wastagePercent.toString();
    _makingChargesType = item.makingChargesType;
    _makingChargesAmountController.text = item.makingChargesAmount.toString();
    _stonesValueController.text = item.additionalStonesValue.toString();
    _taxController.text = item.taxPercent.toString();
    _purchaseDate = item.purchaseDate;
    _purchasePriceController.text = item.purchasePrice?.toString() ?? '';
    _purchaseLocationController.text = item.purchaseLocation ?? '';
    _notesController.text = item.notes ?? '';
  }

  Future<void> _loadPurityOptions() async {
    setState(() {
      _isLoadingPurityOptions = true;
    });

    try {
      final goldOptions = await _apiService.getPurityOptions('gold');
      final silverOptions = await _apiService.getPurityOptions('silver');

      if (mounted) {
        setState(() {
          _goldPurityOptions = goldOptions.options.map((o) => o.value).toList();
          _silverPurityOptions = silverOptions.options.map((o) => o.value).toList();
          if (_selectedPurity == null) {
            _selectedPurity = _selectedMetalType == 'gold'
                ? (_goldPurityOptions.isNotEmpty ? _goldPurityOptions.first : null)
                : (_silverPurityOptions.isNotEmpty ? _silverPurityOptions.first : null);
          }
          _isLoadingPurityOptions = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoadingPurityOptions = false;
        });
      }
    }
  }

  Future<void> _selectPurchaseDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _purchaseDate ?? DateTime.now(),
      firstDate: DateTime(1900),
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
      final jewelryItem = JewelryItem(
        id: widget.existingJewelry?.id ?? '',
        userId: widget.existingJewelry?.userId ?? '',
        name: _nameController.text.trim(),
        description: _descriptionController.text.trim().isEmpty
            ? null
            : _descriptionController.text.trim(),
        jewelryType: _selectedJewelryType,
        metalType: _selectedMetalType,
        purity: _selectedPurity!,
        weightGrams: double.parse(_weightController.text),
        wastagePercent: double.tryParse(_wastageController.text) ?? 0.0,
        makingChargesType: _makingChargesType,
        makingChargesAmount: double.tryParse(_makingChargesAmountController.text) ?? 0.0,
        additionalStonesValue: double.tryParse(_stonesValueController.text) ?? 0.0,
        taxPercent: double.tryParse(_taxController.text) ?? 0.0,
        purchaseDate: _purchaseDate,
        purchasePrice: _purchasePriceController.text.trim().isEmpty
            ? null
            : double.tryParse(_purchasePriceController.text),
        purchaseLocation: _purchaseLocationController.text.trim().isEmpty
            ? null
            : _purchaseLocationController.text.trim(),
        notes: _notesController.text.trim().isEmpty
            ? null
            : _notesController.text.trim(),
        createdAt: widget.existingJewelry?.createdAt ?? DateTime.now(),
        updatedAt: DateTime.now(),
      );

      if (widget.isEditMode) {
        final updateData = jewelryItem.toJson();
        await _apiService.updateJewelryItem(jewelryItem.id, updateData);
      } else {
        await _apiService.createJewelryItem(jewelryItem);
      }

      if (mounted) {
        Navigator.pop(context, true);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.isEditMode
                  ? 'Jewelry item updated successfully'
                  : 'Jewelry item created successfully',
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        title: Text(
          widget.isEditMode ? 'Edit Jewelry Item' : 'Add Jewelry Item',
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
              // Basic Information
              Text(
                'Basic Information',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 16),

              CommonTextFormField(
                controller: _nameController,
                labelText: 'Name *',
                hintText: 'e.g., Gold Necklace',
                validator: (value) => FormValidators.required(value, fieldName: 'Name'),
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(
                  labelText: 'Description (Optional)',
                  hintText: 'Enter description',
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 16),

              DropdownButtonFormField<String>(
                value: _selectedJewelryType,
                decoration: const InputDecoration(
                  labelText: 'Jewelry Type (Optional)',
                ),
                items: [
                  const DropdownMenuItem<String>(
                    value: null,
                    child: Text('Select type'),
                  ),
                  ..._jewelryTypes.map((type) {
                    return DropdownMenuItem<String>(
                      value: type,
                      child: Text(type.replaceAll('_', ' ').toUpperCase()),
                    );
                  }),
                ],
                onChanged: (value) {
                  setState(() {
                    _selectedJewelryType = value;
                  });
                },
              ),
              const SizedBox(height: 24),

              // Metal Details
              Text(
                'Metal Details',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 16),

              DropdownButtonFormField<String>(
                value: _selectedMetalType,
                decoration: const InputDecoration(
                  labelText: 'Metal Type *',
                ),
                items: const [
                  DropdownMenuItem(value: 'gold', child: Text('GOLD')),
                  DropdownMenuItem(value: 'silver', child: Text('SILVER')),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      _selectedMetalType = value;
                      _selectedPurity = null;
                    });
                    _loadPurityOptions();
                  }
                },
              ),
              const SizedBox(height: 16),

              if (_isLoadingPurityOptions)
                const Center(child: CircularProgressIndicator())
              else
                DropdownButtonFormField<String>(
                  value: _selectedPurity,
                  decoration: const InputDecoration(
                    labelText: 'Purity *',
                  ),
                  items: (_selectedMetalType == 'gold'
                          ? _goldPurityOptions
                          : _silverPurityOptions)
                      .map((purity) {
                    return DropdownMenuItem<String>(
                      value: purity,
                      child: Text(purity.toUpperCase()),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedPurity = value;
                    });
                  },
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Purity is required';
                    }
                    return null;
                  },
                ),
              const SizedBox(height: 16),

              CommonTextFormField(
                controller: _weightController,
                labelText: 'Weight (grams) *',
                hintText: 'e.g., 10.5',
                validator: (value) => FormValidators.number(
                  value,
                  fieldName: 'Weight',
                  min: 0.01,
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,3}')),
                ],
              ),
              const SizedBox(height: 24),

              // Valuation Details
              Text(
                'Valuation Details',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 16),

              CommonTextFormField(
                controller: _wastageController,
                labelText: 'Wastage (%)',
                hintText: 'e.g., 5',
                validator: (value) {
                  if (value != null && value.isNotEmpty) {
                    final wastage = double.tryParse(value);
                    if (wastage == null || wastage < 0 || wastage > 100) {
                      return 'Wastage must be between 0 and 100';
                    }
                  }
                  return null;
                },
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
                ],
              ),
              const SizedBox(height: 16),

              DropdownButtonFormField<String>(
                value: _makingChargesType,
                decoration: const InputDecoration(
                  labelText: 'Making Charges Type',
                ),
                items: const [
                  DropdownMenuItem(value: 'flat', child: Text('Flat')),
                  DropdownMenuItem(value: 'per_gram', child: Text('Per Gram')),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      _makingChargesType = value;
                    });
                  }
                },
              ),
              const SizedBox(height: 16),

              CommonTextFormField(
                controller: _makingChargesAmountController,
                labelText: 'Making Charges Amount',
                hintText: 'e.g., 1000',
                validator: (value) {
                  if (value != null && value.isNotEmpty) {
                    final amount = double.tryParse(value);
                    if (amount == null || amount < 0) {
                      return 'Amount must be positive';
                    }
                  }
                  return null;
                },
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
                ],
              ),
              const SizedBox(height: 16),

              CommonTextFormField(
                controller: _stonesValueController,
                labelText: 'Additional Stones Value',
                hintText: 'e.g., 5000',
                validator: (value) {
                  if (value != null && value.isNotEmpty) {
                    final amount = double.tryParse(value);
                    if (amount == null || amount < 0) {
                      return 'Value must be positive';
                    }
                  }
                  return null;
                },
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
                ],
              ),
              const SizedBox(height: 16),

              CommonTextFormField(
                controller: _taxController,
                labelText: 'Tax (%)',
                hintText: 'e.g., 3',
                validator: (value) {
                  if (value != null && value.isNotEmpty) {
                    final tax = double.tryParse(value);
                    if (tax == null || tax < 0 || tax > 100) {
                      return 'Tax must be between 0 and 100';
                    }
                  }
                  return null;
                },
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
                ],
              ),
              const SizedBox(height: 24),

              // Purchase Details
              Text(
                'Purchase Details (Optional)',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 16),

              GestureDetector(
                onTap: _selectPurchaseDate,
                child: AbsorbPointer(
                  child: CommonTextFormField(
                    controller: TextEditingController(
                      text: _purchaseDate != null
                          ? DateFormat('dd MMM yyyy').format(_purchaseDate!)
                          : '',
                    ),
                    labelText: 'Purchase Date',
                    hintText: 'Select date',
                    isOptional: true,
                  ),
                ),
              ),
              const SizedBox(height: 16),

              CommonTextFormField(
                controller: _purchasePriceController,
                labelText: 'Purchase Price',
                hintText: 'e.g., 50000',
                isOptional: true,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
                ],
              ),
              const SizedBox(height: 16),

              CommonTextFormField(
                controller: _purchaseLocationController,
                labelText: 'Purchase Location',
                hintText: 'e.g., Tanishq, Mumbai',
                isOptional: true,
              ),
              const SizedBox(height: 24),

              // Notes
              TextFormField(
                controller: _notesController,
                decoration: const InputDecoration(
                  labelText: 'Notes (Optional)',
                  hintText: 'Enter any additional notes',
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 32),

              // Submit Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _submitForm,
                  child: _isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(widget.isEditMode ? 'Update Jewelry Item' : 'Create Jewelry Item'),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

