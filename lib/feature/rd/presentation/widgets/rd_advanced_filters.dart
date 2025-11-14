import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class RDAdvancedFilters extends StatefulWidget {
  final List<String> availableBanks;
  final List<int> availableTenures;
  final Function(String?, int?, int?) onFiltersChanged;
  final ColorScheme colorScheme;

  const RDAdvancedFilters({
    super.key,
    required this.availableBanks,
    required this.availableTenures,
    required this.onFiltersChanged,
    required this.colorScheme,
  });

  @override
  State<RDAdvancedFilters> createState() => _RDAdvancedFiltersState();
}

class _RDAdvancedFiltersState extends State<RDAdvancedFilters> {
  String? _selectedBank;
  int? _selectedTenure;
  int? _selectedMaturityMonth;

  void _showFilterBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: widget.colorScheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: DraggableScrollableSheet(
          initialChildSize: 0.7,
          minChildSize: 0.5,
          maxChildSize: 0.9,
          expand: false,
          builder: (context, scrollController) => Column(
            children: [
              // Handle bar
              Container(
                margin: const EdgeInsets.only(top: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: widget.colorScheme.onSurface.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              // Header
              Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Advanced Filters',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: widget.colorScheme.onSurface,
                      ),
                    ),
                    if (_hasActiveFilters())
                      TextButton(
                        onPressed: () {
                          setState(() {
                            _selectedBank = null;
                            _selectedTenure = null;
                            _selectedMaturityMonth = null;
                          });
                          widget.onFiltersChanged(null, null, null);
                        },
                        child: Text(
                          'Clear All',
                          style: TextStyle(
                            color: widget.colorScheme.primary,
                            fontSize: 14,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              // Filter content
              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  children: [
                    _buildBankFilter(),
                    const SizedBox(height: 24),
                    _buildTenureFilter(),
                    const SizedBox(height: 24),
                    _buildMaturityMonthFilter(),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
              // Apply button
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: widget.colorScheme.surface,
                  border: Border(
                    top: BorderSide(
                      color: widget.colorScheme.outline.withValues(alpha: 0.2),
                    ),
                  ),
                ),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () {
                      widget.onFiltersChanged(_selectedBank, _selectedTenure, _selectedMaturityMonth);
                      Navigator.pop(context);
                    },
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text('Apply Filters'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => _showFilterBottomSheet(context),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: widget.colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: widget.colorScheme.outline.withValues(alpha: 0.2),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(
                  Icons.filter_list,
                  size: 20,
                  color: widget.colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Advanced Filters',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: widget.colorScheme.onSurface,
                  ),
                ),
                if (_hasActiveFilters())
                  Container(
                    margin: const EdgeInsets.only(left: 8),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: widget.colorScheme.primary,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      _getActiveFilterCount().toString(),
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: widget.colorScheme.onPrimary,
                      ),
                    ),
                  ),
              ],
            ),
            Icon(
              Icons.arrow_forward_ios,
              size: 16,
              color: widget.colorScheme.onSurface.withValues(alpha: 0.7),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBankFilter() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Bank',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: widget.colorScheme.onSurface,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _buildFilterChip(
              'All',
              _selectedBank == null,
              () {
                setState(() {
                  _selectedBank = null;
                });
              },
            ),
            ...widget.availableBanks.map((bank) => _buildFilterChip(
                  bank,
                  _selectedBank == bank,
                  () {
                    setState(() {
                      _selectedBank = _selectedBank == bank ? null : bank;
                    });
                  },
                )),
          ],
        ),
      ],
    );
  }

  Widget _buildTenureFilter() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Tenure (Months)',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: widget.colorScheme.onSurface,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _buildFilterChip(
              'All',
              _selectedTenure == null,
              () {
                setState(() {
                  _selectedTenure = null;
                });
              },
            ),
            ...widget.availableTenures.map((tenure) => _buildFilterChip(
                  '$tenure',
                  _selectedTenure == tenure,
                  () {
                    setState(() {
                      _selectedTenure = _selectedTenure == tenure ? null : tenure;
                    });
                  },
                )),
          ],
        ),
      ],
    );
  }

  Widget _buildMaturityMonthFilter() {
    final months = List.generate(12, (index) => index + 1);
    final monthNames = months.map((m) => DateFormat('MMM').format(DateTime(2024, m))).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Maturity Month',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: widget.colorScheme.onSurface,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _buildFilterChip(
              'All',
              _selectedMaturityMonth == null,
              () {
                setState(() {
                  _selectedMaturityMonth = null;
                });
              },
            ),
            ...months.asMap().entries.map((entry) {
              final month = entry.key + 1;
              final monthName = monthNames[entry.key];
              return _buildFilterChip(
                monthName,
                _selectedMaturityMonth == month,
                () {
                  setState(() {
                    _selectedMaturityMonth = _selectedMaturityMonth == month ? null : month;
                  });
                },
              );
            }),
          ],
        ),
      ],
    );
  }

  Widget _buildFilterChip(String label, bool isSelected, VoidCallback onTap) {
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) => onTap(),
      backgroundColor: widget.colorScheme.surfaceContainerHigh,
      selectedColor: widget.colorScheme.primaryContainer,
      labelStyle: TextStyle(
        color: isSelected
            ? widget.colorScheme.onPrimaryContainer
            : widget.colorScheme.onSurface,
        fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
        fontSize: 14,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
    );
  }

  bool _hasActiveFilters() {
    return _selectedBank != null || _selectedTenure != null || _selectedMaturityMonth != null;
  }

  int _getActiveFilterCount() {
    int count = 0;
    if (_selectedBank != null) count++;
    if (_selectedTenure != null) count++;
    if (_selectedMaturityMonth != null) count++;
    return count;
  }
}

