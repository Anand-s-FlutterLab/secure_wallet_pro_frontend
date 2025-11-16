import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/utils/currency_formatter.dart';
import '../data/services/donation_api_service.dart';
import '../domain/models/donation_model.dart';
import 'create_donation_screen.dart';

class DonationDetailsScreen extends StatefulWidget {
  final String donationId;

  const DonationDetailsScreen({super.key, required this.donationId});

  @override
  State<DonationDetailsScreen> createState() => _DonationDetailsScreenState();
}

class _DonationDetailsScreenState extends State<DonationDetailsScreen> {
  final DonationApiService _donationApiService = DonationApiService();
  DonationModel? _donation;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadDonation();
  }

  Future<void> _loadDonation() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final donation = await _donationApiService.getDonationById(widget.donationId);
      if (mounted) {
        setState(() {
          _donation = donation;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _deleteDonation() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Donation'),
        content: const Text('Are you sure you want to delete this donation? This action cannot be undone.'),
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

    if (confirmed == true) {
      try {
        await _donationApiService.deleteDonation(widget.donationId);
        if (mounted) {
          Navigator.pop(context, true);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Donation deleted successfully'),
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
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Donation Details'),
        actions: [
          if (_donation != null) ...[
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () async {
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => CreateDonationScreen(donation: _donation),
                  ),
                );
                if (result == true) {
                  _loadDonation();
                }
              },
            ),
            IconButton(
              icon: const Icon(Icons.delete),
              onPressed: _deleteDonation,
            ),
          ],
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('Error: $_error'),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _loadDonation,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                )
              : _donation == null
                  ? const Center(child: Text('Donation not found'))
                  : SingleChildScrollView(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Card(
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _donation!.donationName,
                                    style: const TextStyle(
                                      fontSize: 24,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    CurrencyFormatter.format(_donation!.donationAmount),
                                    style: const TextStyle(
                                      fontSize: 32,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.green,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          _DetailRow(
                            label: 'Donation Type',
                            value: _donation!.donationType.toUpperCase(),
                          ),
                          _DetailRow(
                            label: 'Donation Date',
                            value: DateFormat('MMM dd, yyyy').format(_donation!.donationDate),
                          ),
                          if (_donation!.recipientName != null)
                            _DetailRow(
                              label: 'Recipient',
                              value: _donation!.recipientName!,
                            ),
                          if (_donation!.recipientAddress != null)
                            _DetailRow(
                              label: 'Address',
                              value: _donation!.recipientAddress!,
                            ),
                          if (_donation!.paymentMethod != null)
                            _DetailRow(
                              label: 'Payment Method',
                              value: _donation!.paymentMethod!,
                            ),
                          if (_donation!.paymentReference != null)
                            _DetailRow(
                              label: 'Payment Reference',
                              value: _donation!.paymentReference!,
                            ),
                          if (_donation!.isTaxDeductible) ...[
                            _DetailRow(
                              label: 'Tax Deductible',
                              value: 'Yes',
                            ),
                            if (_donation!.taxDeductionSection != null)
                              _DetailRow(
                                label: 'Tax Section',
                                value: _donation!.taxDeductionSection!,
                              ),
                          ],
                          if (_donation!.receiptNumber != null)
                            _DetailRow(
                              label: 'Receipt Number',
                              value: _donation!.receiptNumber!,
                            ),
                          if (_donation!.receiptDate != null)
                            _DetailRow(
                              label: 'Receipt Date',
                              value: DateFormat('MMM dd, yyyy').format(_donation!.receiptDate!),
                            ),
                          if (_donation!.coversMonths != null && _donation!.coversMonths!.isNotEmpty) ...[
                            const SizedBox(height: 16),
                            const Text(
                              'Covers Months',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: _donation!.coversMonths!.map((monthStr) {
                                final monthDate = DateTime.parse('$monthStr-01');
                                return Chip(
                                  avatar: const Icon(Icons.calendar_today, size: 18),
                                  label: Text(DateFormat('MMM yyyy').format(monthDate)),
                                  backgroundColor: Colors.blue.shade50,
                                );
                              }).toList(),
                            ),
                          ],
                          if (_donation!.notes != null) ...[
                            const SizedBox(height: 16),
                            const Text(
                              'Notes',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(_donation!.notes!),
                          ],
                        ],
                      ),
                    ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                color: Colors.grey,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

