import 'package:flutter/material.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart' as loading_animation_widget;
import '../../../core/utils/currency_formatter.dart';
import '../data/services/bank_account_api_service.dart';
import '../domain/models/bank_account_model.dart';
import 'create_bank_account_screen.dart';
import 'bank_account_detail_screen.dart';

class BankAccountDashboardScreen extends StatefulWidget {
  const BankAccountDashboardScreen({super.key});

  @override
  State<BankAccountDashboardScreen> createState() => _BankAccountDashboardScreenState();
}

class _BankAccountDashboardScreenState extends State<BankAccountDashboardScreen>
    with AutomaticKeepAliveClientMixin, SingleTickerProviderStateMixin {
  final BankAccountApiService _apiService = BankAccountApiService();
  final ScrollController _scrollController = ScrollController();

  BankAccountSummary? _summary;
  List<BankAccount> _bankAccounts = [];
  bool _isLoadingSummary = true;
  bool _isLoadingList = true;
  String? _error;

  // Filter
  String? _selectedBankName;
  String? _selectedAccountType;
  bool _isFilterChanging = false;

  // Animation
  late AnimationController _animationController;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _scrollController.addListener(_onScroll);
    _loadInitialData();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      // Could implement pagination here if needed
    }
  }

  Future<void> _loadInitialData() async {
    setState(() {
      _isLoadingSummary = true;
      _isLoadingList = true;
      _error = null;
    });

    await Future.wait([_loadSummary(), _loadBankAccounts()]);

    if (mounted) {
      _animationController.forward();
    }
  }

  Future<void> _loadSummary() async {
    try {
      final summary = await _apiService.getBankAccountsSummary();
      if (mounted) {
        setState(() {
          _summary = summary;
          _isLoadingSummary = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _isLoadingSummary = false;
        });
      }
    }
  }

  Future<void> _loadBankAccounts() async {
    try {
      final accounts = await _apiService.getBankAccounts(
        bankName: _selectedBankName,
        accountType: _selectedAccountType,
      );
      if (mounted) {
        setState(() {
          _bankAccounts = accounts;
          _isLoadingList = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _isLoadingList = false;
        });
      }
    }
  }

  Future<void> _refreshData() async {
    await _loadInitialData();
  }

  void _changeFilters(String? bankName, String? accountType) async {
    setState(() {
      _selectedBankName = bankName;
      _selectedAccountType = accountType;
      _isFilterChanging = true;
    });
    await _loadBankAccounts();
    if (mounted) {
      setState(() {
        _isFilterChanging = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        title: Text(
          'Bank Accounts',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          IconButton(
            onPressed: _refreshData,
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: _buildBody(theme, colorScheme),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const CreateBankAccountScreen(),
            ),
          );
          if (result == true) {
            _refreshData();
          }
        },
        icon: const Icon(Icons.add),
        label: const Text('Add Account'),
      ),
    );
  }

  Widget _buildBody(ThemeData theme, ColorScheme colorScheme) {
    if (_error != null && _bankAccounts.isEmpty && !_isLoadingList) {
      return _buildErrorState(theme, colorScheme);
    }

    return RefreshIndicator(
      onRefresh: _refreshData,
      child: _buildContent(theme, colorScheme),
    );
  }

  Widget _buildContent(ThemeData theme, ColorScheme colorScheme) {
    return SingleChildScrollView(
      controller: _scrollController,
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Summary Cards
          if (_isLoadingSummary)
            _buildSummarySkeletonLoader(colorScheme)
          else if (_summary != null)
            _buildSummaryCards(theme, colorScheme),

          const SizedBox(height: 20),

          // Filters
          _buildFilters(theme, colorScheme),

          const SizedBox(height: 20),

          // Bank Accounts List
          if (_isFilterChanging)
            _buildFilterLoadingState(colorScheme)
          else if (_bankAccounts.isEmpty && !_isLoadingList)
            _buildEmptyState(theme, colorScheme)
          else if (_isLoadingList)
            _buildLoadingState(colorScheme)
          else
            ..._bankAccounts.asMap().entries.map((entry) {
              return FadeTransition(
                opacity: Tween<double>(begin: 0, end: 1).animate(
                  CurvedAnimation(
                    parent: _animationController,
                    curve: Interval(
                      (entry.key * 0.1).clamp(0.0, 1.0),
                      ((entry.key * 0.1) + 0.3).clamp(0.0, 1.0),
                      curve: Curves.easeOut,
                    ),
                  ),
                ),
                child: _buildBankAccountCard(entry.value, theme, colorScheme),
              );
            }).toList(),
        ],
      ),
    );
  }

  Widget _buildSummaryCards(ThemeData theme, ColorScheme colorScheme) {
    return Row(
      children: [
        Expanded(
          child: _buildSummaryCard(
            theme,
            colorScheme,
            'Total Accounts',
            '${_summary?.totalAccounts ?? 0}',
            Icons.account_balance,
            colorScheme.primary,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildSummaryCard(
            theme,
            colorScheme,
            'Total Balance',
            CurrencyFormatter.format(_summary?.totalBalance ?? 0),
            Icons.currency_rupee,
            colorScheme.secondary,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildSummaryCard(
            theme,
            colorScheme,
            'Active',
            '${_summary?.activeAccounts ?? 0}',
            Icons.check_circle_outline,
            colorScheme.tertiary,
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryCard(
    ThemeData theme,
    ColorScheme colorScheme,
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            color.withValues(alpha: 0.15),
            color.withValues(alpha: 0.08),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: color.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            title,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurface.withValues(alpha: 0.7),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilters(ThemeData theme, ColorScheme colorScheme) {
    return Row(
      children: [
        Expanded(
          child: DropdownButtonFormField<String>(
            value: _selectedBankName,
            isExpanded: true,
            decoration: InputDecoration(
              labelText: 'Bank',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            ),
            items: [
              const DropdownMenuItem<String>(
                value: null,
                child: Text('All Banks'),
              ),
              ..._getBankNames().map((bank) {
                return DropdownMenuItem<String>(
                  value: bank,
                  child: Text(_formatBankName(bank)),
                );
              }),
            ],
            onChanged: (value) => _changeFilters(value, _selectedAccountType),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: DropdownButtonFormField<String>(
            value: _selectedAccountType,
            isExpanded: true,
            decoration: InputDecoration(
              labelText: 'Account Type',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            ),
            items: [
              const DropdownMenuItem<String>(
                value: null,
                child: Text('All Types'),
              ),
              ..._getAccountTypes().map((type) {
                return DropdownMenuItem<String>(
                  value: type,
                  child: Text(_formatAccountType(type)),
                );
              }),
            ],
            onChanged: (value) => _changeFilters(_selectedBankName, value),
          ),
        ),
      ],
    );
  }

  Widget _buildBankAccountCard(BankAccount account, ThemeData theme, ColorScheme colorScheme) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => BankAccountDetailScreen(account: account),
            ),
          );
          if (result == true) {
            _refreshData();
          }
        },
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _formatBankName(account.bankName),
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _formatAccountType(account.accountType),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurface.withValues(alpha: 0.6),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (account.isPrimary)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: colorScheme.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'PRIMARY',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: colorScheme.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Account Number',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurface.withValues(alpha: 0.6),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        account.accountNumberLast4 != null
                            ? '****${account.accountNumberLast4}'
                            : '****',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w500,
                          letterSpacing: 2,
                        ),
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        'Balance',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurface.withValues(alpha: 0.6),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        CurrencyFormatter.format(account.currentBalance),
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              if (account.ifscCode.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  'IFSC: ${account.ifscCode}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurface.withValues(alpha: 0.6),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  List<String> _getBankNames() {
    return [
      'state_bank_of_india',
      'hdfc_bank',
      'icici_bank',
      'axis_bank',
      'kotak_mahindra_bank',
      'punjab_national_bank',
      'bank_of_baroda',
      'union_bank_of_india',
      'indian_bank',
      'canara_bank',
      'indian_overseas_bank',
      'central_bank_of_india',
      'idbi_bank',
      'yes_bank',
      'federal_bank',
      'south_indian_bank',
      'karur_vyasa_bank',
      'dcb_bank',
      'rbl_bank',
      'bandhan_bank',
      'other',
    ];
  }

  List<String> _getAccountTypes() {
    return [
      'savings',
      'current',
      'salary',
      'fixed_deposit',
      'recurring_deposit',
      'nro',
      'nre',
      'fcnr',
      'other',
    ];
  }

  String _formatBankName(String bankName) {
    return bankName
        .split('_')
        .map((word) => word[0].toUpperCase() + word.substring(1))
        .join(' ');
  }

  String _formatAccountType(String accountType) {
    return accountType
        .split('_')
        .map((word) => word[0].toUpperCase() + word.substring(1))
        .join(' ');
  }

  Widget _buildSummarySkeletonLoader(ColorScheme colorScheme) {
    return Row(
      children: List.generate(3, (index) => Expanded(
        child: Container(
          height: 100,
          margin: EdgeInsets.only(right: index < 2 ? 12 : 0),
          decoration: BoxDecoration(
            color: colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      )),
    );
  }

  Widget _buildFilterLoadingState(ColorScheme colorScheme) {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Center(
        child: loading_animation_widget.LoadingAnimationWidget.progressiveDots(
          color: colorScheme.primary,
          size: 40,
        ),
      ),
    );
  }

  Widget _buildLoadingState(ColorScheme colorScheme) {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Center(
        child: loading_animation_widget.LoadingAnimationWidget.progressiveDots(
          color: colorScheme.primary,
          size: 40,
        ),
      ),
    );
  }

  Widget _buildEmptyState(ThemeData theme, ColorScheme colorScheme) {
    return Padding(
      padding: const EdgeInsets.all(48),
      child: Center(
        child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.account_balance_outlined,
            size: 64,
            color: colorScheme.onSurface.withValues(alpha: 0.3),
          ),
          const SizedBox(height: 16),
          Text(
            'No Bank Accounts',
            style: theme.textTheme.titleMedium?.copyWith(
              color: colorScheme.onSurface.withValues(alpha: 0.6),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Add your first bank account to get started',
            style: theme.textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurface.withValues(alpha: 0.5),
            ),
            textAlign: TextAlign.center,
          ),
        ],
        ),
      ),
    );
  }

  Widget _buildErrorState(ThemeData theme, ColorScheme colorScheme) {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Center(
        child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline,
            size: 64,
            color: colorScheme.error,
          ),
          const SizedBox(height: 16),
          Text(
            'Error Loading Accounts',
            style: theme.textTheme.titleMedium?.copyWith(
              color: colorScheme.error,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _error ?? 'Unknown error',
            style: theme.textTheme.bodySmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: _refreshData,
            icon: const Icon(Icons.refresh),
            label: const Text('Retry'),
          ),
        ],
        ),
      ),
    );
  }
}

