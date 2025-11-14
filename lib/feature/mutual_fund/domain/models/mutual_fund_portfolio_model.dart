class MutualFundPortfolioModel {
  final String id;
  final String fundName;
  final String investmentName;
  final String? category;
  final double? nav;
  final double units;
  final double totalInvestment;
  final double? currentValue;
  final double? gainLoss;
  final double? gainLossPercent;
  final double? navChangePercent;

  MutualFundPortfolioModel({
    required this.id,
    required this.fundName,
    required this.investmentName,
    this.category,
    this.nav,
    required this.units,
    required this.totalInvestment,
    this.currentValue,
    this.gainLoss,
    this.gainLossPercent,
    this.navChangePercent,
  });

  factory MutualFundPortfolioModel.fromJson(Map<String, dynamic> json) {
    return MutualFundPortfolioModel(
      id: json['id']?.toString() ?? '',
      fundName: json['fundName']?.toString() ?? '',
      investmentName: json['investmentName']?.toString() ?? '',
      category: json['category']?.toString(),
      nav: (json['nav'] as num?)?.toDouble(),
      units: (json['units'] as num?)?.toDouble() ?? 0.0,
      totalInvestment: (json['totalInvestment'] as num?)?.toDouble() ?? 0.0,
      currentValue: (json['currentValue'] as num?)?.toDouble(),
      gainLoss: (json['gainLoss'] as num?)?.toDouble(),
      gainLossPercent: (json['gainLossPercent'] as num?)?.toDouble(),
      navChangePercent: (json['navChangePercent'] as num?)?.toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'fundName': fundName,
      'investmentName': investmentName,
      'category': category,
      'nav': nav,
      'units': units,
      'totalInvestment': totalInvestment,
      'currentValue': currentValue,
      'gainLoss': gainLoss,
      'gainLossPercent': gainLossPercent,
      'navChangePercent': navChangePercent,
    };
  }

  bool isGain() {
    return (gainLoss ?? 0) > 0;
  }
}

