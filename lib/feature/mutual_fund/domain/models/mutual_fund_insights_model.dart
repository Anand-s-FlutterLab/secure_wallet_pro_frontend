class MutualFundInsightsModel {
  final List<CategoryBreakdown> categoryBreakdown;
  final List<RiskProfile> riskProfile;
  final List<TopPerformer> topPerformers;
  final List<PersonalizedInsight> personalizedInsights;

  MutualFundInsightsModel({
    required this.categoryBreakdown,
    required this.riskProfile,
    required this.topPerformers,
    required this.personalizedInsights,
  });

  factory MutualFundInsightsModel.fromJson(Map<String, dynamic> json) {
    return MutualFundInsightsModel(
      categoryBreakdown: (json['categoryBreakdown'] as List<dynamic>?)
              ?.map((item) => CategoryBreakdown.fromJson(item as Map<String, dynamic>))
              .toList() ??
          [],
      riskProfile: (json['riskProfile'] as List<dynamic>?)
              ?.map((item) => RiskProfile.fromJson(item as Map<String, dynamic>))
              .toList() ??
          [],
      topPerformers: (json['topPerformers'] as List<dynamic>?)
              ?.map((item) => TopPerformer.fromJson(item as Map<String, dynamic>))
              .toList() ??
          [],
      personalizedInsights: (json['personalizedInsights'] as List<dynamic>?)
              ?.map((item) => PersonalizedInsight.fromJson(item as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'categoryBreakdown': categoryBreakdown.map((item) => item.toJson()).toList(),
      'riskProfile': riskProfile.map((item) => item.toJson()).toList(),
      'topPerformers': topPerformers.map((item) => item.toJson()).toList(),
      'personalizedInsights': personalizedInsights.map((item) => item.toJson()).toList(),
    };
  }
}

class CategoryBreakdown {
  final String category;
  final int fundCount;
  final double totalInvestment;
  final double currentValue;
  final double percentage;

  CategoryBreakdown({
    required this.category,
    required this.fundCount,
    required this.totalInvestment,
    required this.currentValue,
    required this.percentage,
  });

  factory CategoryBreakdown.fromJson(Map<String, dynamic> json) {
    return CategoryBreakdown(
      category: json['category']?.toString() ?? 'Uncategorized',
      fundCount: (json['fundCount'] as num?)?.toInt() ?? 0,
      totalInvestment: (json['totalInvestment'] as num?)?.toDouble() ?? 0.0,
      currentValue: (json['currentValue'] as num?)?.toDouble() ?? 0.0,
      percentage: (json['percentage'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'category': category,
      'fundCount': fundCount,
      'totalInvestment': totalInvestment,
      'currentValue': currentValue,
      'percentage': percentage,
    };
  }
}

class RiskProfile {
  final String riskLevel;
  final double totalInvestment;
  final double percentage;

  RiskProfile({
    required this.riskLevel,
    required this.totalInvestment,
    required this.percentage,
  });

  factory RiskProfile.fromJson(Map<String, dynamic> json) {
    return RiskProfile(
      riskLevel: json['riskLevel']?.toString() ?? 'Unknown',
      totalInvestment: (json['totalInvestment'] as num?)?.toDouble() ?? 0.0,
      percentage: (json['percentage'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'riskLevel': riskLevel,
      'totalInvestment': totalInvestment,
      'percentage': percentage,
    };
  }
}

class TopPerformer {
  final String fundId;
  final String fundName;
  final double returnPercent;
  final double totalInvestment;

  TopPerformer({
    required this.fundId,
    required this.fundName,
    required this.returnPercent,
    required this.totalInvestment,
  });

  factory TopPerformer.fromJson(Map<String, dynamic> json) {
    return TopPerformer(
      fundId: json['fundId']?.toString() ?? '',
      fundName: json['fundName']?.toString() ?? '',
      returnPercent: (json['returnPercent'] as num?)?.toDouble() ?? 0.0,
      totalInvestment: (json['totalInvestment'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'fundId': fundId,
      'fundName': fundName,
      'returnPercent': returnPercent,
      'totalInvestment': totalInvestment,
    };
  }
}

class PersonalizedInsight {
  final String type; // 'info', 'warning', 'success'
  final String message;
  final String category; // 'allocation', 'risk', 'performance'

  PersonalizedInsight({
    required this.type,
    required this.message,
    required this.category,
  });

  factory PersonalizedInsight.fromJson(Map<String, dynamic> json) {
    return PersonalizedInsight(
      type: json['type']?.toString() ?? 'info',
      message: json['message']?.toString() ?? '',
      category: json['category']?.toString() ?? 'general',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'type': type,
      'message': message,
      'category': category,
    };
  }
}

