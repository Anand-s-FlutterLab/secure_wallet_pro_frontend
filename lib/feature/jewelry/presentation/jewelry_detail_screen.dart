import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import '../../../core/utils/currency_formatter.dart';
import '../data/services/jewelry_api_service.dart';
import '../domain/models/jewelry_item_model.dart';
import 'create_jewelry_item_screen.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:io';

class JewelryDetailScreen extends StatefulWidget {
  final String jewelryItemId;

  const JewelryDetailScreen({super.key, required this.jewelryItemId});

  @override
  State<JewelryDetailScreen> createState() => _JewelryDetailScreenState();
}

class _JewelryDetailScreenState extends State<JewelryDetailScreen>
    with SingleTickerProviderStateMixin {
  final JewelryApiService _apiService = JewelryApiService();
  JewelryItem? _jewelryItem;
  List<JewelryDocument> _documents = [];
  bool _isLoading = true;
  bool _isUpdatingValuation = false;
  bool _isUploadingDocuments = false;
  String? _error;
  late AnimationController _animationController;
  final DateFormat _dateFormatter = DateFormat('dd MMM yyyy');

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _loadJewelryDetails();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _loadJewelryDetails() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final item = await _apiService.getJewelryItemById(widget.jewelryItemId);
      final documents = await _apiService.getJewelryDocuments(widget.jewelryItemId);
      
      if (mounted) {
        setState(() {
          _jewelryItem = item;
          _documents = documents;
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

  Future<void> _updateValuation() async {
    setState(() {
      _isUpdatingValuation = true;
    });

    try {
      final updatedItem = await _apiService.updateJewelryValuation(widget.jewelryItemId);
      if (mounted) {
        setState(() {
          _jewelryItem = updatedItem;
          _isUpdatingValuation = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Valuation updated successfully'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isUpdatingValuation = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to update valuation: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _uploadDocuments() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.any,
        allowMultiple: true,
      );

      if (result != null && result.files.isNotEmpty) {
        setState(() {
          _isUploadingDocuments = true;
        });

        final files = result.files
            .where((file) => file.path != null)
            .map((file) => File(file.path!))
            .toList();

        await _apiService.uploadJewelryDocuments(
          widget.jewelryItemId,
          files,
          documentType: 'certificate',
        );

        if (mounted) {
          setState(() {
            _isUploadingDocuments = false;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Documents uploaded successfully'),
              backgroundColor: Colors.green,
            ),
          );
          _loadJewelryDetails();
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isUploadingDocuments = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to upload documents: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _deleteJewelry() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Jewelry Item'),
        content: const Text(
          'Are you sure you want to delete this jewelry item? This action cannot be undone.',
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
        await _apiService.deleteJewelryItem(widget.jewelryItemId);
        if (mounted) {
          Navigator.pop(context, true);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Jewelry item deleted successfully'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to delete jewelry item: ${e.toString()}'),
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
        elevation: 0,
        backgroundColor: Colors.transparent,
        title: Text(
          'Jewelry Details',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          if (_jewelryItem != null)
            PopupMenuButton<String>(
              onSelected: (value) async {
                if (value == 'edit') {
                  final result = await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => CreateJewelryItemScreen(
                        existingJewelry: _jewelryItem,
                      ),
                    ),
                  );
                  if (result == true) {
                    _loadJewelryDetails();
                  }
                } else if (value == 'delete') {
                  _deleteJewelry();
                }
              },
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'edit',
                  child: Row(
                    children: [
                      Icon(Icons.edit, size: 20),
                      SizedBox(width: 8),
                      Text('Edit'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'delete',
                  child: Row(
                    children: [
                      Icon(Icons.delete, size: 20, color: Colors.red),
                      SizedBox(width: 8),
                      Text('Delete', style: TextStyle(color: Colors.red)),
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
                size: 40,
              ),
            )
          : _error != null
              ? _buildErrorState(theme, colorScheme)
              : _jewelryItem != null
                  ? _buildContent(theme, colorScheme)
                  : const SizedBox(),
    );
  }

  Widget _buildContent(ThemeData theme, ColorScheme colorScheme) {
    final item = _jewelryItem!;
    final metalColor = item.metalType == 'gold'
        ? Colors.amber.shade700
        : Colors.grey.shade600;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Card with Current Value
          FadeTransition(
            opacity: Tween<double>(begin: 0, end: 1).animate(
              CurvedAnimation(
                parent: _animationController,
                curve: const Interval(0.0, 0.3, curve: Curves.easeOut),
              ),
            ),
            child: _buildHeaderCard(item, metalColor, theme, colorScheme),
          ),

          const SizedBox(height: 20),

          // Basic Information
          FadeTransition(
            opacity: Tween<double>(begin: 0, end: 1).animate(
              CurvedAnimation(
                parent: _animationController,
                curve: const Interval(0.1, 0.4, curve: Curves.easeOut),
              ),
            ),
            child: _buildSectionCard(
              'Basic Information',
              Icons.info_outline,
              [
                _buildDetailRow('Name', item.name, theme, colorScheme),
                if (item.description != null)
                  _buildDetailRow('Description', item.description!, theme, colorScheme),
                if (item.jewelryType != null)
                  _buildDetailRow(
                    'Type',
                    item.jewelryType!.replaceAll('_', ' ').toUpperCase(),
                    theme,
                    colorScheme,
                  ),
                _buildDetailRow(
                  'Metal Type',
                  item.metalType.toUpperCase(),
                  theme,
                  colorScheme,
                  valueColor: metalColor,
                ),
                _buildDetailRow('Purity', item.purity.toUpperCase(), theme, colorScheme),
                _buildDetailRow(
                  'Weight',
                  '${item.weightGrams.toStringAsFixed(2)} grams',
                  theme,
                  colorScheme,
                ),
              ],
              theme,
              colorScheme,
            ),
          ),

          const SizedBox(height: 20),

          // Valuation Details
          FadeTransition(
            opacity: Tween<double>(begin: 0, end: 1).animate(
              CurvedAnimation(
                parent: _animationController,
                curve: const Interval(0.2, 0.5, curve: Curves.easeOut),
              ),
            ),
            child: _buildSectionCard(
              'Valuation Details',
              Icons.calculate,
              [
                if (item.currentMetalPricePerGram != null)
                  _buildDetailRow(
                    'Current Metal Price',
                    '${CurrencyFormatter.format(item.currentMetalPricePerGram!)}/gram',
                    theme,
                    colorScheme,
                  ),
                if (item.currentValuation != null)
                  _buildDetailRow(
                    'Current Valuation',
                    CurrencyFormatter.format(item.currentValuation!),
                    theme,
                    colorScheme,
                    valueColor: colorScheme.primary,
                    isBold: true,
                  ),
                if (item.lastValuationCalculatedAt != null)
                  _buildDetailRow(
                    'Last Updated',
                    _dateFormatter.format(item.lastValuationCalculatedAt!),
                    theme,
                    colorScheme,
                  ),
                _buildDetailRow(
                  'Wastage',
                  '${item.wastagePercent.toStringAsFixed(2)}%',
                  theme,
                  colorScheme,
                ),
                _buildDetailRow(
                  'Making Charges',
                  '${item.makingChargesType == 'flat' ? 'Flat' : 'Per Gram'}: ${CurrencyFormatter.format(item.makingChargesAmount)}',
                  theme,
                  colorScheme,
                ),
                if (item.additionalStonesValue > 0)
                  _buildDetailRow(
                    'Stones Value',
                    CurrencyFormatter.format(item.additionalStonesValue),
                    theme,
                    colorScheme,
                  ),
                if (item.taxPercent > 0)
                  _buildDetailRow(
                    'Tax',
                    '${item.taxPercent.toStringAsFixed(2)}%',
                    theme,
                    colorScheme,
                  ),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: _isUpdatingValuation ? null : _updateValuation,
                  child: _isUpdatingValuation
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.refresh, size: 18),
                            SizedBox(width: 8),
                            Text('Refresh Valuation'),
                          ],
                        ),
                ),
              ],
              theme,
              colorScheme,
            ),
          ),

          const SizedBox(height: 20),

          // Purchase Details (if available)
          if (item.purchaseDate != null || item.purchasePrice != null)
            FadeTransition(
              opacity: Tween<double>(begin: 0, end: 1).animate(
                CurvedAnimation(
                  parent: _animationController,
                  curve: const Interval(0.3, 0.6, curve: Curves.easeOut),
                ),
              ),
              child: _buildSectionCard(
                'Purchase Details',
                Icons.shopping_bag,
                [
                  if (item.purchaseDate != null)
                    _buildDetailRow(
                      'Purchase Date',
                      _dateFormatter.format(item.purchaseDate!),
                      theme,
                      colorScheme,
                    ),
                  if (item.purchasePrice != null)
                    _buildDetailRow(
                      'Purchase Price',
                      CurrencyFormatter.format(item.purchasePrice!),
                      theme,
                      colorScheme,
                    ),
                  if (item.purchaseLocation != null)
                    _buildDetailRow(
                      'Purchase Location',
                      item.purchaseLocation!,
                      theme,
                      colorScheme,
                    ),
                ],
                theme,
                colorScheme,
              ),
            ),

          if (item.purchaseDate != null || item.purchasePrice != null)
            const SizedBox(height: 20),

          // Notes
          if (item.notes != null)
            FadeTransition(
              opacity: Tween<double>(begin: 0, end: 1).animate(
                CurvedAnimation(
                  parent: _animationController,
                  curve: const Interval(0.4, 0.7, curve: Curves.easeOut),
                ),
              ),
              child: _buildSectionCard(
                'Notes',
                Icons.notes,
                [
                  Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Text(
                      item.notes!,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurface,
                      ),
                    ),
                  ),
                ],
                theme,
                colorScheme,
              ),
            ),

          if (item.notes != null) const SizedBox(height: 20),

          // Documents Section
          FadeTransition(
            opacity: Tween<double>(begin: 0, end: 1).animate(
              CurvedAnimation(
                parent: _animationController,
                curve: const Interval(0.5, 1.0, curve: Curves.easeOut),
              ),
            ),
            child: _buildDocumentsSection(theme, colorScheme),
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderCard(
    JewelryItem item,
    Color metalColor,
    ThemeData theme,
    ColorScheme colorScheme,
  ) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            metalColor.withValues(alpha: 0.2),
            metalColor.withValues(alpha: 0.1),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: metalColor.withValues(alpha: 0.3),
          width: 1.5,
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: metalColor.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.diamond,
                  color: metalColor,
                  size: 32,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: metalColor.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '${item.metalType.toUpperCase()} • ${item.purity.toUpperCase()}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: metalColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: colorScheme.surface,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Current Value',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurface.withValues(alpha: 0.7),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.currentValuation != null
                          ? CurrencyFormatter.format(item.currentValuation!)
                          : 'Calculating...',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: colorScheme.primary,
                      ),
                    ),
                  ],
                ),
                if (item.currentValuation != null)
                  Icon(
                    Icons.trending_up,
                    color: Colors.green,
                    size: 32,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionCard(
    String title,
    IconData icon,
    List<Widget> children,
    ThemeData theme,
    ColorScheme colorScheme,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: colorScheme.shadow.withValues(alpha: 0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(icon, color: colorScheme.primary, size: 24),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(children: children),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(
    String label,
    String value,
    ThemeData theme,
    ColorScheme colorScheme, {
    Color? valueColor,
    bool isBold = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurface.withValues(alpha: 0.7),
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              value,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: valueColor ?? colorScheme.onSurface,
                fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              ),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDocumentsSection(ThemeData theme, ColorScheme colorScheme) {
    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: colorScheme.shadow.withValues(alpha: 0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(Icons.description, color: colorScheme.primary, size: 24),
                const SizedBox(width: 12),
                Text(
                  'Documents',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.all(16),
            child: _documents.isEmpty
                ? Column(
                    children: [
                      Icon(
                        Icons.description_outlined,
                        size: 48,
                        color: colorScheme.onSurface.withValues(alpha: 0.3),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'No documents uploaded',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colorScheme.onSurface.withValues(alpha: 0.6),
                        ),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _isUploadingDocuments ? null : _uploadDocuments,
                        child: _isUploadingDocuments
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.upload, size: 18),
                                  SizedBox(width: 8),
                                  Text('Upload Documents'),
                                ],
                              ),
                      ),
                    ],
                  )
                : Column(
                    children: [
                      ..._documents.map((doc) => _buildDocumentCard(doc, theme, colorScheme)),
                      const SizedBox(height: 12),
                      OutlinedButton(
                        onPressed: _isUploadingDocuments ? null : _uploadDocuments,
                        child: _isUploadingDocuments
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.add, size: 18),
                                  SizedBox(width: 8),
                                  Text('Add More Documents'),
                                ],
                              ),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildDocumentCard(
    JewelryDocument doc,
    ThemeData theme,
    ColorScheme colorScheme,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(
          Icons.description,
          color: colorScheme.primary,
        ),
        title: Text(doc.originalFilename),
        subtitle: Text(
          '${(doc.fileSize / 1024).toStringAsFixed(2)} KB • ${_dateFormatter.format(doc.uploadedAt)}',
        ),
        trailing: doc.isPrimary
            ? Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'PRIMARY',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.onPrimaryContainer,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              )
            : null,
      ),
    );
  }

  Widget _buildErrorState(ThemeData theme, ColorScheme colorScheme) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(48.0),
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
              'Error Loading Jewelry',
              style: theme.textTheme.titleLarge?.copyWith(
                color: colorScheme.error,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _error ?? 'Unknown error',
              style: theme.textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _loadJewelryDetails,
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}

