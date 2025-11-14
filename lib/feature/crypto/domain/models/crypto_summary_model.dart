class CryptoSummaryModel {
  final int totalCryptos;
  final int activeCryptos;
  final int closedCryptos;
  final double totalInvestment;
  final double totalCurrentValue;
  final double totalUnrealizedGainLoss;
  final double totalUnrealizedGainLossPercent;
  final double totalDayChange;
  final double totalDayChangePercent;

  CryptoSummaryModel({
    required this.totalCryptos,
    required this.activeCryptos,
    required this.closedCryptos,
    required this.totalInvestment,
    required this.totalCurrentValue,
    required this.totalUnrealizedGainLoss,
    required this.totalUnrealizedGainLossPercent,
    this.totalDayChange = 0.0,
    this.totalDayChangePercent = 0.0,
  });

  factory CryptoSummaryModel.fromJson(Map<String, dynamic> json) {
    return CryptoSummaryModel(
      totalCryptos: (json['totalCryptos'] as num?)?.toInt() ?? 0,
      activeCryptos: (json['activeCryptos'] as num?)?.toInt() ?? 0,
      closedCryptos: (json['closedCryptos'] as num?)?.toInt() ?? 0,
      totalInvestment: (json['totalInvestment'] as num?)?.toDouble() ?? 0.0,
      totalCurrentValue: (json['totalCurrentValue'] as num?)?.toDouble() ?? 0.0,
      totalUnrealizedGainLoss: (json['totalUnrealizedGainLoss'] as num?)?.toDouble() ?? 0.0,
      totalUnrealizedGainLossPercent: (json['totalUnrealizedGainLossPercent'] as num?)?.toDouble() ?? 0.0,
      totalDayChange: (json['totalDayChange'] as num?)?.toDouble() ?? 0.0,
      totalDayChangePercent: (json['totalDayChangePercent'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'totalCryptos': totalCryptos,
      'activeCryptos': activeCryptos,
      'closedCryptos': closedCryptos,
      'totalInvestment': totalInvestment,
      'totalCurrentValue': totalCurrentValue,
      'totalUnrealizedGainLoss': totalUnrealizedGainLoss,
      'totalUnrealizedGainLossPercent': totalUnrealizedGainLossPercent,
      'totalDayChange': totalDayChange,
      'totalDayChangePercent': totalDayChangePercent,
    };
  }

  bool isGain() {
    return totalUnrealizedGainLoss > 0;
  }

  bool isLoss() {
    return totalUnrealizedGainLoss < 0;
  }
}

class CryptoListResponse {
  final List<dynamic> cryptocurrencies;
  final int total;
  final Map<String, dynamic> filters;

  CryptoListResponse({
    required this.cryptocurrencies,
    required this.total,
    required this.filters,
  });

  factory CryptoListResponse.fromJson(Map<String, dynamic> json) {
    return CryptoListResponse(
      cryptocurrencies: json['cryptocurrencies'] as List<dynamic>? ?? [],
      total: (json['total'] as num?)?.toInt() ?? 0,
      filters: json['filters'] as Map<String, dynamic>? ?? {},
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'cryptocurrencies': cryptocurrencies,
      'total': total,
      'filters': filters,
    };
  }
}

