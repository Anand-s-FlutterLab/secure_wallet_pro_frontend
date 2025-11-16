import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../data/services/donation_api_service.dart';
import '../domain/models/donation_model.dart';
import 'widgets/month_selector_widget.dart';

class CreateDonationScreen extends StatefulWidget {
  final DonationModel? donation;

  const CreateDonationScreen({super.key, this.donation});

  @override
  State<CreateDonationScreen> createState() => _CreateDonationScreenState();
}

class _CreateDonationScreenState extends State<CreateDonationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _donationApiService = DonationApiService();
  
  final _donationNameController = TextEditingController();
  final _recipientNameController = TextEditingController();
  final _recipientAddressController = TextEditingController();
  final _amountController = TextEditingController();
  final _paymentReferenceController = TextEditingController();
  final _receiptNumberController = TextEditingController();
  final _notesController = TextEditingController();
  
  String _donationType = 'religious';
  DateTime _donationDate = DateTime.now();
  DateTime? _receiptDate;
  String? _paymentMethod;
  bool _isTaxDeductible = false;
  String? _taxDeductionSection;
  bool _isLoading = false;
  List<String> _selectedMonths = [];
  bool _showMonthSelector = false;

  @override
  void initState() {
    super.initState();
    if (widget.donation != null) {
      _populateForm(widget.donation!);
    }
  }

  void _populateForm(DonationModel donation) {
    _donationNameController.text = donation.donationName;
    _recipientNameController.text = donation.recipientName ?? '';
    _recipientAddressController.text = donation.recipientAddress ?? '';
    _amountController.text = donation.donationAmount.toString();
    _paymentReferenceController.text = donation.paymentReference ?? '';
    _receiptNumberController.text = donation.receiptNumber ?? '';
    _notesController.text = donation.notes ?? '';
    _donationType = donation.donationType;
    _donationDate = donation.donationDate;
    _receiptDate = donation.receiptDate;
    _paymentMethod = donation.paymentMethod;
    _isTaxDeductible = donation.isTaxDeductible;
    _taxDeductionSection = donation.taxDeductionSection;
    _selectedMonths = donation.coversMonths ?? [];
    _showMonthSelector = _selectedMonths.isNotEmpty;
  }

  @override
  void dispose() {
    _donationNameController.dispose();
    _recipientNameController.dispose();
    _recipientAddressController.dispose();
    _amountController.dispose();
    _paymentReferenceController.dispose();
    _receiptNumberController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _saveDonation() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final donation = DonationModel(
        id: widget.donation?.id ?? '',
        donationName: _donationNameController.text.trim(),
        donationType: _donationType,
        recipientName: _recipientNameController.text.trim().isEmpty 
            ? null 
            : _recipientNameController.text.trim(),
        recipientAddress: _recipientAddressController.text.trim().isEmpty 
            ? null 
            : _recipientAddressController.text.trim(),
        donationAmount: double.parse(_amountController.text),
        donationDate: _donationDate,
        paymentMethod: _paymentMethod,
        paymentReference: _paymentReferenceController.text.trim().isEmpty 
            ? null 
            : _paymentReferenceController.text.trim(),
        isTaxDeductible: _isTaxDeductible,
        taxDeductionSection: _taxDeductionSection,
        receiptNumber: _receiptNumberController.text.trim().isEmpty 
            ? null 
            : _receiptNumberController.text.trim(),
        receiptDate: _receiptDate,
        coversMonths: _selectedMonths.isNotEmpty ? _selectedMonths : null,
        notes: _notesController.text.trim().isEmpty 
            ? null 
            : _notesController.text.trim(),
        createdAt: widget.donation?.createdAt ?? DateTime.now(),
        updatedAt: DateTime.now(),
      );

      if (widget.donation != null) {
        await _donationApiService.updateDonation(
          widget.donation!.id,
          donation.toJson(),
        );
      } else {
        await _donationApiService.createDonation(donation);
      }

      if (mounted) {
        Navigator.pop(context, true);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(widget.donation != null 
                ? 'Donation updated successfully' 
                : 'Donation created successfully'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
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
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.donation != null ? 'Edit Donation' : 'Create Donation'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _donationNameController,
              decoration: const InputDecoration(
                labelText: 'Donation Name *',
                hintText: 'e.g., Temple Donation',
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter donation name';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _donationType,
              decoration: const InputDecoration(labelText: 'Donation Type *'),
              items: const [
                DropdownMenuItem(value: 'religious', child: Text('Religious')),
                DropdownMenuItem(value: 'charity', child: Text('Charity')),
                DropdownMenuItem(value: 'ngo', child: Text('NGO')),
                DropdownMenuItem(value: 'other', child: Text('Other')),
              ],
              onChanged: (value) {
                setState(() {
                  _donationType = value!;
                });
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _recipientNameController,
              decoration: const InputDecoration(
                labelText: 'Recipient Name',
                hintText: 'Name of temple/organization',
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _recipientAddressController,
              decoration: const InputDecoration(
                labelText: 'Recipient Address',
              ),
              minLines: 1,
              maxLines: 2,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _amountController,
              decoration: const InputDecoration(
                labelText: 'Donation Amount *',
                prefixText: '₹ ',
              ),
              keyboardType: TextInputType.number,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter donation amount';
                }
                final amount = double.tryParse(value);
                if (amount == null || amount <= 0) {
                  return 'Please enter a valid amount';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            ListTile(
              title: const Text('Donation Date'),
              subtitle: Text(DateFormat('MMM dd, yyyy').format(_donationDate)),
              trailing: const Icon(Icons.calendar_today),
              onTap: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: _donationDate,
                  firstDate: DateTime(2000),
                  lastDate: DateTime.now(),
                );
                if (date != null) {
                  setState(() {
                    _donationDate = date;
                  });
                }
              },
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _paymentMethod,
              decoration: const InputDecoration(labelText: 'Payment Method'),
              items: const [
                DropdownMenuItem(value: 'cash', child: Text('Cash')),
                DropdownMenuItem(value: 'bank_transfer', child: Text('Bank Transfer')),
                DropdownMenuItem(value: 'upi', child: Text('UPI')),
                DropdownMenuItem(value: 'cheque', child: Text('Cheque')),
                DropdownMenuItem(value: 'online', child: Text('Online')),
              ],
              onChanged: (value) {
                setState(() {
                  _paymentMethod = value;
                });
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _paymentReferenceController,
              decoration: const InputDecoration(
                labelText: 'Payment Reference',
                hintText: 'Transaction ID, Cheque Number, etc.',
              ),
            ),
            const SizedBox(height: 16),
            SwitchListTile(
              title: const Text('Tax Deductible'),
              value: _isTaxDeductible,
              onChanged: (value) {
                setState(() {
                  _isTaxDeductible = value;
                });
              },
            ),
            if (_isTaxDeductible) ...[
              const SizedBox(height: 16),
              TextFormField(
                controller: TextEditingController(text: _taxDeductionSection ?? ''),
                decoration: const InputDecoration(
                  labelText: 'Tax Deduction Section',
                  hintText: 'e.g., 80G, 80GGA',
                ),
                onChanged: (value) {
                  _taxDeductionSection = value.trim().isEmpty ? null : value.trim();
                },
              ),
            ],
            const SizedBox(height: 16),
            TextFormField(
              controller: _receiptNumberController,
              decoration: const InputDecoration(
                labelText: 'Receipt Number',
              ),
            ),
            const SizedBox(height: 16),
            ListTile(
              title: const Text('Receipt Date'),
              subtitle: Text(_receiptDate != null 
                  ? DateFormat('MMM dd, yyyy').format(_receiptDate!)
                  : 'Not set'),
              trailing: const Icon(Icons.calendar_today),
              onTap: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: _receiptDate ?? DateTime.now(),
                  firstDate: DateTime(2000),
                  lastDate: DateTime.now(),
                );
                if (date != null) {
                  setState(() {
                    _receiptDate = date;
                  });
                }
              },
            ),
            const SizedBox(height: 16),
            SwitchListTile(
              title: const Text('Link to Monthly Contributions'),
              subtitle: const Text('Select which months this donation covers'),
              value: _showMonthSelector,
              onChanged: (value) {
                setState(() {
                  _showMonthSelector = value;
                  if (!value) {
                    _selectedMonths.clear();
                  }
                });
              },
            ),
            if (_showMonthSelector) ...[
              const SizedBox(height: 16),
              MonthSelectorWidget(
                selectedMonths: _selectedMonths,
                donationAmount: _amountController.text.isNotEmpty 
                    ? double.tryParse(_amountController.text) 
                    : null,
                onMonthsSelected: (months) {
                  setState(() {
                    _selectedMonths = months;
                  });
                },
              ),
            ],
            const SizedBox(height: 16),
            TextFormField(
              controller: _notesController,
              decoration: const InputDecoration(
                labelText: 'Notes',
              ),
              minLines: 1,
              maxLines: 3,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _isLoading ? null : _saveDonation,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: _isLoading
                  ? const CircularProgressIndicator()
                  : Text(widget.donation != null ? 'Update Donation' : 'Create Donation'),
            ),
          ],
        ),
      ),
    );
  }
}

