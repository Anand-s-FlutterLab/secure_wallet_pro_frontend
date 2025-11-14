class StockPriceHistoryModel {
  final String symbol;
  final List<String> dates;
  final List<double> price;
  final List<double> holdingsValue;
  final List<double> investedCumulative;
  final List<double> profitLoss;
  final List<double> profitLossPercent;
  final List<BuyMarker> buyMarkers;
  final PriceHistoryMeta meta;

  StockPriceHistoryModel({
    required this.symbol,
    required this.dates,
    required this.price,
    required this.holdingsValue,
    required this.investedCumulative,
    required this.profitLoss,
    required this.profitLossPercent,
    required this.buyMarkers,
    required this.meta,
  });

  factory StockPriceHistoryModel.fromJson(Map<String, dynamic> json) {
    return StockPriceHistoryModel(
      symbol: json['symbol']?.toString() ?? '',
      dates: (json['dates'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      price: (json['price'] as List<dynamic>?)
              ?.map((e) => (e as num).toDouble())
              .toList() ??
          [],
      holdingsValue: (json['holdingsValue'] as List<dynamic>?)
              ?.map((e) => (e as num).toDouble())
              .toList() ??
          [],
      investedCumulative: (json['investedCumulative'] as List<dynamic>?)
              ?.map((e) => (e as num).toDouble())
              .toList() ??
          [],
      profitLoss: (json['profitLoss'] as List<dynamic>?)
              ?.map((e) => (e as num).toDouble())
              .toList() ??
          [],
      profitLossPercent: (json['profitLossPercent'] as List<dynamic>?)
              ?.map((e) => (e as num).toDouble())
              .toList() ??
          [],
      buyMarkers: (json['buyMarkers'] as List<dynamic>?)
              ?.map((e) => BuyMarker.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      meta: json['meta'] != null
          ? PriceHistoryMeta.fromJson(json['meta'] as Map<String, dynamic>)
          : PriceHistoryMeta(
              priceSource: 'Unknown',
              lastUpdated: DateTime.now().toIso8601String(),
            ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'symbol': symbol,
      'dates': dates,
      'price': price,
      'holdingsValue': holdingsValue,
      'investedCumulative': investedCumulative,
      'profitLoss': profitLoss,
      'profitLossPercent': profitLossPercent,
      'buyMarkers': buyMarkers.map((m) => m.toJson()).toList(),
      'meta': meta.toJson(),
    };
  }

  bool get isEmpty => dates.isEmpty || price.isEmpty;
}

class BuyMarker {
  final String date;
  final double shares;
  final double price;
  final double amount;

  BuyMarker({
    required this.date,
    required this.shares,
    required this.price,
    required this.amount,
  });

  factory BuyMarker.fromJson(Map<String, dynamic> json) {
    return BuyMarker(
      date: json['date']?.toString() ?? '',
      shares: (json['shares'] as num?)?.toDouble() ?? 0.0,
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'date': date,
      'shares': shares,
      'price': price,
      'amount': amount,
    };
  }
}

class PriceHistoryMeta {
  final String priceSource;
  final String lastUpdated;
  final int? dataPoints;
  final String? startDate;
  final String? endDate;
  final String? error;

  PriceHistoryMeta({
    required this.priceSource,
    required this.lastUpdated,
    this.dataPoints,
    this.startDate,
    this.endDate,
    this.error,
  });

  factory PriceHistoryMeta.fromJson(Map<String, dynamic> json) {
    return PriceHistoryMeta(
      priceSource: json['priceSource']?.toString() ?? 'Unknown',
      lastUpdated: json['lastUpdated']?.toString() ?? '',
      dataPoints: (json['dataPoints'] as num?)?.toInt(),
      startDate: json['startDate']?.toString(),
      endDate: json['endDate']?.toString(),
      error: json['error']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'priceSource': priceSource,
      'lastUpdated': lastUpdated,
      'dataPoints': dataPoints,
      'startDate': startDate,
      'endDate': endDate,
      'error': error,
    };
  }
}

