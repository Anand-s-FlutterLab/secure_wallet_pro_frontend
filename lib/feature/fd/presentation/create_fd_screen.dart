import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:intl/intl.dart';
import '../data/services/fd_api_service.dart';
import '../domain/models/fd_model.dart';
import '../../../shared/widgets/custom_buttons.dart';
import '../../../shared/widgets/common_text_form_field.dart';
import '../../../core/utils/form_validators.dart';

class CreateFDScreen extends StatefulWidget {
  final FDModel? existingFD; // For edit mode
  final bool isEditMode;

  const CreateFDScreen({
    super.key,
    this.existingFD,
  }) : isEditMode = existingFD != null;

  @override
  State<CreateFDScreen> createState() => _CreateFDScreenState();
}

class _CreateFDScreenState extends State<CreateFDScreen>
    with SingleTickerProviderStateMixin {
  final FDApiService _fdApiService = FDApiService();
  final _formKey = GlobalKey<FormState>();
  final _pageController = PageController();
  late AnimationController _animationController;

  // Form Controllers
  final _investmentNameController = TextEditingController();
  final _bankNameController = TextEditingController();
  final _branchNameController = TextEditingController();
  final _ifscCodeController = TextEditingController();
  final _fdNumberController = TextEditingController();
  final _certificateNumberController = TextEditingController();
  final _principalAmountController = TextEditingController();
  final _interestRateController = TextEditingController();
  final _tenureMonthsController = TextEditingController();
  final _maturityAmountController = TextEditingController();
  final _nomineeNameController = TextEditingController();
  final _nomineeRelationshipController = TextEditingController();
  final _specialInstructionsController = TextEditingController();

  String _selectedFDType = 'regular';
  bool _autoRenewal = false;
  DateTime? _purchaseDate;
  List<PlatformFile> _selectedFiles = [];
  int _currentStep = 0;
  bool _isLoading = false;

  final List<String> _fdTypes = ['regular', 'cumulative', 'non-cumulative'];

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _animationController.forward();

    // If editing, populate fields with existing data
    if (widget.isEditMode && widget.existingFD != null) {
      _populateFieldsFromExistingFD(widget.existingFD!);
    }

    // Add listeners for automatic maturity calculation
    _principalAmountController.addListener(_calculateMaturity);
    _interestRateController.addListener(_calculateMaturity);
    _tenureMonthsController.addListener(_calculateMaturity);
  }

  void _populateFieldsFromExistingFD(FDModel fd) {
    _investmentNameController.text = fd.investmentName;
    _bankNameController.text = fd.bankName;
    _branchNameController.text = fd.branchName;
    _ifscCodeController.text = fd.ifscCode;
    _fdNumberController.text = fd.fdNumber;
    _certificateNumberController.text = fd.certificateNumber;
    _principalAmountController.text = fd.principalAmount.toString();
    _interestRateController.text = fd.interestRate.toString();
    _tenureMonthsController.text = fd.tenureMonths.toString();
    _maturityAmountController.text = fd.maturityAmount.toString();
    _nomineeNameController.text = fd.nomineeName;
    _nomineeRelationshipController.text = fd.nomineeRelationship ?? '';
    _specialInstructionsController.text = fd.specialInstructions ?? '';
    _selectedFDType = fd.fdType;
    _autoRenewal = fd.autoRenewal;
    _purchaseDate = fd.purchaseDate;
  }

  @override
  void dispose() {
    _animationController.dispose();
    _pageController.dispose();
    _investmentNameController.dispose();
    _bankNameController.dispose();
    _branchNameController.dispose();
    _ifscCodeController.dispose();
    _fdNumberController.dispose();
    _certificateNumberController.dispose();
    _principalAmountController.dispose();
    _interestRateController.dispose();
    _tenureMonthsController.dispose();
    _maturityAmountController.dispose();
    _nomineeNameController.dispose();
    _nomineeRelationshipController.dispose();
    _specialInstructionsController.dispose();
    super.dispose();
  }

  void _calculateMaturity() {
    final principal = double.tryParse(_principalAmountController.text);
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

    try {
      await _fdApiService.deleteDocument(widget.existingFD!.id, documentId);
      
      if (mounted) {
        // Remove document from local list
        if (widget.existingFD != null && widget.existingFD!.documents != null) {
          setState(() {
            widget.existingFD!.documents!.removeWhere((doc) => doc.documentId == documentId);
          });
        }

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
      initialDate: DateTime.now(),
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
    if (_fdNumberController.text.trim().isEmpty) {
      _showError('FD number is required');
      return false;
    }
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
    if (_tenureMonthsController.text.trim().isEmpty) {
      _showError('Tenure is required');
      return false;
    }
    if (_purchaseDate == null) {
      _showError('Please select purchase date');
      return false;
    }
    if (_maturityAmountController.text.trim().isEmpty) {
      _showError('Maturity amount is required');
      return false;
    }

    // Validate numerical values
    final principal = double.tryParse(_principalAmountController.text);
    final rate = double.tryParse(_interestRateController.text);
    final tenure = int.tryParse(_tenureMonthsController.text);
    final maturity = double.tryParse(_maturityAmountController.text);

    if (principal == null || principal <= 0) {
      _showError('Invalid principal amount');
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
        // Update existing FD
        await _updateFD();
      } else {
        // Create new FD
        await _createNewFD();
      }

      if (mounted) {
        Navigator.pop(context, true);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(widget.isEditMode 
                ? 'FD updated successfully' 
                : 'FD created successfully'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } on DioException catch (e) {
      if (mounted) {
        String errorMessage = widget.isEditMode 
            ? 'Failed to update FD' 
            : 'Failed to create FD';
        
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
            errorMessage = 'You do not have permission to ${widget.isEditMode ? "update" : "create"} FD';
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

  Future<void> _updateFD() async {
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

      await _fdApiService.updateFDWithFiles(
        id: widget.existingFD!.id,
        investmentName: _investmentNameController.text,
        bankName: _bankNameController.text,
        branchName: _branchNameController.text,
        ifscCode: _ifscCodeController.text,
        fdNumber: _fdNumberController.text,
        certificateNumber: _certificateNumberController.text,
        principalAmount: double.parse(_principalAmountController.text),
        interestRate: double.parse(_interestRateController.text),
        tenureMonths: int.parse(_tenureMonthsController.text),
        fdType: _selectedFDType,
        purchaseDate: DateFormat('yyyy-MM-dd').format(_purchaseDate!),
        maturityAmount: double.parse(_maturityAmountController.text),
        nomineeName: _nomineeNameController.text,
        nomineeRelationship: _nomineeRelationshipController.text.isNotEmpty
            ? _nomineeRelationshipController.text
            : null,
        autoRenewal: _autoRenewal,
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
        'fdNumber': _fdNumberController.text,
        'certificateNumber': _certificateNumberController.text,
        'principalAmount': double.parse(_principalAmountController.text),
        'interestRate': double.parse(_interestRateController.text),
        'tenureMonths': int.parse(_tenureMonthsController.text),
        'fdType': _selectedFDType,
        'purchaseDate': DateFormat('yyyy-MM-dd').format(_purchaseDate!),
        'maturityAmount': double.parse(_maturityAmountController.text),
        'nomineeName': _nomineeNameController.text,
        'nomineeRelationship': _nomineeRelationshipController.text.isNotEmpty
            ? _nomineeRelationshipController.text
            : null,
        'autoRenewal': _autoRenewal,
        'specialInstructions': _specialInstructionsController.text.isNotEmpty
            ? _specialInstructionsController.text
            : null,
      };

      await _fdApiService.updateFD(widget.existingFD!.id, updateData);
    }
  }

  Future<void> _createNewFD() async {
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

    await _fdApiService.createFDWithFiles(
        investmentName: _investmentNameController.text,
        bankName: _bankNameController.text,
        branchName: _branchNameController.text,
        ifscCode: _ifscCodeController.text,
        fdNumber: _fdNumberController.text,
        certificateNumber: _certificateNumberController.text,
        principalAmount: double.parse(_principalAmountController.text),
        interestRate: double.parse(_interestRateController.text),
        tenureMonths: int.parse(_tenureMonthsController.text),
        fdType: _selectedFDType,
        purchaseDate: DateFormat('yyyy-MM-dd').format(_purchaseDate!),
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
          widget.isEditMode ? 'Edit Fixed Deposit' : 'Create Fixed Deposit',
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
            hintText: widget.isEditMode ? 'Enter investment name' : 'e.g., HDFC Bank FD',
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
            controller: _fdNumberController,
            labelText: 'FD Number *',
            hintText: widget.isEditMode ? 'Enter FD number' : 'e.g., FD123456789',
            validator: (value) => FormValidators.fdNumber(value, fieldName: 'FD Number'),
          ),
          CommonTextFormField(
            controller: _certificateNumberController,
            labelText: 'Certificate Number *',
            hintText: widget.isEditMode ? 'Enter certificate number' : 'e.g., CERT789',
            validator: (value) => FormValidators.fdNumber(value, fieldName: 'Certificate Number'),
          ),
          DropdownButtonFormField<String>(
            value: _selectedFDType,
            decoration: const InputDecoration(labelText: 'FD Type'),
            items: _fdTypes.map((type) {
              return DropdownMenuItem(
                value: type,
                child: Text(type.toUpperCase()),
              );
            }).toList(),
            onChanged: (value) {
              if (value != null) {
                setState(() {
                  _selectedFDType = value;
                });
              }
            },
          ),
          CommonTextFormField(
            controller: _principalAmountController,
            labelText: 'Principal Amount (₹) *',
            hintText: widget.isEditMode ? 'Enter amount' : 'e.g., 100000',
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
            labelText: 'Maturity Amount (₹) *',
            hintText: 'Auto-calculated',
            validator: (value) {
              final principal = double.tryParse(_principalAmountController.text);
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
    final existingDocs = widget.existingFD?.documents ?? [];
    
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
                : 'Upload FD certificates, receipts, or other relevant documents',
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
              text: _currentStep == 3 ? (widget.isEditMode ? 'Update FD' : 'Create FD') : 'Next',
              onPressed: _isLoading ? null : _nextStep,
              isLoading: _isLoading,
            ),
          ),
        ],
      ),
    );
  }
}
