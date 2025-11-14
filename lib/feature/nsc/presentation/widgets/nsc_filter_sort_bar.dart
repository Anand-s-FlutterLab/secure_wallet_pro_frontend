import 'package:flutter/material.dart';

enum NSCSortOption {
  purchaseDate,
  maturityDate,
  principalAmount,
  maturityAmount,
  interestRate,
}

enum NSCSortOrder {
  ascending,
  descending,
}

class NSCFilterSortBar extends StatelessWidget {
  final String selectedStatus;
  final NSCSortOption? selectedSort;
  final NSCSortOrder sortOrder;
  final Function(String) onStatusChanged;
  final Function(NSCSortOption?, NSCSortOrder) onSortChanged;
  final ColorScheme colorScheme;

  const NSCFilterSortBar({
    super.key,
    required this.selectedStatus,
    this.selectedSort,
    required this.sortOrder,
    required this.onStatusChanged,
    required this.onSortChanged,
    required this.colorScheme,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Status Filter
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            spacing: 12,
            children: [
              _buildFilterChip(
                context,
                'All',
                'all',
                selectedStatus == 'all',
              ),
              _buildFilterChip(
                context,
                'Active',
                'active',
                selectedStatus == 'active',
              ),
              _buildFilterChip(
                context,
                'Matured',
                'matured',
                selectedStatus == 'matured',
              ),
              _buildFilterChip(
                context,
                'Closed',
                'closed',
                selectedStatus == 'closed',
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        // Sort Options
        Row(
          children: [
            Expanded(
              child: PopupMenuButton<NSCSortOption>(
                icon: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.sort,
                      size: 18,
                      color: colorScheme.onSurface.withValues(alpha: 0.7),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      selectedSort != null
                          ? _getSortLabel(selectedSort!)
                          : 'Sort by',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurface.withValues(alpha: 0.7),
                          ),
                    ),
                  ],
                ),
                onSelected: (option) {
                  onSortChanged(option, sortOrder);
                },
                itemBuilder: (context) => [
                  _buildSortMenuItem(
                    NSCSortOption.purchaseDate,
                    'Purchase Date',
                    selectedSort,
                  ),
                  _buildSortMenuItem(
                    NSCSortOption.maturityDate,
                    'Maturity Date',
                    selectedSort,
                  ),
                  _buildSortMenuItem(
                    NSCSortOption.principalAmount,
                    'Principal Amount',
                    selectedSort,
                  ),
                  _buildSortMenuItem(
                    NSCSortOption.maturityAmount,
                    'Maturity Amount',
                    selectedSort,
                  ),
                  _buildSortMenuItem(
                    NSCSortOption.interestRate,
                    'Interest Rate',
                    selectedSort,
                  ),
                ],
              ),
            ),
            if (selectedSort != null)
              IconButton(
                icon: Icon(
                  sortOrder == NSCSortOrder.ascending
                      ? Icons.arrow_upward
                      : Icons.arrow_downward,
                  size: 18,
                ),
                onPressed: () {
                  onSortChanged(
                    selectedSort,
                    sortOrder == NSCSortOrder.ascending
                        ? NSCSortOrder.descending
                        : NSCSortOrder.ascending,
                  );
                },
                tooltip: 'Toggle sort order',
              ),
            if (selectedSort != null)
              IconButton(
                icon: const Icon(Icons.clear, size: 18),
                onPressed: () {
                  onSortChanged(null, NSCSortOrder.ascending);
                },
                tooltip: 'Clear sort',
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildFilterChip(
    BuildContext context,
    String label,
    String value,
    bool isSelected,
  ) {
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) => onStatusChanged(value),
      backgroundColor: colorScheme.surfaceContainerHighest,
      selectedColor: colorScheme.primary,
      checkmarkColor: colorScheme.onPrimary,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: isSelected
              ? colorScheme.primary
              : colorScheme.outline.withValues(alpha: 0.2),
          width: isSelected ? 2 : 1,
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
    );
  }

  PopupMenuItem<NSCSortOption> _buildSortMenuItem(
    NSCSortOption option,
    String label,
    NSCSortOption? selected,
  ) {
    return PopupMenuItem<NSCSortOption>(
      value: option,
      child: Row(
        children: [
          if (selected == option)
            Icon(
              Icons.check,
              size: 18,
              color: colorScheme.primary,
            )
          else
            const SizedBox(width: 18),
          const SizedBox(width: 8),
          Text(label),
        ],
      ),
    );
  }

  String _getSortLabel(NSCSortOption option) {
    switch (option) {
      case NSCSortOption.purchaseDate:
        return 'Purchase Date';
      case NSCSortOption.maturityDate:
        return 'Maturity Date';
      case NSCSortOption.principalAmount:
        return 'Principal';
      case NSCSortOption.maturityAmount:
        return 'Maturity';
      case NSCSortOption.interestRate:
        return 'Interest Rate';
    }
  }
}

