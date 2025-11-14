class MutualFundAnalyticsModel {
  final List<InvestmentByCategory> investmentByCategory;
  final List<InvestmentByAmc> investmentByAmc;
  final List<InvestmentByFundType> investmentByFundType;
  final List<InvestedVsCurrentValue> investedVsCurrentValue;

  MutualFundAnalyticsModel({
    required this.investmentByCategory,
    required this.investmentByAmc,
    required this.investmentByFundType,
    required this.investedVsCurrentValue,
  });

  factory MutualFundAnalyticsModel.fromJson(Map<String, dynamic> json) {
    return MutualFundAnalyticsModel(
      investmentByCategory: (json['investmentByCategory'] as List<dynamic>?)
              ?.map((item) => InvestmentByCategory.fromJson(item as Map<String, dynamic>))
              .toList() ??
          [],
      investmentByAmc: (json['investmentByAmc'] as List<dynamic>?)
              ?.map((item) => InvestmentByAmc.fromJson(item as Map<String, dynamic>))
              .toList() ??
          [],
      investmentByFundType: (json['investmentByFundType'] as List<dynamic>?)
              ?.map((item) => InvestmentByFundType.fromJson(item as Map<String, dynamic>))
              .toList() ??
          [],
      investedVsCurrentValue: (json['investedVsCurrentValue'] as List<dynamic>?)
              ?.map((item) => InvestedVsCurrentValue.fromJson(item as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'investmentByCategory': investmentByCategory.map((item) => item.toJson()).toList(),
      'investmentByAmc': investmentByAmc.map((item) => item.toJson()).toList(),
      'investmentByFundType': investmentByFundType.map((item) => item.toJson()).toList(),
      'investedVsCurrentValue': investedVsCurrentValue.map((item) => item.toJson()).toList(),
    };
  }
}

class InvestmentByCategory {
  final String category;
  final int fundCount;
  final double totalInvestment;
  final double currentValue;

  InvestmentByCategory({
    required this.category,
    required this.fundCount,
    required this.totalInvestment,
    required this.currentValue,
  });

  factory InvestmentByCategory.fromJson(Map<String, dynamic> json) {
    return InvestmentByCategory(
      category: json['category']?.toString() ?? 'Uncategorized',
      fundCount: (json['fundCount'] as num?)?.toInt() ?? 0,
      totalInvestment: (json['totalInvestment'] as num?)?.toDouble() ?? 0.0,
      currentValue: (json['currentValue'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'category': category,
      'fundCount': fundCount,
      'totalInvestment': totalInvestment,
      'currentValue': currentValue,
    };
  }
}

class InvestmentByAmc {
  final String amcName;
  final int fundCount;
  final double totalInvestment;
  final double currentValue;

  InvestmentByAmc({
    required this.amcName,
    required this.fundCount,
    required this.totalInvestment,
    required this.currentValue,
  });

  factory InvestmentByAmc.fromJson(Map<String, dynamic> json) {
    return InvestmentByAmc(
      amcName: json['amcName']?.toString() ?? 'Unknown AMC',
      fundCount: (json['fundCount'] as num?)?.toInt() ?? 0,
      totalInvestment: (json['totalInvestment'] as num?)?.toDouble() ?? 0.0,
      currentValue: (json['currentValue'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'amcName': amcName,
      'fundCount': fundCount,
      'totalInvestment': totalInvestment,
      'currentValue': currentValue,
    };
  }
}

class InvestmentByFundType {
  final String fundType;
  final int fundCount;
  final double totalInvestment;
  final double currentValue;

  InvestmentByFundType({
    required this.fundType,
    required this.fundCount,
    required this.totalInvestment,
    required this.currentValue,
  });

  factory InvestmentByFundType.fromJson(Map<String, dynamic> json) {
    return InvestmentByFundType(
      fundType: json['fundType']?.toString() ?? 'Unknown Type',
      fundCount: (json['fundCount'] as num?)?.toInt() ?? 0,
      totalInvestment: (json['totalInvestment'] as num?)?.toDouble() ?? 0.0,
      currentValue: (json['currentValue'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'fundType': fundType,
      'fundCount': fundCount,
      'totalInvestment': totalInvestment,
      'currentValue': currentValue,
    };
  }
}

class InvestedVsCurrentValue {
  final String fundId;
  final String fundName;
  final double investedAmount;
  final double currentValue;

  InvestedVsCurrentValue({
    required this.fundId,
    required this.fundName,
    required this.investedAmount,
    required this.currentValue,
  });

  factory InvestedVsCurrentValue.fromJson(Map<String, dynamic> json) {
    return InvestedVsCurrentValue(
      fundId: json['fundId']?.toString() ?? '',
      fundName: json['fundName']?.toString() ?? '',
      investedAmount: (json['investedAmount'] as num?)?.toDouble() ?? 0.0,
      currentValue: (json['currentValue'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'fundId': fundId,
      'fundName': fundName,
      'investedAmount': investedAmount,
      'currentValue': currentValue,
    };
  }
}

