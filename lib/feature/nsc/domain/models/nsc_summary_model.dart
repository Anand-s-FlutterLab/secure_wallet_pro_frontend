class NSCSummaryModel {
  final int totalNSCs;
  final int activeNSCs;
  final int maturedNSCs;
  final int closedNSCs;
  final double totalActiveAmount;
  final double totalExpectedMaturity;
  final double averageInterestRate;
  final double expectedReturns;

  NSCSummaryModel({
    required this.totalNSCs,
    required this.activeNSCs,
    required this.maturedNSCs,
    required this.closedNSCs,
    required this.totalActiveAmount,
    required this.totalExpectedMaturity,
    required this.averageInterestRate,
    required this.expectedReturns,
  });

  factory NSCSummaryModel.fromJson(Map<String, dynamic> json) {
    return NSCSummaryModel(
      totalNSCs: (json['totalNSCs'] as num?)?.toInt() ?? 0,
      activeNSCs: (json['activeNSCs'] as num?)?.toInt() ?? 0,
      maturedNSCs: (json['maturedNSCs'] as num?)?.toInt() ?? 0,
      closedNSCs: (json['closedNSCs'] as num?)?.toInt() ?? 0,
      totalActiveAmount: (json['totalActiveAmount'] as num?)?.toDouble() ?? 0.0,
      totalExpectedMaturity: (json['totalExpectedMaturity'] as num?)?.toDouble() ?? 0.0,
      averageInterestRate: (json['averageInterestRate'] as num?)?.toDouble() ?? 0.0,
      expectedReturns: (json['expectedReturns'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'totalNSCs': totalNSCs,
      'activeNSCs': activeNSCs,
      'maturedNSCs': maturedNSCs,
      'closedNSCs': closedNSCs,
      'totalActiveAmount': totalActiveAmount,
      'totalExpectedMaturity': totalExpectedMaturity,
      'averageInterestRate': averageInterestRate,
      'expectedReturns': expectedReturns,
    };
  }

  double getReturnPercentage() {
    if (totalActiveAmount == 0) return 0;
    return (expectedReturns / totalActiveAmount) * 100;
  }
}

class NSCListResponse {
  final List<dynamic> nscInvestments;
  final int total;
  final Map<String, dynamic> filters;

  NSCListResponse({
    required this.nscInvestments,
    required this.total,
    required this.filters,
  });

  factory NSCListResponse.fromJson(Map<String, dynamic> json) {
    return NSCListResponse(
      nscInvestments: json['nscInvestments'] as List<dynamic>? ?? [],
      total: (json['total'] as num?)?.toInt() ?? 0,
      filters: json['filters'] as Map<String, dynamic>? ?? {},
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'nscInvestments': nscInvestments,
      'total': total,
      'filters': filters,
    };
  }
}


