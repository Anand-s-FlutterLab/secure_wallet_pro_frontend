import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/utils/currency_formatter.dart';
import '../data/services/donation_api_service.dart';
import '../domain/models/donation_model.dart';
import '../domain/models/donation_summary_model.dart';
import '../domain/models/salary_settings_model.dart';
import '../domain/models/monthly_contribution_model.dart';
import 'create_donation_screen.dart';
import 'donation_details_screen.dart';
import 'salary_settings_screen.dart';

class DonationDashboardScreen extends StatefulWidget {
  const DonationDashboardScreen({super.key});

  @override
  State<DonationDashboardScreen> createState() => _DonationDashboardScreenState();
}

class _DonationDashboardScreenState extends State<DonationDashboardScreen> {
  final DonationApiService _donationApiService = DonationApiService();
  
  DonationSummaryModel? _summary;
  List<DonationModel> _donations = [];
  List<MonthlyContributionModel> _monthlyContributions = [];
  SalarySettingsModel? _salarySettings;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final summary = await _donationApiService.getDonationSummary();
      final donations = await _donationApiService.getDonations(limit: 10);
      final contributions = await _donationApiService.getMonthlyContributions(
        includeContributed: true,
      );
      final salarySettings = await _donationApiService.getSalarySettings();

      if (mounted) {
        setState(() {
          _summary = summary;
          _donations = donations;
          _monthlyContributions = contributions;
          _salarySettings = salarySettings;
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Donations'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const SalarySettingsScreen(),
                ),
              );
              if (result == true) {
                _loadData();
              }
            },
            tooltip: 'Salary Settings',
          ),
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const CreateDonationScreen(),
                ),
              );
              if (result == true) {
                _loadData();
              }
            },
          ),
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
                        onPressed: _loadData,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _loadData,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildSummaryCards(),
                        const SizedBox(height: 24),
                        _buildMonthlyContributionSection(),
                        const SizedBox(height: 24),
                        _buildRecentDonationsSection(),
                      ],
                    ),
                  ),
                ),
    );
  }

  Widget _buildSummaryCards() {
    if (_summary == null) return const SizedBox();

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _SummaryCard(
                title: 'Total Donated',
                amount: _summary!.totalDonated,
                icon: Icons.volunteer_activism,
                color: Colors.green,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _SummaryCard(
                title: 'Expected',
                amount: _summary!.totalExpectedContribution,
                icon: Icons.trending_up,
                color: Colors.blue,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _SummaryCard(
                title: 'Pending',
                amount: _summary!.pendingContribution,
                icon: Icons.pending_actions,
                color: Colors.orange,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _SummaryCard(
                title: 'This Year',
                amount: _summary!.yearDonated,
                icon: Icons.calendar_today,
                color: Colors.purple,
              ),
            ),
          ],
        ),
        if (_salarySettings != null) ...[
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.account_balance_wallet, color: Colors.blue),
                      const SizedBox(width: 8),
                      Text(
                        'Monthly Salary: ${CurrencyFormatter.format(_salarySettings!.monthlySalary)}',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Monthly Contribution (${_salarySettings!.donationPercentage}%): ${CurrencyFormatter.format(_salarySettings!.monthlyExpectedContribution)}',
                    style: const TextStyle(fontSize: 14),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildMonthlyContributionSection() {
    final pendingContributions = _monthlyContributions
        .where((c) => !c.isContributed)
        .toList()
      ..sort((a, b) => b.contributionMonth.compareTo(a.contributionMonth));

    if (pendingContributions.isEmpty && _monthlyContributions.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              const Icon(Icons.info_outline, size: 48, color: Colors.grey),
              const SizedBox(height: 8),
              const Text(
                'No monthly contributions tracked yet',
                style: TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () async {
                  // Generate contributions for current year
                  final now = DateTime.now();
                  final startDate = DateTime(now.year, 1, 1);
                  try {
                    await _donationApiService.generateMonthlyContributions(
                      startDate: startDate.toIso8601String().split('T')[0],
                      endDate: now.toIso8601String().split('T')[0],
                    );
                    _loadData();
                  } catch (e) {
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Error: $e')),
                      );
                    }
                  }
                },
                child: const Text('Generate Monthly Contributions'),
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
            const Text(
              'Monthly Contributions',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            if (pendingContributions.isNotEmpty) ...[
              Text(
                'Pending Contributions (${pendingContributions.length} months)',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.orange,
                ),
              ),
              const SizedBox(height: 8),
              ...pendingContributions.take(5).map((contribution) {
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  color: Colors.orange.shade50,
                  child: ListTile(
                    leading: const Icon(Icons.pending_actions, color: Colors.orange),
                    title: Text(
                      DateFormat('MMMM yyyy').format(contribution.contributionMonth),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      'Expected: ${CurrencyFormatter.format(contribution.expectedContribution)}',
                      style: const TextStyle(fontSize: 12),
                    ),
                    trailing: Text(
                      CurrencyFormatter.format(contribution.expectedContribution),
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Colors.orange,
                      ),
                    ),
                  ),
                );
              }),
            ],
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Total Tracked: ${_monthlyContributions.length} months',
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
                TextButton(
                  onPressed: _showMonthlyContributionsDialog,
                  child: const Text('View All Months'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Contributed: ${_monthlyContributions.where((c) => c.isContributed).length} months | '
              'Pending: ${_monthlyContributions.where((c) => !c.isContributed).length} months',
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentDonationsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Recent Donations',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            TextButton(
              onPressed: () {
                // Navigate to full donations list
              },
              child: const Text('View All'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (_donations.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Center(
                child: Text('No donations yet'),
              ),
            ),
          )
        else
          ..._donations.map((donation) {
            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: _getDonationTypeColor(donation.donationType),
                  child: Icon(
                    _getDonationTypeIcon(donation.donationType),
                    color: Colors.white,
                  ),
                ),
                title: Text(donation.donationName),
                subtitle: Text(
                  '${DateFormat('MMM dd, yyyy').format(donation.donationDate)} • ${donation.donationType}',
                ),
                trailing: Text(
                  CurrencyFormatter.format(donation.donationAmount),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.green,
                  ),
                ),
                onTap: () async {
                  final result = await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => DonationDetailsScreen(donationId: donation.id),
                    ),
                  );
                  if (result == true) {
                    _loadData();
                  }
                },
              ),
            );
          }),
      ],
    );
  }

  Color _getDonationTypeColor(String type) {
    switch (type) {
      case 'religious':
        return Colors.purple;
      case 'charity':
        return Colors.blue;
      case 'ngo':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  IconData _getDonationTypeIcon(String type) {
    switch (type) {
      case 'religious':
        return Icons.temple_hindu;
      case 'charity':
        return Icons.favorite;
      case 'ngo':
        return Icons.handshake;
      default:
        return Icons.volunteer_activism;
    }
  }

  void _showMonthlyContributionsDialog() {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        child: Container(
          width: double.maxFinite,
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Monthly Contributions',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 400,
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: _monthlyContributions.length,
                  itemBuilder: (context, index) {
                    final contribution = _monthlyContributions[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      color: contribution.isContributed 
                          ? Colors.green.shade50 
                          : Colors.orange.shade50,
                      child: ListTile(
                        leading: Icon(
                          contribution.isContributed 
                              ? Icons.check_circle 
                              : Icons.pending_actions,
                          color: contribution.isContributed 
                              ? Colors.green 
                              : Colors.orange,
                        ),
                        title: Text(
                          DateFormat('MMMM yyyy').format(contribution.contributionMonth),
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Expected: ${CurrencyFormatter.format(contribution.expectedContribution)}',
                              style: const TextStyle(fontSize: 12),
                            ),
                            if (contribution.isContributed && contribution.actualDonationId != null)
                              const Text(
                                'Covered by donation',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.green,
                                  fontStyle: FontStyle.italic,
                                ),
                              ),
                          ],
                        ),
                        trailing: Text(
                          CurrencyFormatter.format(contribution.expectedContribution),
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: contribution.isContributed 
                                ? Colors.green 
                                : Colors.orange,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String title;
  final double amount;
  final IconData icon;
  final Color color;

  const _SummaryCard({
    required this.title,
    required this.amount,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(icon, color: color, size: 24),
                Text(
                  CurrencyFormatter.format(amount),
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: const TextStyle(
                fontSize: 12,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

