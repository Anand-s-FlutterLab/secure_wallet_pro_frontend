import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:intl/intl.dart';
import '../data/services/rd_api_service.dart';
import '../domain/models/rd_model.dart';
import '../../../shared/widgets/custom_buttons.dart';
import '../../../shared/widgets/common_text_form_field.dart';
import '../../../core/utils/form_validators.dart';

class CreateRDScreen extends StatefulWidget {
  final RDModel? existingRD; // For edit mode
  final bool isEditMode;

  const CreateRDScreen({
    super.key,
    this.existingRD,
  }) : isEditMode = existingRD != null;

  @override
  State<CreateRDScreen> createState() => _CreateRDScreenState();
}

class _CreateRDScreenState extends State<CreateRDScreen>
    with SingleTickerProviderStateMixin {
  final RDApiService _rdApiService = RDApiService();
  final _formKey = GlobalKey<FormState>();
  final _pageController = PageController();
  late AnimationController _animationController;

  // Form Controllers
  final _investmentNameController = TextEditingController();
  final _bankNameController = TextEditingController();
  final _branchNameController = TextEditingController();
  final _ifscCodeController = TextEditingController();
  final _rdNumberController = TextEditingController();
  final _certificateNumberController = TextEditingController();
  final _installmentAmountController = TextEditingController();
  final _interestRateController = TextEditingController();
  final _tenureMonthsController = TextEditingController();
  final _maturityAmountController = TextEditingController();
  final _nomineeNameController = TextEditingController();
  final _nomineeRelationshipController = TextEditingController();
  final _specialInstructionsController = TextEditingController();

  String _selectedFrequency = 'monthly';
  String _selectedCompoundingFrequency = 'quarterly';
  bool _autoRenewal = false;
  bool _prematureWithdrawalAllowed = true;
  DateTime? _startDate;
  List<PlatformFile> _selectedFiles = [];
  int _currentStep = 0;
  bool _isLoading = false;

  final List<String> _frequencies = ['monthly', 'quarterly', 'half_yearly', 'yearly'];
  final List<String> _compoundingFrequencies = ['monthly', 'quarterly', 'half-yearly', 'yearly'];

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _animationController.forward();

    // If editing, populate fields with existing data
    if (widget.isEditMode && widget.existingRD != null) {
      _populateFieldsFromExistingRD(widget.existingRD!);
    }

    // Add listeners for automatic maturity calculation
    _installmentAmountController.addListener(_calculateMaturity);
    _interestRateController.addListener(_calculateMaturity);
    _tenureMonthsController.addListener(_calculateMaturity);
  }

  void _populateFieldsFromExistingRD(RDModel rd) {
    _investmentNameController.text = rd.investmentName;
    _bankNameController.text = rd.bankName;
    _branchNameController.text = rd.branchName;
    _ifscCodeController.text = rd.ifscCode;
    _rdNumberController.text = rd.rdNumber;
    _certificateNumberController.text = rd.certificateNumber;
    _installmentAmountController.text = rd.installmentAmount.toString();
    _interestRateController.text = rd.interestRate.toString();
    _tenureMonthsController.text = rd.tenureMonths.toString();
    _maturityAmountController.text = rd.maturityAmount.toString();
    _nomineeNameController.text = rd.nomineeName;
    _nomineeRelationshipController.text = rd.nomineeRelationship ?? '';
    _specialInstructionsController.text = rd.specialInstructions ?? '';
    _selectedFrequency = rd.frequency;
    _selectedCompoundingFrequency = rd.compoundingFrequency;
    _autoRenewal = rd.autoRenewal;
    _prematureWithdrawalAllowed = rd.prematureWithdrawalAllowed ?? true;
    _startDate = rd.startDate;
  }

  @override
  void dispose() {
    _animationController.dispose();
    _pageController.dispose();
    _investmentNameController.dispose();
    _bankNameController.dispose();
    _branchNameController.dispose();
    _ifscCodeController.dispose();
    _rdNumberController.dispose();
    _certificateNumberController.dispose();
    _installmentAmountController.dispose();
    _interestRateController.dispose();
    _tenureMonthsController.dispose();
    _maturityAmountController.dispose();
    _nomineeNameController.dispose();
    _nomineeRelationshipController.dispose();
    _specialInstructionsController.dispose();
    super.dispose();
  }

  void _calculateMaturity() {
    final principal = double.tryParse(_installmentAmountController.text);
    final rate = double.tryParse(_interestRateController.text);
    final tenure = int.tryParse(_tenureMonthsController.text);

    if (principal != null && rate != null && tenure != null && tenure > 0) {
      // Simple interest calculation for demonstration
      final interest = (principal * rate * tenure) / (12 * 100);
      final maturityAmount = principal + interest;
      _maturityAmountController.text = maturityAmount.toStringAsFixed(2);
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
    // Show confirmation dialog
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
            style: TextButton.styleFrom(
              foregroundColor: Colors.red,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Document'),
        content: const Text('Document deletion will be implemented soon.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  Future<void> _selectPurchaseDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );

    if (picked != null) {
      setState(() {
        _startDate = picked;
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
    // Validate using form key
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

    // Additional step-specific validations
    switch (_currentStep) {
      case 0:
        return _validateBankDetailsStep();
      case 1:
        return _validateInvestmentDetailsStep();
      case 2:
        return _validateNomineeDetailsStep();
      case 3:
        return true;
      default:
        return false;
    }
  }

  bool _validateBankDetailsStep() {
    if (_investmentNameController.text.trim().isEmpty) {
      _showError('Investment name is required');
      return false;
    }
    if (_bankNameController.text.trim().isEmpty) {
      _showError('Bank name is required');
      return false;
    }
    if (_branchNameController.text.trim().isEmpty) {
      _showError('Branch name is required');
      return false;
    }
    if (_ifscCodeController.text.trim().isEmpty) {
      _showError('IFSC code is required');
      return false;
    }
    return true;
  }

  bool _validateInvestmentDetailsStep() {
    if (_rdNumberController.text.trim().isEmpty) {
      _showError('RD number is required');
      return false;
    }
    if (_certificateNumberController.text.trim().isEmpty) {
      _showError('Certificate number is required');
      return false;
    }
    if (_installmentAmountController.text.trim().isEmpty) {
      _showError('Installment amount is required');
      return false;
    }
    if (_interestRateController.text.trim().isEmpty) {
      _showError('Interest rate is required');
      return false;
    }
    if (_tenureMonthsController.text.trim().isEmpty) {
      _showError('Tenure is required');
      return false;
    }
    if (_startDate == null) {
      _showError('Please select purchase date');
      return false;
    }
    if (_maturityAmountController.text.trim().isEmpty) {
      _showError('Maturity amount is required');
      return false;
    }

    // Validate numerical values
    final principal = double.tryParse(_installmentAmountController.text);
    final rate = double.tryParse(_interestRateController.text);
    final tenure = int.tryParse(_tenureMonthsController.text);
    final maturity = double.tryParse(_maturityAmountController.text);

    if (principal == null || principal <= 0) {
      _showError('Invalid installment amount');
      return false;
    }
    if (rate == null || rate <= 0) {
      _showError('Invalid interest rate');
      return false;
    }
    if (tenure == null || tenure <= 0) {
      _showError('Invalid tenure');
      return false;
    }
    if (maturity == null || maturity < principal) {
      _showError('Maturity amount must be greater than principal');
      return false;
    }

    return true;
  }

  bool _validateNomineeDetailsStep() {
    if (_nomineeNameController.text.trim().isEmpty) {
      _showError('Nominee name is required');
      return false;
    }
    // nomineeRelationship is optional in the model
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
        // Update existing RD
        await _updateRD();
      } else {
        // Create new RD
        await _createNewRD();
      }

      if (mounted) {
        Navigator.pop(context, true);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(widget.isEditMode 
                ? 'RD updated successfully' 
                : 'RD created successfully'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } on DioException catch (e) {
      if (mounted) {
        String errorMessage = widget.isEditMode 
            ? 'Failed to update RD' 
            : 'Failed to create RD';
        
        if (e.response != null) {
          // Server error
          final statusCode = e.response!.statusCode;
          final responseData = e.response!.data;
          
          if (responseData is Map && responseData['message'] != null) {
            errorMessage = responseData['message'];
          } else if (statusCode == 400) {
            errorMessage = 'Invalid data provided. Please check all fields';
          } else if (statusCode == 401) {
            errorMessage = 'Authentication failed. Please login again';
          } else if (statusCode == 403) {
            errorMessage = 'You do not have permission to ${widget.isEditMode ? "update" : "create"} RD';
          } else if (statusCode == 500) {
            errorMessage = 'Server error. Please try again later';
          } else {
            errorMessage = 'Error: ${e.response!.statusMessage}';
          }
        } else if (e.type == DioExceptionType.connectionTimeout) {
          errorMessage = 'Connection timeout. Please check your internet';
        } else if (e.type == DioExceptionType.receiveTimeout) {
          errorMessage = 'Server is not responding. Please try again';
        } else if (e.type == DioExceptionType.connectionError) {
          errorMessage = 'No internet connection';
        } else {
          errorMessage = 'Network error: ${e.message}';
        }
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMessage),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 4),
            action: SnackBarAction(
              label: 'Retry',
              textColor: Colors.white,
              onPressed: _submitForm,
            ),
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

  Future<void> _updateRD() async {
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

      await _rdApiService.updateRDWithFiles(
        id: widget.existingRD!.id,
        investmentName: _investmentNameController.text,
        bankName: _bankNameController.text,
        branchName: _branchNameController.text,
        ifscCode: _ifscCodeController.text,
        rdNumber: _rdNumberController.text,
        certificateNumber: _certificateNumberController.text,
        installmentAmount: double.parse(_installmentAmountController.text),
        frequency: _selectedFrequency,
        tenureMonths: int.parse(_tenureMonthsController.text),
        interestRate: double.parse(_interestRateController.text),
        compoundingFrequency: _selectedCompoundingFrequency,
        startDate: DateFormat('yyyy-MM-dd').format(_startDate!),
        maturityAmount: double.parse(_maturityAmountController.text),
        nomineeName: _nomineeNameController.text,
        nomineeRelationship: _nomineeRelationshipController.text.isNotEmpty
            ? _nomineeRelationshipController.text
            : null,
        autoRenewal: _autoRenewal,
        prematureWithdrawalAllowed: _prematureWithdrawalAllowed,
        specialInstructions: _specialInstructionsController.text.isNotEmpty
            ? _specialInstructionsController.text
            : null,
        files: multipartFiles.isNotEmpty ? multipartFiles : null,
      );
    } else {
      final updateData = {
        'investmentName': _investmentNameController.text,
        'bankName': _bankNameController.text,
        'branchName': _branchNameController.text,
        'ifscCode': _ifscCodeController.text,
        'rdNumber': _rdNumberController.text,
        'certificateNumber': _certificateNumberController.text,
        'installmentAmount': double.parse(_installmentAmountController.text),
        'frequency': _selectedFrequency,
        'tenureMonths': int.parse(_tenureMonthsController.text),
        'interestRate': double.parse(_interestRateController.text),
        'compoundingFrequency': _selectedCompoundingFrequency,
        'startDate': DateFormat('yyyy-MM-dd').format(_startDate!),
        'maturityAmount': double.parse(_maturityAmountController.text),
        'nomineeName': _nomineeNameController.text,
        'nomineeRelationship': _nomineeRelationshipController.text.isNotEmpty
            ? _nomineeRelationshipController.text
            : null,
        'autoRenewal': _autoRenewal,
        'prematureWithdrawalAllowed': _prematureWithdrawalAllowed,
        'specialInstructions': _specialInstructionsController.text.isNotEmpty
            ? _specialInstructionsController.text
            : null,
      };

      await _rdApiService.updateRD(widget.existingRD!.id, updateData);
    }
  }

  Future<void> _createNewRD() async {
    // Convert PlatformFiles to MultipartFiles
    List<MultipartFile>? multipartFiles;
    if (_selectedFiles.isNotEmpty) {
      multipartFiles = [];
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

    await _rdApiService.createRDWithFiles(
        investmentName: _investmentNameController.text,
        bankName: _bankNameController.text,
        branchName: _branchNameController.text,
        ifscCode: _ifscCodeController.text,
        rdNumber: _rdNumberController.text,
        certificateNumber: _certificateNumberController.text,
        installmentAmount: double.parse(_installmentAmountController.text),
        frequency: _selectedFrequency,
        tenureMonths: int.parse(_tenureMonthsController.text),
        interestRate: double.parse(_interestRateController.text),
        compoundingFrequency: _selectedCompoundingFrequency,
        startDate: DateFormat('yyyy-MM-dd').format(_startDate!),
        prematureWithdrawalAllowed: _prematureWithdrawalAllowed,
        maturityAmount: double.parse(_maturityAmountController.text),
        nomineeName: _nomineeNameController.text,
        // Optional: nomineeRelationship
        nomineeRelationship: _nomineeRelationshipController.text.isNotEmpty
            ? _nomineeRelationshipController.text
            : null,
        autoRenewal: _autoRenewal,
        // Optional: specialInstructions
        specialInstructions: _specialInstructionsController.text.isNotEmpty
            ? _specialInstructionsController.text
            : null,
        files: multipartFiles,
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
          widget.isEditMode ? 'Edit Recurring Deposit' : 'Create Recurring Deposit',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: Column(
        children: [
          // Progress Indicator
          _buildProgressIndicator(theme, colorScheme),
          
          // Form Content
          Expanded(
            child: Form(
              key: _formKey,
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  _buildBankDetailsStep(theme, colorScheme),
                  _buildInvestmentDetailsStep(theme, colorScheme),
                  _buildNomineeDetailsStep(theme, colorScheme),
                  _buildDocumentsStep(theme, colorScheme),
                ],
              ),
            ),
          ),

          // Navigation Buttons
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

  Widget _buildBankDetailsStep(ThemeData theme, ColorScheme colorScheme) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 20,
        children: [
          Text(
            'Bank Details',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          CommonTextFormField(
            controller: _investmentNameController,
            labelText: 'Investment Name *',
            hintText: widget.isEditMode ? 'Enter investment name' : 'e.g., HDFC Bank RD',
            validator: FormValidators.investmentName,
          ),
          CommonTextFormField(
            controller: _bankNameController,
            labelText: 'Bank Name *',
            hintText: widget.isEditMode ? 'Enter bank name' : 'e.g., HDFC Bank',
            validator: FormValidators.bankName,
          ),
          CommonTextFormField(
            controller: _branchNameController,
            labelText: 'Branch Name *',
            hintText: widget.isEditMode ? 'Enter branch name' : 'e.g., Main Branch',
            validator: FormValidators.branchName,
          ),
          CommonTextFormField(
            controller: _ifscCodeController,
            labelText: 'IFSC Code *',
            hintText: widget.isEditMode ? 'Enter IFSC code' : 'e.g., HDFC0000001',
            validator: FormValidators.ifscCode,
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[A-Z0-9]')),
              LengthLimitingTextInputFormatter(11),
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
            controller: _rdNumberController,
            labelText: 'RD Number *',
            hintText: widget.isEditMode ? 'Enter RD number' : 'e.g., RD123456789',
            validator: (value) => FormValidators.fdNumber(value, fieldName: 'RD Number'),
          ),
          CommonTextFormField(
            controller: _certificateNumberController,
            labelText: 'Certificate Number *',
            hintText: widget.isEditMode ? 'Enter certificate number' : 'e.g., CERT789',
            validator: (value) => FormValidators.fdNumber(value, fieldName: 'Certificate Number'),
          ),
          DropdownButtonFormField<String>(
            value: _selectedFrequency,
            decoration: const InputDecoration(labelText: 'Payment Frequency *'),
            items: _frequencies.map((frequency) {
              return DropdownMenuItem(
                value: frequency,
                child: Text(frequency.toUpperCase()),
              );
            }).toList(),
            onChanged: (value) {
              if (value != null) {
                setState(() {
                  _selectedFrequency = value;
                });
              }
            },
          ),
          DropdownButtonFormField<String>(
            value: _selectedCompoundingFrequency,
            decoration: const InputDecoration(labelText: 'Compounding Frequency *'),
            items: _compoundingFrequencies.map((freq) {
              return DropdownMenuItem(
                value: freq,
                child: Text(freq.toUpperCase()),
              );
            }).toList(),
            onChanged: (value) {
              if (value != null) {
                setState(() {
                  _selectedCompoundingFrequency = value;
                });
              }
            },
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
          CommonTextFormField(
            controller: _installmentAmountController,
            labelText: 'Installment Amount (₹) *',
            hintText: widget.isEditMode ? 'Enter amount' : 'e.g., 5000',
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
                  hintText: widget.isEditMode ? 'Rate' : 'e.g., 7.5',
                  validator: FormValidators.interestRate,
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: CommonTextFormField(
                  controller: _tenureMonthsController,
                  labelText: 'Tenure (months) *',
                  hintText: widget.isEditMode ? 'Months' : 'e.g., 12',
                  validator: FormValidators.tenureMonths,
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
                  text: _startDate != null
                      ? DateFormat('dd MMM yyyy').format(_startDate!)
                      : '',
                ),
                labelText: 'Start Date *',
                hintText: 'Select date',
                validator: (value) {
                  if (_startDate == null) {
                    return 'Purchase date is required';
                  }
                  return null;
                },
              ),
            ),
          ),
          CommonTextFormField(
            controller: _maturityAmountController,
            labelText: 'Maturity Amount (₹) *',
            hintText: 'Auto-calculated',
            validator: (value) {
              final principal = double.tryParse(_installmentAmountController.text);
              return FormValidators.maturityAmount(value, principalAmount: principal);
            },
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
            ],
          ),
          SwitchListTile(
            title: const Text('Auto Renewal'),
            value: _autoRenewal,
            onChanged: (value) {
              setState(() {
                _autoRenewal = value;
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
            'Nominee Details',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          CommonTextFormField(
            controller: _nomineeNameController,
            labelText: 'Nominee Name *',
            hintText: widget.isEditMode ? 'Enter nominee name' : 'e.g., John Doe',
            validator: FormValidators.nomineeName,
          ),
          CommonTextFormField(
            controller: _nomineeRelationshipController,
            labelText: 'Relationship',
            hintText: widget.isEditMode ? 'Enter relationship (optional)' : 'e.g., Spouse (optional)',
            // nomineeRelationship is optional - no validator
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
    final existingDocs = widget.existingRD?.documents ?? [];
    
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
                : 'Upload RD certificates, receipts, or other relevant documents',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurface.withValues(alpha: 0.7),
            ),
          ),
          // Existing documents section (only in edit mode)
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
              text: _currentStep == 3 ? (widget.isEditMode ? 'Update RD' : 'Create RD') : 'Next',
              onPressed: _isLoading ? null : _nextStep,
              isLoading: _isLoading,
            ),
          ),
        ],
      ),
    );
  }
}
