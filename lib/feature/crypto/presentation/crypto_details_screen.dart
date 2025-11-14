import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import '../../../core/utils/currency_formatter.dart';
import '../data/services/crypto_api_service.dart';
import '../domain/models/crypto_model.dart';
import '../../../shared/widgets/documents_section_widget.dart';
import '../../../shared/models/document_model_extensions.dart';
import 'create_crypto_screen.dart';

class CryptoDetailsScreen extends StatefulWidget {
  final String cryptoId;

  const CryptoDetailsScreen({super.key, required this.cryptoId});

  @override
  State<CryptoDetailsScreen> createState() => _CryptoDetailsScreenState();
}

class _CryptoDetailsScreenState extends State<CryptoDetailsScreen>
    with SingleTickerProviderStateMixin {
  final CryptoApiService _cryptoApiService = CryptoApiService();
  CryptoModel? _cryptoDetails;
  bool _isLoading = true;
  String? _error;
  late AnimationController _animationController;
  bool _isUpdatingPrice = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _loadCryptoDetails();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _loadCryptoDetails() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final details = await _cryptoApiService.getCryptoDetails(widget.cryptoId);
      if (mounted) {
        setState(() {
          _cryptoDetails = details;
          _isLoading = false;
        });
        _animationController.forward();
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

  Future<void> _updatePrice() async {
    setState(() {
      _isUpdatingPrice = true;
    });

    try {
      await _cryptoApiService.updateCryptoPrices(cryptoId: widget.cryptoId);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Cryptocurrency price updated successfully'),
            backgroundColor: Colors.green,
          ),
        );
        _loadCryptoDetails();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to update price: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isUpdatingPrice = false;
        });
      }
    }
  }

  Future<void> _deleteCrypto() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Cryptocurrency'),
        content: const Text(
          'Are you sure you want to delete this cryptocurrency? This action cannot be undone.',
        ),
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
        await _cryptoApiService.deleteCrypto(widget.cryptoId);
        if (mounted) {
          Navigator.pop(context, true);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Cryptocurrency deleted successfully'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to delete cryptocurrency: ${e.toString()}'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(_cryptoDetails?.getDisplayName() ?? 'Crypto Details'),
        actions: [
          IconButton(
            icon: _isUpdatingPrice
                ? SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: colorScheme.primary,
                    ),
                  )
                : const Icon(Icons.price_change_rounded),
            onPressed: _isUpdatingPrice ? null : _updatePrice,
            tooltip: 'Refresh Price',
          ),
          if (_cryptoDetails != null)
            PopupMenuButton<String>(
              onSelected: (value) async {
                if (value == 'edit') {
                  final result = await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => CreateCryptoScreen(
                        existingCrypto: _cryptoDetails,
                      ),
                    ),
                  );
                  if (result == true) {
                    _loadCryptoDetails();
                  }
                } else if (value == 'delete') {
                  _deleteCrypto();
                }
              },
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'edit',
                  child: Row(
                    children: [
                      Icon(Icons.edit_outlined),
                      SizedBox(width: 8),
                      Text('Edit Cryptocurrency'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'delete',
                  child: Row(
                    children: [
                      Icon(Icons.delete_outline, color: Colors.red),
                      SizedBox(width: 8),
                      Text('Delete Cryptocurrency', style: TextStyle(color: Colors.red)),
                    ],
                  ),
                ),
              ],
            ),
        ],
      ),
      body: _isLoading
          ? Center(
              child: LoadingAnimationWidget.staggeredDotsWave(
                color: colorScheme.primary,
                size: 50,
              ),
            )
          : _error != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.error_outline, size: 64, color: colorScheme.error),
                      const SizedBox(height: 16),
                      Text(
                        'Error loading cryptocurrency',
                        style: theme.textTheme.titleLarge,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _error!,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colorScheme.onSurface.withValues(alpha: 0.7),
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton(
                        onPressed: _loadCryptoDetails,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                )
              : _cryptoDetails == null
                  ? const Center(child: Text('No data available'))
                  : RefreshIndicator(
                      onRefresh: _loadCryptoDetails,
                      child: SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.all(16),
                        child: FadeTransition(
                          opacity: _animationController,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            spacing: 24,
                            children: [
                              _buildHeaderCard(theme, colorScheme),
                              _buildPriceCard(theme, colorScheme),
                              _buildInvestmentCard(theme, colorScheme),
                              _buildDetailsCard(theme, colorScheme),
                              if (_cryptoDetails!.documents != null &&
                                  _cryptoDetails!.documents!.isNotEmpty)
                                DocumentsSectionWidget(
                                  documents: _cryptoDetails!.documents!
                                      .map((doc) => doc.toDocumentModel())
                                      .toList(),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
    );
  }

  Widget _buildHeaderCard(ThemeData theme, ColorScheme colorScheme) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            colorScheme.primaryContainer,
            colorScheme.primaryContainer.withValues(alpha: 0.5),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: colorScheme.shadow.withValues(alpha: 0.1),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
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
                      _cryptoDetails!.getDisplayName(),
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: colorScheme.onPrimaryContainer,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          Icons.currency_bitcoin,
                          size: 16,
                          color: colorScheme.onPrimaryContainer.withValues(alpha: 0.7),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          _cryptoDetails!.cryptoSymbol,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: colorScheme.onPrimaryContainer.withValues(alpha: 0.7),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: _cryptoDetails!.status == 'active'
                      ? Colors.green
                      : Colors.grey,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  _cryptoDetails!.status.toUpperCase(),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPriceCard(ThemeData theme, ColorScheme colorScheme) {
    final currencyFormatter = CurrencyFormatter.currency(decimalDigits: 2);
    final crypto = _cryptoDetails!;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: colorScheme.shadow.withValues(alpha: 0.08),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Current Price',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                crypto.currentPrice != null
                    ? currencyFormatter.format(crypto.currentPrice!)
                    : 'N/A',
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: colorScheme.primary,
                ),
              ),
              if (crypto.dayChangePercent != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: crypto.dayChangePercent! >= 0
                        ? Colors.green.withValues(alpha: 0.15)
                        : Colors.red.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        crypto.dayChangePercent! >= 0
                            ? Icons.trending_up
                            : Icons.trending_down,
                        size: 16,
                        color: crypto.dayChangePercent! >= 0
                            ? Colors.green
                            : Colors.red,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${crypto.dayChangePercent! >= 0 ? '+' : ''}${crypto.dayChangePercent!.toStringAsFixed(2)}%',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: crypto.dayChangePercent! >= 0
                              ? Colors.green
                              : Colors.red,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          if (crypto.lastUpdatedPrice != null) ...[
            const SizedBox(height: 12),
            Text(
              'Last updated: ${DateFormat('MMM dd, yyyy HH:mm').format(crypto.lastUpdatedPrice!)}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurface.withValues(alpha: 0.6),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildInvestmentCard(ThemeData theme, ColorScheme colorScheme) {
    final currencyFormatter = CurrencyFormatter.currency(decimalDigits: 2);
    final crypto = _cryptoDetails!;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: colorScheme.shadow.withValues(alpha: 0.08),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Investment Summary',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          _buildInfoRow(
            theme,
            colorScheme,
            'Quantity',
            crypto.quantity.toStringAsFixed(8),
          ),
          const SizedBox(height: 12),
          _buildInfoRow(
            theme,
            colorScheme,
            'Average Purchase Price',
            currencyFormatter.format(crypto.averagePurchasePrice),
          ),
          const SizedBox(height: 12),
          _buildInfoRow(
            theme,
            colorScheme,
            'Total Investment',
            currencyFormatter.format(crypto.totalInvestment),
          ),
          const SizedBox(height: 12),
          _buildInfoRow(
            theme,
            colorScheme,
            'Current Value',
            crypto.currentValue != null
                ? currencyFormatter.format(crypto.currentValue!)
                : 'N/A',
            valueColor: crypto.currentValue != null
                ? (crypto.isGain() ? Colors.green : Colors.red)
                : null,
          ),
          if (crypto.unrealizedGainLoss != null) ...[
            const SizedBox(height: 12),
            Divider(color: colorScheme.onSurface.withValues(alpha: 0.1)),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: (crypto.isGain() ? Colors.green : Colors.red)
                    .withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(
                      'Unrealized Gain/Loss',
                      style: theme.textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Flexible(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          crypto.isGain() ? Icons.trending_up : Icons.trending_down,
                          size: 20,
                          color: crypto.isGain() ? Colors.green : Colors.red,
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            '${crypto.isGain() ? '+' : ''}${currencyFormatter.format(crypto.unrealizedGainLoss!)}',
                            style: theme.textTheme.bodyLarge?.copyWith(
                              color: crypto.isGain() ? Colors.green : Colors.red,
                              fontWeight: FontWeight.bold,
                            ),
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (crypto.unrealizedGainLossPercent != null) ...[
              const SizedBox(height: 8),
              Center(
                child: Text(
                  '${crypto.isGain() ? '+' : ''}${crypto.unrealizedGainLossPercent!.toStringAsFixed(2)}%',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: crypto.isGain() ? Colors.green : Colors.red,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }

  Widget _buildDetailsCard(ThemeData theme, ColorScheme colorScheme) {
    final crypto = _cryptoDetails!;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: colorScheme.shadow.withValues(alpha: 0.08),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Details',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          if (crypto.exchangeName != null)
            _buildInfoRow(theme, colorScheme, 'Exchange', crypto.exchangeName!),
          if (crypto.exchangeName != null) const SizedBox(height: 12),
          if (crypto.walletType != null)
            _buildInfoRow(theme, colorScheme, 'Wallet Type', crypto.walletType!),
          if (crypto.walletType != null) const SizedBox(height: 12),
          if (crypto.marketCap != null)
            _buildInfoRow(
              theme,
              colorScheme,
              'Market Cap',
              '\$${(crypto.marketCap! / 1000000000).toStringAsFixed(2)}B',
            ),
          if (crypto.marketCap != null) const SizedBox(height: 12),
          if (crypto.volume24h != null)
            _buildInfoRow(
              theme,
              colorScheme,
              '24h Volume',
              '\$${(crypto.volume24h! / 1000000).toStringAsFixed(2)}M',
            ),
          if (crypto.volume24h != null) const SizedBox(height: 12),
          _buildInfoRow(
            theme,
            colorScheme,
            'Purchase Date',
            DateFormat('MMM dd, yyyy').format(crypto.purchaseDate),
          ),
          if (crypto.notes != null && crypto.notes!.isNotEmpty) ...[
            const SizedBox(height: 12),
            Divider(color: colorScheme.onSurface.withValues(alpha: 0.1)),
            const SizedBox(height: 12),
            Text(
              'Notes',
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              crypto.notes!,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurface.withValues(alpha: 0.7),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildInfoRow(
    ThemeData theme,
    ColorScheme colorScheme,
    String label,
    String value, {
    Color? valueColor,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: colorScheme.onSurface.withValues(alpha: 0.7),
          ),
        ),
        Text(
          value,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: valueColor ?? colorScheme.onSurface,
          ),
        ),
      ],
    );
  }
}

