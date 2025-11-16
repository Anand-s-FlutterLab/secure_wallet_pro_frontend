import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../domain/models/monthly_contribution_model.dart';
import '../../data/services/donation_api_service.dart';

class MonthSelectorWidget extends StatefulWidget {
  final List<String>? selectedMonths;
  final double? donationAmount;
  final Function(List<String>) onMonthsSelected;

  const MonthSelectorWidget({
    super.key,
    this.selectedMonths,
    this.donationAmount,
    required this.onMonthsSelected,
  });

  @override
  State<MonthSelectorWidget> createState() => _MonthSelectorWidgetState();
}

class _MonthSelectorWidgetState extends State<MonthSelectorWidget> {
  final DonationApiService _donationApiService = DonationApiService();
  
  List<MonthlyContributionModel> _pendingContributions = [];
  List<String> _selectedMonths = [];
  bool _isLoading = true;
  double _totalSelectedAmount = 0.0;

  @override
  void initState() {
    super.initState();
    _selectedMonths = widget.selectedMonths ?? [];
    _loadPendingContributions();
  }

  Future<void> _loadPendingContributions() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final contributions = await _donationApiService.getMonthlyContributions(
        includeContributed: false,
      );
      
      if (mounted) {
        setState(() {
          _pendingContributions = contributions
            ..sort((a, b) => b.contributionMonth.compareTo(a.contributionMonth));
          _isLoading = false;
          _calculateTotal();
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _calculateTotal() {
    _totalSelectedAmount = 0.0;
    for (final monthStr in _selectedMonths) {
      final monthDate = DateTime.parse('$monthStr-01');
      final contribution = _pendingContributions.firstWhere(
        (c) => c.contributionMonth.year == monthDate.year &&
               c.contributionMonth.month == monthDate.month,
        orElse: () => _pendingContributions.first,
      );
      _totalSelectedAmount += contribution.expectedContribution;
    }
  }

  void _toggleMonth(String monthStr) {
    setState(() {
      if (_selectedMonths.contains(monthStr)) {
        _selectedMonths.remove(monthStr);
      } else {
        _selectedMonths.add(monthStr);
      }
      _selectedMonths.sort();
      _calculateTotal();
      widget.onMonthsSelected(_selectedMonths);
    });
  }

  void _selectAllPending() {
    setState(() {
      _selectedMonths = _pendingContributions
          .map((c) => '${c.contributionMonth.year}-${c.contributionMonth.month.toString().padLeft(2, '0')}')
          .toList();
      _selectedMonths.sort();
      _calculateTotal();
      widget.onMonthsSelected(_selectedMonths);
    });
  }

  void _clearSelection() {
    setState(() {
      _selectedMonths.clear();
      _totalSelectedAmount = 0.0;
      widget.onMonthsSelected(_selectedMonths);
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_pendingContributions.isEmpty) {
      return Card(
        color: Colors.blue.shade50,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              const Icon(Icons.check_circle_outline, color: Colors.blue, size: 48),
              const SizedBox(height: 8),
              const Text(
                'All monthly contributions are covered!',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              const Text(
                'No pending months to select.',
                style: TextStyle(fontSize: 14, color: Colors.grey),
              ),
            ],
          ),
        ),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Select Months This Donation Covers',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Row(
                  children: [
                    TextButton(
                      onPressed: _selectAllPending,
                      child: const Text('Select All'),
                    ),
                    TextButton(
                      onPressed: _clearSelection,
                      child: const Text('Clear'),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (widget.donationAmount != null && widget.donationAmount! > 0) ...[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Donation Amount',
                          style: TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                        Text(
                          CurrencyFormatter.format(widget.donationAmount!),
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.blue,
                          ),
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        const Text(
                          'Selected Months Total',
                          style: TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                        Text(
                          CurrencyFormatter.format(_totalSelectedAmount),
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: _totalSelectedAmount <= (widget.donationAmount ?? 0)
                                ? Colors.green
                                : Colors.orange,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
            ],
            const SizedBox(height: 8),
            const Text(
              'Pending Monthly Contributions',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.orange,
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 200,
              child: ListView.builder(
                itemCount: _pendingContributions.length,
                itemBuilder: (context, index) {
                  final contribution = _pendingContributions[index];
                  final monthStr = '${contribution.contributionMonth.year}-${contribution.contributionMonth.month.toString().padLeft(2, '0')}';
                  final isSelected = _selectedMonths.contains(monthStr);

                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    color: isSelected ? Colors.blue.shade50 : null,
                    child: CheckboxListTile(
                      value: isSelected,
                      onChanged: (value) => _toggleMonth(monthStr),
                      title: Text(
                        DateFormat('MMMM yyyy').format(contribution.contributionMonth),
                        style: TextStyle(
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                      subtitle: Text(
                        'Expected: ${CurrencyFormatter.format(contribution.expectedContribution)}',
                        style: const TextStyle(fontSize: 12),
                      ),
                      secondary: Icon(
                        isSelected ? Icons.check_circle : Icons.radio_button_unchecked,
                        color: isSelected ? Colors.blue : Colors.grey,
                      ),
                    ),
                  );
                },
              ),
            ),
            if (_selectedMonths.isNotEmpty) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline, color: Colors.green),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '${_selectedMonths.length} month${_selectedMonths.length > 1 ? 's' : ''} selected',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

