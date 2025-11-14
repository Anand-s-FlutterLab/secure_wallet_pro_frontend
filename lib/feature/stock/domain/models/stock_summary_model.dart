class StockSummaryModel {
  final int totalStocks;
  final int activeStocks;
  final int closedStocks;
  final double totalInvestment;
  final double totalCurrentValue;
  final double totalUnrealizedGainLoss;
  final double totalUnrealizedGainLossPercent;
  final double totalDayChange;
  final double totalDayChangePercent;

  StockSummaryModel({
    required this.totalStocks,
    required this.activeStocks,
    required this.closedStocks,
    required this.totalInvestment,
    required this.totalCurrentValue,
    required this.totalUnrealizedGainLoss,
    required this.totalUnrealizedGainLossPercent,
    this.totalDayChange = 0.0,
    this.totalDayChangePercent = 0.0,
  });

  factory StockSummaryModel.fromJson(Map<String, dynamic> json) {
    return StockSummaryModel(
      totalStocks: (json['totalStocks'] as num?)?.toInt() ?? 0,
      activeStocks: (json['activeStocks'] as num?)?.toInt() ?? 0,
      closedStocks: (json['closedStocks'] as num?)?.toInt() ?? 0,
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
      'totalStocks': totalStocks,
      'activeStocks': activeStocks,
      'closedStocks': closedStocks,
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

class StockListResponse {
  final List<dynamic> stocks;
  final int total;
  final Map<String, dynamic> filters;

  StockListResponse({
    required this.stocks,
    required this.total,
    required this.filters,
  });

  factory StockListResponse.fromJson(Map<String, dynamic> json) {
    return StockListResponse(
      stocks: json['stocks'] as List<dynamic>? ?? [],
      total: (json['total'] as num?)?.toInt() ?? 0,
      filters: json['filters'] as Map<String, dynamic>? ?? {},
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'stocks': stocks,
      'total': total,
      'filters': filters,
    };
  }
}

class SymbolSearchResult {
  final String symbol;
  final String name;
  final String? exchange;
  final String? type;

  SymbolSearchResult({
    required this.symbol,
    required this.name,
    this.exchange,
    this.type,
  });

  factory SymbolSearchResult.fromJson(Map<String, dynamic> json) {
    return SymbolSearchResult(
      symbol: json['symbol']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      exchange: json['exchange']?.toString(),
      type: json['type']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'symbol': symbol,
      'name': name,
      'exchange': exchange,
      'type': type,
    };
  }
}

