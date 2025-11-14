class MutualFundSummaryModel {
  final int totalMutualFunds;
  final int activeMutualFunds;
  final int closedMutualFunds;
  final double totalInvestment;
  final double totalCurrentValue;
  final double totalUnrealizedGainLoss;
  final double totalUnrealizedGainLossPercent;
  final DateTime? nextSipDate;
  final List<CategoryAllocation> categoryAllocation;

  MutualFundSummaryModel({
    required this.totalMutualFunds,
    required this.activeMutualFunds,
    required this.closedMutualFunds,
    required this.totalInvestment,
    required this.totalCurrentValue,
    required this.totalUnrealizedGainLoss,
    required this.totalUnrealizedGainLossPercent,
    this.nextSipDate,
    required this.categoryAllocation,
  });

  factory MutualFundSummaryModel.fromJson(Map<String, dynamic> json) {
    return MutualFundSummaryModel(
      totalMutualFunds: (json['totalMutualFunds'] as num?)?.toInt() ?? 0,
      activeMutualFunds: (json['activeMutualFunds'] as num?)?.toInt() ?? 0,
      closedMutualFunds: (json['closedMutualFunds'] as num?)?.toInt() ?? 0,
      totalInvestment: (json['totalInvestment'] as num?)?.toDouble() ?? 0.0,
      totalCurrentValue: (json['totalCurrentValue'] as num?)?.toDouble() ?? 0.0,
      totalUnrealizedGainLoss: (json['totalUnrealizedGainLoss'] as num?)?.toDouble() ?? 0.0,
      totalUnrealizedGainLossPercent: (json['totalUnrealizedGainLossPercent'] as num?)?.toDouble() ?? 0.0,
      nextSipDate: json['nextSipDate'] != null
          ? DateTime.parse(json['nextSipDate'] as String)
          : null,
      categoryAllocation: (json['categoryAllocation'] as List<dynamic>?)
              ?.map((item) => CategoryAllocation.fromJson(item as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'totalMutualFunds': totalMutualFunds,
      'activeMutualFunds': activeMutualFunds,
      'closedMutualFunds': closedMutualFunds,
      'totalInvestment': totalInvestment,
      'totalCurrentValue': totalCurrentValue,
      'totalUnrealizedGainLoss': totalUnrealizedGainLoss,
      'totalUnrealizedGainLossPercent': totalUnrealizedGainLossPercent,
      'nextSipDate': nextSipDate?.toIso8601String(),
      'categoryAllocation': categoryAllocation.map((item) => item.toJson()).toList(),
    };
  }

  bool isGain() {
    return totalUnrealizedGainLoss > 0;
  }

  bool isLoss() {
    return totalUnrealizedGainLoss < 0;
  }
}

class CategoryAllocation {
  final String category;
  final double totalInvestment;

  CategoryAllocation({
    required this.category,
    required this.totalInvestment,
  });

  factory CategoryAllocation.fromJson(Map<String, dynamic> json) {
    return CategoryAllocation(
      category: json['category']?.toString() ?? 'Uncategorized',
      totalInvestment: (json['totalInvestment'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'category': category,
      'totalInvestment': totalInvestment,
    };
  }
}

class MutualFundListResponse {
  final List<dynamic> mutualFunds;
  final int total;
  final Map<String, dynamic> filters;

  MutualFundListResponse({
    required this.mutualFunds,
    required this.total,
    required this.filters,
  });

  factory MutualFundListResponse.fromJson(Map<String, dynamic> json) {
    return MutualFundListResponse(
      mutualFunds: json['mutualFunds'] as List<dynamic>? ?? [],
      total: (json['total'] as num?)?.toInt() ?? 0,
      filters: json['filters'] as Map<String, dynamic>? ?? {},
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'mutualFunds': mutualFunds,
      'total': total,
      'filters': filters,
    };
  }
}

