class FDSummaryModel {
  final int totalFDs;
  final int activeFDs;
  final int maturedFDs;
  final int closedFDs;
  final double totalActiveAmount;
  final double totalExpectedMaturity;
  final double averageInterestRate;
  final double expectedReturns;

  FDSummaryModel({
    required this.totalFDs,
    required this.activeFDs,
    required this.maturedFDs,
    required this.closedFDs,
    required this.totalActiveAmount,
    required this.totalExpectedMaturity,
    required this.averageInterestRate,
    required this.expectedReturns,
  });

  factory FDSummaryModel.fromJson(Map<String, dynamic> json) {
    return FDSummaryModel(
      totalFDs: (json['totalFDs'] as num?)?.toInt() ?? 0,
      activeFDs: (json['activeFDs'] as num?)?.toInt() ?? 0,
      maturedFDs: (json['maturedFDs'] as num?)?.toInt() ?? 0,
      closedFDs: (json['closedFDs'] as num?)?.toInt() ?? 0,
      totalActiveAmount: (json['totalActiveAmount'] as num?)?.toDouble() ?? 0.0,
      totalExpectedMaturity: (json['totalExpectedMaturity'] as num?)?.toDouble() ?? 0.0,
      averageInterestRate: (json['averageInterestRate'] as num?)?.toDouble() ?? 0.0,
      expectedReturns: (json['expectedReturns'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'totalFDs': totalFDs,
      'activeFDs': activeFDs,
      'maturedFDs': maturedFDs,
      'closedFDs': closedFDs,
      'totalActiveAmount': totalActiveAmount,
      'totalExpectedMaturity': totalExpectedMaturity,
      'averageInterestRate': averageInterestRate,
      'expectedReturns': expectedReturns,
    };
  }

  // Helper method to get return percentage
  double getReturnPercentage() {
    if (totalActiveAmount == 0) return 0;
    return (expectedReturns / totalActiveAmount) * 100;
  }
}

class FDListResponse {
  final List<dynamic> fixedDeposits;
  final int total;
  final Map<String, dynamic> filters;

  FDListResponse({
    required this.fixedDeposits,
    required this.total,
    required this.filters,
  });

  factory FDListResponse.fromJson(Map<String, dynamic> json) {
    return FDListResponse(
      fixedDeposits: json['fixedDeposits'] as List<dynamic>? ?? [],
      total: (json['total'] as num?)?.toInt() ?? 0,
      filters: json['filters'] as Map<String, dynamic>? ?? {},
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'fixedDeposits': fixedDeposits,
      'total': total,
      'filters': filters,
    };
  }
}
