import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:intl/intl.dart';
import '../data/services/nsc_api_service.dart';
import '../domain/models/nsc_model.dart';
import '../../../shared/widgets/custom_buttons.dart';
import '../../../shared/widgets/common_text_form_field.dart';
import '../../../core/utils/form_validators.dart';

class CreateNSCScreen extends StatefulWidget {
  final NSCModel? existingNSC;
  final bool isEditMode;

  const CreateNSCScreen({
    super.key,
    this.existingNSC,
  }) : isEditMode = existingNSC != null;

  @override
  State<CreateNSCScreen> createState() => _CreateNSCScreenState();
}

class _CreateNSCScreenState extends State<CreateNSCScreen>
    with SingleTickerProviderStateMixin {
  final NSCApiService _nscApiService = NSCApiService();
  final _formKey = GlobalKey<FormState>();
  final _pageController = PageController();
  late AnimationController _animationController;

  final _investmentNameController = TextEditingController();
  final _certificateNumberController = TextEditingController();
  final _postOfficeNameController = TextEditingController();
  final _postOfficeCodeController = TextEditingController();
  final _postOfficeAddressController = TextEditingController();
  final _districtController = TextEditingController();
  final _stateController = TextEditingController();
  final _pinCodeController = TextEditingController();
  final _principalAmountController = TextEditingController();
  final _interestRateController = TextEditingController();
  final _tenureYearsController = TextEditingController();
  final _maturityAmountController = TextEditingController();
  final _nomineeNameController = TextEditingController();
  final _nomineeRelationshipController = TextEditingController();
  final _nomineeSharePercentageController = TextEditingController();
  final _specialInstructionsController = TextEditingController();

  bool _prematureWithdrawalAllowed = false;
  DateTime? _purchaseDate;
  List<PlatformFile> _selectedFiles = [];
  int _currentStep = 0;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _animationController.forward();

    if (widget.isEditMode && widget.existingNSC != null) {
      _populateFieldsFromExistingNSC(widget.existingNSC!);
    }

    _principalAmountController.addListener(_calculateMaturity);
    _interestRateController.addListener(_calculateMaturity);
    _tenureYearsController.addListener(_calculateMaturity);
    _nomineeSharePercentageController.text = '100';
  }

  void _populateFieldsFromExistingNSC(NSCModel nsc) {
    _investmentNameController.text = nsc.investmentName;
    _certificateNumberController.text = nsc.certificateNumber;
    _postOfficeNameController.text = nsc.postOfficeName;
    _postOfficeCodeController.text = nsc.postOfficeCode ?? '';
    _postOfficeAddressController.text = nsc.postOfficeAddress ?? '';
    _districtController.text = nsc.district ?? '';
    _stateController.text = nsc.state ?? '';
    _pinCodeController.text = nsc.pinCode ?? '';
    _principalAmountController.text = nsc.principalAmount.toString();
    _interestRateController.text = nsc.interestRate.toString();
    _tenureYearsController.text = nsc.tenureYears.toString();
    _maturityAmountController.text = nsc.maturityAmount.toString();
    _nomineeNameController.text = nsc.nomineeName ?? '';
    _nomineeRelationshipController.text = nsc.nomineeRelationship ?? '';
    _nomineeSharePercentageController.text = nsc.nomineeSharePercentage.toString();
    _specialInstructionsController.text = nsc.specialInstructions ?? '';
    _prematureWithdrawalAllowed = nsc.prematureWithdrawalAllowed;
    _purchaseDate = nsc.purchaseDate;
  }

  @override
  void dispose() {
    _animationController.dispose();
    _pageController.dispose();
    _investmentNameController.dispose();
    _certificateNumberController.dispose();
    _postOfficeNameController.dispose();
    _postOfficeCodeController.dispose();
    _postOfficeAddressController.dispose();
    _districtController.dispose();
    _stateController.dispose();
    _pinCodeController.dispose();
    _principalAmountController.dispose();
    _interestRateController.dispose();
    _tenureYearsController.dispose();
    _maturityAmountController.dispose();
    _nomineeNameController.dispose();
    _nomineeRelationshipController.dispose();
    _nomineeSharePercentageController.dispose();
    _specialInstructionsController.dispose();
    super.dispose();
  }

  void _calculateMaturity() {
    final principal = double.tryParse(_principalAmountController.text);
    final rate = double.tryParse(_interestRateController.text);
    final tenure = int.tryParse(_tenureYearsController.text);

    if (principal != null && rate != null && tenure != null && tenure > 0) {
      try {
        _nscApiService.calculateMaturity(
          principalAmount: principal,
          interestRate: rate,
          tenureYears: tenure,
        ).then((result) {
          if (mounted) {
            final maturityAmount = result['maturityAmount'] as double?;
            if (maturityAmount != null) {
              setState(() {
                _maturityAmountController.text = maturityAmount.toStringAsFixed(2);
              });
            }
          }
        });
      } catch (e) {
        final rateDecimal = rate / 100;
        final maturityAmount = principal * (1 + rateDecimal) * tenure;
        if (mounted) {
          setState(() {
            _maturityAmountController.text = maturityAmount.toStringAsFixed(2);
          });
        }
      }
    }
  }

  Future<void> _pickFiles() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        allowMultiple: true,
        type: FileType.custom,
        allowedExtensions: ['jpg', 'jpeg', 'png', 'pdf'],
      );

      if (result != null) {
        setState(() {
          _selectedFiles.addAll(result.files);
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error picking files: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _removeFile(int index) {
    setState(() {
      _selectedFiles.removeAt(index);
    });
  }

  Future<void> _deleteExistingDocument(String documentId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Document'),
        content: const Text('Are you sure you want to delete this document? This action cannot be undone.'),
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

    if (confirmed != true) return;

    try {
      await _nscApiService.deleteDocument(widget.existingNSC!.id, documentId);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Document deleted successfully'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to delete document: ${e.toString()}'),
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

  void _nextStep() {
    if (_validateCurrentStep()) {
      if (_currentStep < 3) {
        setState(() {
          _currentStep++;
        });
        _pageController.nextPage(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        );
      } else {
        _submitForm();
      }
    }
  }

  void _previousStep() {
    if (_currentStep > 0) {
      setState(() {
        _currentStep--;
      });
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  bool _validateCurrentStep() {
    if (!_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fix all errors before continuing'),
          backgroundColor: Colors.red,
          duration: Duration(seconds: 2),
        ),
      );
      return false;
    }

    switch (_currentStep) {
      case 0:
        return _validatePostOfficeDetailsStep();
      case 1:
        return _validateInvestmentDetailsStep();
      case 2:
        return true;
      case 3:
        return true;
      default:
        return false;
    }
  }

  bool _validatePostOfficeDetailsStep() {
    if (_investmentNameController.text.trim().isEmpty) {
      _showError('Investment name is required');
      return false;
    }
    if (_postOfficeNameController.text.trim().isEmpty) {
      _showError('Post office name is required');
      return false;
    }
    return true;
  }

  bool _validateInvestmentDetailsStep() {
    if (_certificateNumberController.text.trim().isEmpty) {
      _showError('Certificate number is required');
      return false;
    }
    if (_principalAmountController.text.trim().isEmpty) {
      _showError('Principal amount is required');
      return false;
    }
    if (_interestRateController.text.trim().isEmpty) {
      _showError('Interest rate is required');
      return false;
    }
    if (_tenureYearsController.text.trim().isEmpty) {
      _showError('Tenure is required');
      return false;
    }
    if (_purchaseDate == null) {
      _showError('Please select purchase date');
      return false;
    }

    final principal = double.tryParse(_principalAmountController.text);
    final rate = double.tryParse(_interestRateController.text);
    final tenure = int.tryParse(_tenureYearsController.text);

    if (principal == null || principal <= 0) {
      _showError('Invalid principal amount');
      return false;
    }
    if (rate == null || rate <= 0 || rate > 50) {
      _showError('Invalid interest rate (0-50%)');
      return false;
    }
    if (tenure == null || tenure < 1 || tenure > 10) {
      _showError('Invalid tenure (1-10 years)');
      return false;
    }

    return true;
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      if (widget.isEditMode) {
        await _updateNSC();
      } else {
        await _createNewNSC();
      }

      if (mounted) {
        Navigator.pop(context, true);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(widget.isEditMode 
                ? 'NSC updated successfully' 
                : 'NSC created successfully'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } on DioException catch (e) {
      if (mounted) {
        String errorMessage = widget.isEditMode 
            ? 'Failed to update NSC' 
            : 'Failed to create NSC';
        
        if (e.response != null) {
          final statusCode = e.response!.statusCode;
          final responseData = e.response!.data;
          
          if (responseData is Map && responseData['message'] != null) {
            errorMessage = responseData['message'];
          } else if (statusCode == 400) {
            errorMessage = 'Invalid data provided. Please check all fields';
          } else if (statusCode == 409) {
            errorMessage = 'Certificate number already exists';
          } else if (statusCode == 500) {
            errorMessage = 'Server error. Please try again later';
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

  Future<void> _updateNSC() async {
    if (_selectedFiles.isNotEmpty) {
      List<MultipartFile>? multipartFiles = [];
      for (var file in _selectedFiles) {
        if (file.bytes != null) {
          multipartFiles.add(
            MultipartFile.fromBytes(
              file.bytes!,
              filename: file.name,
            ),
          );
        } else if (file.path != null) {
          multipartFiles.add(
            await MultipartFile.fromFile(
              file.path!,
              filename: file.name,
            ),
          );
        }
      }

      await _nscApiService.updateNSCWithFiles(
        id: widget.existingNSC!.id,
        investmentName: _investmentNameController.text,
        certificateNumber: _certificateNumberController.text,
        postOfficeName: _postOfficeNameController.text,
        postOfficeCode: _postOfficeCodeController.text.isEmpty ? null : _postOfficeCodeController.text,
        postOfficeAddress: _postOfficeAddressController.text.isEmpty ? null : _postOfficeAddressController.text,
        district: _districtController.text.isEmpty ? null : _districtController.text,
        state: _stateController.text.isEmpty ? null : _stateController.text,
        pinCode: _pinCodeController.text.isEmpty ? null : _pinCodeController.text,
        principalAmount: double.parse(_principalAmountController.text),
        interestRate: double.parse(_interestRateController.text),
        tenureYears: int.parse(_tenureYearsController.text),
        purchaseDate: DateFormat('yyyy-MM-dd').format(_purchaseDate!),
        maturityAmount: double.tryParse(_maturityAmountController.text),
        nomineeName: _nomineeNameController.text.isEmpty ? null : _nomineeNameController.text,
        nomineeRelationship: _nomineeRelationshipController.text.isEmpty ? null : _nomineeRelationshipController.text,
        nomineeSharePercentage: double.tryParse(_nomineeSharePercentageController.text),
        prematureWithdrawalAllowed: _prematureWithdrawalAllowed,
        specialInstructions: _specialInstructionsController.text.isEmpty ? null : _specialInstructionsController.text,
        files: multipartFiles.isNotEmpty ? multipartFiles : null,
      );
    } else {
      await _nscApiService.updateNSC(
        widget.existingNSC!.id,
        {
          'investmentName': _investmentNameController.text,
          'certificateNumber': _certificateNumberController.text,
          'postOfficeName': _postOfficeNameController.text,
          if (_postOfficeCodeController.text.isNotEmpty) 'postOfficeCode': _postOfficeCodeController.text,
          if (_postOfficeAddressController.text.isNotEmpty) 'postOfficeAddress': _postOfficeAddressController.text,
          if (_districtController.text.isNotEmpty) 'district': _districtController.text,
          if (_stateController.text.isNotEmpty) 'state': _stateController.text,
          if (_pinCodeController.text.isNotEmpty) 'pinCode': _pinCodeController.text,
          'principalAmount': double.parse(_principalAmountController.text),
          'interestRate': double.parse(_interestRateController.text),
          'tenureYears': int.parse(_tenureYearsController.text),
          'purchaseDate': DateFormat('yyyy-MM-dd').format(_purchaseDate!),
          if (_maturityAmountController.text.isNotEmpty) 'maturityAmount': double.parse(_maturityAmountController.text),
          if (_nomineeNameController.text.isNotEmpty) 'nomineeName': _nomineeNameController.text,
          if (_nomineeRelationshipController.text.isNotEmpty) 'nomineeRelationship': _nomineeRelationshipController.text,
          if (_nomineeSharePercentageController.text.isNotEmpty) 'nomineeSharePercentage': double.parse(_nomineeSharePercentageController.text),
          'prematureWithdrawalAllowed': _prematureWithdrawalAllowed,
          if (_specialInstructionsController.text.isNotEmpty) 'specialInstructions': _specialInstructionsController.text,
        },
      );
    }
  }

  Future<void> _createNewNSC() async {
    List<MultipartFile>? multipartFiles = [];
    if (_selectedFiles.isNotEmpty) {
      for (var file in _selectedFiles) {
        if (file.bytes != null) {
          multipartFiles.add(
            MultipartFile.fromBytes(
              file.bytes!,
              filename: file.name,
            ),
          );
        } else if (file.path != null) {
          multipartFiles.add(
            await MultipartFile.fromFile(
              file.path!,
              filename: file.name,
            ),
          );
        }
      }
    }

    await _nscApiService.createNSCWithFiles(
      investmentName: _investmentNameController.text,
      certificateNumber: _certificateNumberController.text,
      postOfficeName: _postOfficeNameController.text,
      postOfficeCode: _postOfficeCodeController.text.isEmpty ? null : _postOfficeCodeController.text,
      postOfficeAddress: _postOfficeAddressController.text.isEmpty ? null : _postOfficeAddressController.text,
      district: _districtController.text.isEmpty ? null : _districtController.text,
      state: _stateController.text.isEmpty ? null : _stateController.text,
      pinCode: _pinCodeController.text.isEmpty ? null : _pinCodeController.text,
      principalAmount: double.parse(_principalAmountController.text),
      interestRate: double.parse(_interestRateController.text),
      tenureYears: int.parse(_tenureYearsController.text),
      purchaseDate: DateFormat('yyyy-MM-dd').format(_purchaseDate!),
      maturityAmount: _maturityAmountController.text.isNotEmpty ? double.tryParse(_maturityAmountController.text) : null,
      nomineeName: _nomineeNameController.text.isEmpty ? null : _nomineeNameController.text,
      nomineeRelationship: _nomineeRelationshipController.text.isEmpty ? null : _nomineeRelationshipController.text,
      nomineeSharePercentage: _nomineeSharePercentageController.text.isNotEmpty ? double.tryParse(_nomineeSharePercentageController.text) : null,
      prematureWithdrawalAllowed: _prematureWithdrawalAllowed,
      specialInstructions: _specialInstructionsController.text.isEmpty ? null : _specialInstructionsController.text,
      files: multipartFiles.isNotEmpty ? multipartFiles : null,
    );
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
          widget.isEditMode ? 'Edit NSC' : 'Create NSC',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: Column(
        children: [
          _buildProgressIndicator(theme, colorScheme),
          Expanded(
            child: Form(
              key: _formKey,
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  _buildPostOfficeDetailsStep(theme, colorScheme),
                  _buildInvestmentDetailsStep(theme, colorScheme),
                  _buildNomineeDetailsStep(theme, colorScheme),
                  _buildDocumentsStep(theme, colorScheme),
                ],
              ),
            ),
          ),
          _buildNavigationButtons(theme, colorScheme),
        ],
      ),
    );
  }

  Widget _buildProgressIndicator(ThemeData theme, ColorScheme colorScheme) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      child: Row(
        children: List.generate(
          4,
          (index) => Expanded(
            child: Row(
              children: [
                Expanded(
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    height: 4,
                    decoration: BoxDecoration(
                      color: index <= _currentStep
                          ? colorScheme.primary
                          : colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                if (index < 3) const SizedBox(width: 4),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPostOfficeDetailsStep(ThemeData theme, ColorScheme colorScheme) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 20,
        children: [
          Text(
            'Post Office Details',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          CommonTextFormField(
            controller: _investmentNameController,
            labelText: 'Investment Name *',
            hintText: 'e.g., NSC Certificate 2024',
            validator: FormValidators.required,
          ),
          CommonTextFormField(
            controller: _postOfficeNameController,
            labelText: 'Post Office Name *',
            hintText: 'e.g., Main Post Office',
            validator: FormValidators.required,
          ),
          CommonTextFormField(
            controller: _postOfficeCodeController,
            labelText: 'Post Office Code',
            hintText: 'Optional',
            isOptional: true,
          ),
          CommonTextFormField(
            controller: _postOfficeAddressController,
            labelText: 'Post Office Address',
            hintText: 'Optional',
            isOptional: true,
          ),
          Row(
            children: [
              Expanded(
                child: CommonTextFormField(
                  controller: _districtController,
                  labelText: 'District',
                  hintText: 'Optional',
                  isOptional: true,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: CommonTextFormField(
                  controller: _stateController,
                  labelText: 'State',
                  hintText: 'Optional',
                  isOptional: true,
                ),
              ),
            ],
          ),
          CommonTextFormField(
            controller: _pinCodeController,
            labelText: 'PIN Code',
            hintText: 'Optional',
            isOptional: true,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(6),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInvestmentDetailsStep(ThemeData theme, ColorScheme colorScheme) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 20,
        children: [
          Text(
            'Investment Details',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          CommonTextFormField(
            controller: _certificateNumberController,
            labelText: 'Certificate Number *',
            hintText: 'e.g., NSC123456789',
            validator: FormValidators.required,
          ),
          CommonTextFormField(
            controller: _principalAmountController,
            labelText: 'Principal Amount (₹) *',
            hintText: 'e.g., 100000',
            validator: FormValidators.principalAmount,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
            ],
          ),
          Row(
            children: [
              Expanded(
                child: CommonTextFormField(
                  controller: _interestRateController,
                  labelText: 'Interest Rate (%) *',
                  hintText: 'e.g., 7.5',
                  validator: (value) => FormValidators.number(value, fieldName: 'Interest Rate', min: 0, max: 50),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: CommonTextFormField(
                  controller: _tenureYearsController,
                  labelText: 'Tenure (years) *',
                  hintText: 'e.g., 5',
                  validator: (value) => FormValidators.integer(value, fieldName: 'Tenure', min: 1, max: 10),
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                  ],
                ),
              ),
            ],
          ),
          GestureDetector(
            onTap: _selectPurchaseDate,
            child: AbsorbPointer(
              child: CommonTextFormField(
                controller: TextEditingController(
                  text: _purchaseDate != null
                      ? DateFormat('dd MMM yyyy').format(_purchaseDate!)
                      : '',
                ),
                labelText: 'Purchase Date *',
                hintText: 'Select date',
                validator: (value) {
                  if (_purchaseDate == null) {
                    return 'Purchase date is required';
                  }
                  return null;
                },
              ),
            ),
          ),
          CommonTextFormField(
            controller: _maturityAmountController,
            labelText: 'Maturity Amount (₹)',
            hintText: 'Auto-calculated',
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
            ],
          ),
          SwitchListTile(
            title: const Text('Premature Withdrawal Allowed'),
            value: _prematureWithdrawalAllowed,
            onChanged: (value) {
              setState(() {
                _prematureWithdrawalAllowed = value;
              });
            },
            contentPadding: EdgeInsets.zero,
          ),
        ],
      ),
    );
  }

  Widget _buildNomineeDetailsStep(ThemeData theme, ColorScheme colorScheme) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 20,
        children: [
          Text(
            'Nominee Details (Optional)',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          CommonTextFormField(
            controller: _nomineeNameController,
            labelText: 'Nominee Name',
            hintText: 'Optional',
            isOptional: true,
          ),
          CommonTextFormField(
            controller: _nomineeRelationshipController,
            labelText: 'Relationship',
            hintText: 'e.g., Spouse (optional)',
            isOptional: true,
          ),
          CommonTextFormField(
            controller: _nomineeSharePercentageController,
            labelText: 'Share Percentage (%)',
            hintText: 'Default: 100',
            isOptional: true,
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
            ],
          ),
          CommonTextFormField(
            controller: _specialInstructionsController,
            labelText: 'Special Instructions (Optional)',
            hintText: 'Any special notes or instructions',
            isOptional: true,
          ),
        ],
      ),
    );
  }

  Widget _buildDocumentsStep(ThemeData theme, ColorScheme colorScheme) {
    final existingDocs = widget.existingNSC?.documents ?? [];
    
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 20,
        children: [
          Text(
            widget.isEditMode ? 'Manage Documents' : 'Upload Documents',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(
            widget.isEditMode
                ? 'View existing documents or upload new ones'
                : 'Upload NSC certificates or other relevant documents',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurface.withValues(alpha: 0.7),
            ),
          ),
          if (widget.isEditMode && existingDocs.isNotEmpty) ...[
            Text(
              'Existing Documents',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            ...existingDocs.map((doc) {
              return Container(
                margin: const EdgeInsets.only(top: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: colorScheme.primaryContainer.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: colorScheme.primary.withValues(alpha: 0.3),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      doc.isPdf ?? false ? Icons.picture_as_pdf : Icons.image,
                      color: colorScheme.primary,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            doc.originalFilename,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w500,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            doc.documentType,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurface.withValues(alpha: 0.6),
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () => _deleteExistingDocument(doc.documentId),
                      color: colorScheme.error,
                      tooltip: 'Delete document',
                    ),
                  ],
                ),
              );
            }).toList(),
            const SizedBox(height: 12),
            const Divider(),
            const SizedBox(height: 12),
          ],
          GestureDetector(
            onTap: _pickFiles,
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: colorScheme.primaryContainer.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: colorScheme.primary.withValues(alpha: 0.5),
                  width: 2,
                  style: BorderStyle.solid,
                ),
              ),
              child: Column(
                children: [
                  Icon(
                    Icons.cloud_upload_outlined,
                    size: 48,
                    color: colorScheme.primary,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Tap to upload files',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: colorScheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'JPG, PNG, PDF (Max 10MB each)',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurface.withValues(alpha: 0.6),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (_selectedFiles.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              'Selected Files (${_selectedFiles.length})',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            ..._selectedFiles.asMap().entries.map((entry) {
              final index = entry.key;
              final file = entry.value;
              return Container(
                margin: const EdgeInsets.only(top: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.insert_drive_file,
                      color: colorScheme.primary,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            file.name,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w500,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            '${(file.size / 1024).toStringAsFixed(1)} KB',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurface.withValues(alpha: 0.6),
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => _removeFile(index),
                      color: colorScheme.error,
                    ),
                  ],
                ),
              );
            }).toList(),
          ],
        ],
      ),
    );
  }

  Widget _buildNavigationButtons(ThemeData theme, ColorScheme colorScheme) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: colorScheme.shadow.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        children: [
          if (_currentStep > 0)
            Expanded(
              child: CommonAppButton(
                type: CommonButtonType.secondary,
                text: 'Back',
                onPressed: _isLoading ? null : _previousStep,
              ),
            ),
          if (_currentStep > 0) const SizedBox(width: 16),
          Expanded(
            flex: _currentStep == 0 ? 1 : 1,
            child: CommonAppButton(
              type: CommonButtonType.primary,
              text: _currentStep == 3 ? (widget.isEditMode ? 'Update NSC' : 'Create NSC') : 'Next',
              onPressed: _isLoading ? null : _nextStep,
              isLoading: _isLoading,
            ),
          ),
        ],
      ),
    );
  }
}

