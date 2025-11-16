import 'package:flutter/material.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart' as loading_animation_widget;
import '../../../core/utils/currency_formatter.dart';
import '../data/services/credit_card_api_service.dart';
import '../domain/models/credit_card_model.dart';
import 'create_credit_card_screen.dart';
import 'credit_card_detail_screen.dart';

class CreditCardDashboardScreen extends StatefulWidget {
  const CreditCardDashboardScreen({super.key});

  @override
  State<CreditCardDashboardScreen> createState() => _CreditCardDashboardScreenState();
}

class _CreditCardDashboardScreenState extends State<CreditCardDashboardScreen>
    with AutomaticKeepAliveClientMixin, SingleTickerProviderStateMixin {
  final CreditCardApiService _apiService = CreditCardApiService();
  final ScrollController _scrollController = ScrollController();

  CreditCardSummary? _summary;
  List<CreditCard> _creditCards = [];
  bool _isLoadingSummary = true;
  bool _isLoadingList = true;
  String? _error;

  // Filter
  String? _selectedBankName;
  String? _selectedCardType;
  String? _selectedCardNetwork;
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

    await Future.wait([_loadSummary(), _loadCreditCards()]);

    if (mounted) {
      _animationController.forward();
    }
  }

  Future<void> _loadSummary() async {
    try {
      final summary = await _apiService.getCreditCardsSummary();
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

  Future<void> _loadCreditCards() async {
    try {
      final cards = await _apiService.getCreditCards(
        bankName: _selectedBankName,
        cardType: _selectedCardType,
        cardNetwork: _selectedCardNetwork,
      );
      if (mounted) {
        setState(() {
          _creditCards = cards;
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

  void _changeFilters(String? bankName, String? cardType, String? cardNetwork) async {
    setState(() {
      _selectedBankName = bankName;
      _selectedCardType = cardType;
      _selectedCardNetwork = cardNetwork;
      _isFilterChanging = true;
    });
    await _loadCreditCards();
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
          'Credit Cards',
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
              builder: (context) => const CreateCreditCardScreen(),
            ),
          );
          if (result == true) {
            _refreshData();
          }
        },
        icon: const Icon(Icons.add),
        label: const Text('Add Card'),
      ),
    );
  }

  Widget _buildBody(ThemeData theme, ColorScheme colorScheme) {
    if (_error != null && _creditCards.isEmpty && !_isLoadingList) {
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

          // Credit Cards List
          if (_isFilterChanging)
            _buildFilterLoadingState(colorScheme)
          else if (_creditCards.isEmpty && !_isLoadingList)
            _buildEmptyState(theme, colorScheme)
          else if (_isLoadingList)
            _buildLoadingState(colorScheme)
          else
            ..._creditCards.asMap().entries.map((entry) {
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
                child: _buildCreditCardCard(entry.value, theme, colorScheme),
              );
            }).toList(),
        ],
      ),
    );
  }

  Widget _buildSummaryCards(ThemeData theme, ColorScheme colorScheme) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildSummaryCard(
                theme,
                colorScheme,
                'Total Cards',
                '${_summary?.totalCards ?? 0}',
                Icons.credit_card,
                colorScheme.primary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildSummaryCard(
                theme,
                colorScheme,
                'Total Limit',
                CurrencyFormatter.format(_summary?.totalCreditLimit ?? 0),
                Icons.account_balance_wallet,
                colorScheme.secondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildSummaryCard(
                theme,
                colorScheme,
                'Available',
                CurrencyFormatter.format(_summary?.totalAvailableCredit ?? 0),
                Icons.check_circle_outline,
                colorScheme.tertiary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildSummaryCard(
                theme,
                colorScheme,
                'Used',
                CurrencyFormatter.format(_summary?.totalCurrentBalance ?? 0),
                Icons.trending_up,
                Colors.orange,
              ),
            ),
          ],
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
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: DropdownButtonFormField<String>(
                value: _selectedBankName,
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
                onChanged: (value) => _changeFilters(value, _selectedCardType, _selectedCardNetwork),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: DropdownButtonFormField<String>(
                value: _selectedCardType,
                decoration: InputDecoration(
                  labelText: 'Card Type',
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
                  ..._getCardTypes().map((type) {
                    return DropdownMenuItem<String>(
                      value: type,
                      child: Text(_formatCardType(type)),
                    );
                  }),
                ],
                onChanged: (value) => _changeFilters(_selectedBankName, value, _selectedCardNetwork),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          value: _selectedCardNetwork,
          decoration: InputDecoration(
            labelText: 'Card Network',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          ),
          items: [
            const DropdownMenuItem<String>(
              value: null,
              child: Text('All Networks'),
            ),
            ..._getCardNetworks().map((network) {
              return DropdownMenuItem<String>(
                value: network,
                child: Text(_formatCardNetwork(network)),
              );
            }),
          ],
          onChanged: (value) => _changeFilters(_selectedBankName, _selectedCardType, value),
        ),
      ],
    );
  }

  Widget _buildCreditCardCard(CreditCard card, ThemeData theme, ColorScheme colorScheme) {
    final usagePercent = card.creditLimit > 0
        ? (card.currentBalance / card.creditLimit * 100).clamp(0, 100)
        : 0.0;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => CreditCardDetailScreen(card: card),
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
                          _formatBankName(card.bankName),
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Text(
                              _formatCardType(card.cardType),
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colorScheme.onSurface.withValues(alpha: 0.6),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: colorScheme.primary.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                _formatCardNetwork(card.cardNetwork),
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: colorScheme.primary,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  if (card.isPrimary)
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
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Card Number',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurface.withValues(alpha: 0.6),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        card.cardNumberLast4 != null
                            ? '**** **** **** ${card.cardNumberLast4}'
                            : '**** **** **** ****',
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
                        'Expires',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurface.withValues(alpha: 0.6),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        card.formattedExpiryDate,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Available Credit',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurface.withValues(alpha: 0.6),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        CurrencyFormatter.format(card.availableCredit),
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        'Used',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurface.withValues(alpha: 0.6),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${usagePercent.toStringAsFixed(1)}%',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: usagePercent > 80 ? Colors.red : Colors.orange,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: usagePercent / 100,
                  minHeight: 6,
                  backgroundColor: colorScheme.surfaceContainerHighest,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    usagePercent > 80 ? Colors.red : Colors.orange,
                  ),
                ),
              ),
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

  List<String> _getCardTypes() {
    return ['credit', 'debit', 'prepaid', 'virtual'];
  }

  List<String> _getCardNetworks() {
    return ['visa', 'mastercard', 'rupay', 'amex', 'diners_club', 'discover', 'other'];
  }

  String _formatBankName(String bankName) {
    return bankName
        .split('_')
        .map((word) => word[0].toUpperCase() + word.substring(1))
        .join(' ');
  }

  String _formatCardType(String cardType) {
    return cardType[0].toUpperCase() + cardType.substring(1);
  }

  String _formatCardNetwork(String network) {
    return network
        .split('_')
        .map((word) => word[0].toUpperCase() + word.substring(1))
        .join(' ');
  }

  Widget _buildSummarySkeletonLoader(ColorScheme colorScheme) {
    return Column(
      children: [
        Row(
          children: List.generate(2, (index) => Expanded(
            child: Container(
              height: 100,
              margin: EdgeInsets.only(right: index < 1 ? 12 : 0),
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          )),
        ),
        const SizedBox(height: 12),
        Row(
          children: List.generate(2, (index) => Expanded(
            child: Container(
              height: 100,
              margin: EdgeInsets.only(right: index < 1 ? 12 : 0),
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          )),
        ),
      ],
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
            Icons.credit_card_outlined,
            size: 64,
            color: colorScheme.onSurface.withValues(alpha: 0.3),
          ),
          const SizedBox(height: 16),
          Text(
            'No Credit Cards',
            style: theme.textTheme.titleMedium?.copyWith(
              color: colorScheme.onSurface.withValues(alpha: 0.6),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Add your first credit card to get started',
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
            'Error Loading Cards',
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

