import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../data/services/donation_api_service.dart';
import '../domain/models/salary_settings_model.dart';

class SalarySettingsScreen extends StatefulWidget {
  const SalarySettingsScreen({super.key});

  @override
  State<SalarySettingsScreen> createState() => _SalarySettingsScreenState();
}

class _SalarySettingsScreenState extends State<SalarySettingsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _donationApiService = DonationApiService();
  
  final _monthlySalaryController = TextEditingController();
  final _donationPercentageController = TextEditingController(text: '2.00');
  final _notesController = TextEditingController();
  
  DateTime _effectiveFrom = DateTime.now();
  String _currency = 'INR';
  bool _isLoading = false;
  SalarySettingsModel? _existingSettings;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    try {
      final settings = await _donationApiService.getSalarySettings();
      if (mounted && settings != null) {
        setState(() {
          _existingSettings = settings;
          _monthlySalaryController.text = settings.monthlySalary.toString();
          _donationPercentageController.text = settings.donationPercentage.toString();
          _currency = settings.currency;
          _notesController.text = settings.notes ?? '';
        });
      }
    } catch (e) {
      // Settings not found, use defaults
    }
  }

  @override
  void dispose() {
    _monthlySalaryController.dispose();
    _donationPercentageController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _saveSettings() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final settings = SalarySettingsModel(
        id: _existingSettings?.id ?? '',
        userId: '',
        monthlySalary: double.parse(_monthlySalaryController.text),
        donationPercentage: double.parse(_donationPercentageController.text),
        effectiveFrom: _effectiveFrom,
        currency: _currency,
        notes: _notesController.text.trim().isEmpty 
            ? null 
            : _notesController.text.trim(),
        createdAt: _existingSettings?.createdAt ?? DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await _donationApiService.setSalarySettings(settings);

      if (mounted) {
        Navigator.pop(context, true);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Salary settings saved successfully'),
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
    final monthlySalary = double.tryParse(_monthlySalaryController.text) ?? 0;
    final donationPercentage = double.tryParse(_donationPercentageController.text) ?? 2.0;
    final monthlyContribution = monthlySalary * donationPercentage / 100;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Salary Settings'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text(
              'Set your monthly salary to automatically track 2% donation contributions',
              style: TextStyle(fontSize: 14, color: Colors.grey),
            ),
            const SizedBox(height: 24),
            TextFormField(
              controller: _monthlySalaryController,
              decoration: const InputDecoration(
                labelText: 'Monthly Salary *',
                prefixText: '₹ ',
                hintText: 'Enter your monthly salary',
              ),
              keyboardType: TextInputType.number,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter monthly salary';
                }
                final salary = double.tryParse(value);
                if (salary == null || salary <= 0) {
                  return 'Please enter a valid salary amount';
                }
                return null;
              },
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _donationPercentageController,
              decoration: const InputDecoration(
                labelText: 'Donation Percentage *',
                suffixText: '%',
                hintText: '2.00',
              ),
              keyboardType: TextInputType.number,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter donation percentage';
                }
                final percentage = double.tryParse(value);
                if (percentage == null || percentage < 0 || percentage > 100) {
                  return 'Please enter a valid percentage (0-100)';
                }
                return null;
              },
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 16),
            Card(
              color: Colors.blue.shade50,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Monthly Expected Contribution',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '₹ ${monthlyContribution.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${donationPercentage}% of ₹ ${monthlySalary.toStringAsFixed(2)}',
                      style: const TextStyle(fontSize: 12),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            ListTile(
              title: const Text('Effective From'),
              subtitle: Text(DateFormat('MMM dd, yyyy').format(_effectiveFrom)),
              trailing: const Icon(Icons.calendar_today),
              onTap: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: _effectiveFrom,
                  firstDate: DateTime(2000),
                  lastDate: DateTime.now(),
                );
                if (date != null) {
                  setState(() {
                    _effectiveFrom = date;
                  });
                }
              },
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _currency,
              decoration: const InputDecoration(labelText: 'Currency'),
              items: const [
                DropdownMenuItem(value: 'INR', child: Text('INR - Indian Rupee')),
                DropdownMenuItem(value: 'USD', child: Text('USD - US Dollar')),
                DropdownMenuItem(value: 'EUR', child: Text('EUR - Euro')),
              ],
              onChanged: (value) {
                setState(() {
                  _currency = value!;
                });
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _notesController,
              decoration: const InputDecoration(
                labelText: 'Notes',
                hintText: 'Any additional notes about salary settings',
              ),
              maxLines: 3,
            ),
            if (_existingSettings != null) ...[
              const SizedBox(height: 16),
              Card(
                color: Colors.orange.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Note: Updating salary settings will create a new entry with the effective date.',
                        style: TextStyle(fontSize: 12),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Current settings effective from: ${DateFormat('MMM dd, yyyy').format(_existingSettings!.effectiveFrom)}',
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _isLoading ? null : _saveSettings,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: _isLoading
                  ? const CircularProgressIndicator()
                  : const Text('Save Settings'),
            ),
          ],
        ),
      ),
    );
  }
}

