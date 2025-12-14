class DashboardAnalyticsModel {
  final double totalInvestedAmount;
  final double totalCurrentValue;
  final List<MoneyCategoryModel> moneyByCategory;
  final DateTime? lastUpdated;

  const DashboardAnalyticsModel({
    required this.totalInvestedAmount,
    required this.totalCurrentValue,
    required this.moneyByCategory,
    required this.lastUpdated,
  });

  factory DashboardAnalyticsModel.fromJson(Map<String, dynamic> json) {
    final categoriesJson = (json['moneyByCategory'] as List<dynamic>?) ?? [];
    return DashboardAnalyticsModel(
      totalInvestedAmount:
          (json['totalInvestedAmount'] as num?)?.toDouble() ?? 0.0,
      totalCurrentValue:
          (json['totalCurrentValue'] as num?)?.toDouble() ?? 0.0,
      moneyByCategory: categoriesJson
          .map((item) =>
              MoneyCategoryModel.fromJson(item as Map<String, dynamic>))
          .toList(),
      lastUpdated: json['lastUpdated'] != null
          ? DateTime.tryParse(json['lastUpdated'] as String)
          : null,
    );
  }
}

class MoneyCategoryModel {
  final String categoryName;
  final String categoryType;
  final int investmentsCount;
  final double totalAmount;
  final double allocationPercent;

  const MoneyCategoryModel({
    required this.categoryName,
    required this.categoryType,
    required this.investmentsCount,
    required this.totalAmount,
    required this.allocationPercent,
  });

  factory MoneyCategoryModel.fromJson(Map<String, dynamic> json) {
    return MoneyCategoryModel(
      categoryName: json['categoryName']?.toString() ?? 'Unknown',
      categoryType: json['categoryType']?.toString() ?? 'general',
      investmentsCount: json['investmentsCount'] is int
          ? json['investmentsCount'] as int
          : int.tryParse(json['investmentsCount']?.toString() ?? '') ?? 0,
      totalAmount: (json['totalAmount'] as num?)?.toDouble() ?? 0.0,
      allocationPercent:
          (json['allocationPercent'] as num?)?.toDouble() ?? 0.0,
    );
  }
}


