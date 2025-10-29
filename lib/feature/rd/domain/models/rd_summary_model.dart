class RDSummaryModel {
  final int totalRDs;
  final int activeRDs;
  final int maturedRDs;
  final int closedRDs;
  final double totalActiveAmount;
  final double totalExpectedMaturity;
  final double averageInterestRate;
  final double expectedReturns;
  final double totalInstallmentsPaid;
  final double totalInstallmentsDue;

  RDSummaryModel({
    required this.totalRDs,
    required this.activeRDs,
    required this.maturedRDs,
    required this.closedRDs,
    required this.totalActiveAmount,
    required this.totalExpectedMaturity,
    required this.averageInterestRate,
    required this.expectedReturns,
    required this.totalInstallmentsPaid,
    required this.totalInstallmentsDue,
  });

  factory RDSummaryModel.fromJson(Map<String, dynamic> json) {
    return RDSummaryModel(
      totalRDs: (json['totalRDs'] as num?)?.toInt() ?? 0,
      activeRDs: (json['activeRDs'] as num?)?.toInt() ?? 0,
      maturedRDs: (json['maturedRDs'] as num?)?.toInt() ?? 0,
      closedRDs: (json['closedRDs'] as num?)?.toInt() ?? 0,
      totalActiveAmount: (json['totalActiveAmount'] as num?)?.toDouble() ?? 0.0,
      totalExpectedMaturity: (json['totalExpectedMaturity'] as num?)?.toDouble() ?? 0.0,
      averageInterestRate: (json['averageInterestRate'] as num?)?.toDouble() ?? 0.0,
      expectedReturns: (json['expectedReturns'] as num?)?.toDouble() ?? 0.0,
      totalInstallmentsPaid: (json['totalInstallmentsPaid'] as num?)?.toDouble() ?? 0.0,
      totalInstallmentsDue: (json['totalInstallmentsDue'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'totalRDs': totalRDs,
      'activeRDs': activeRDs,
      'maturedRDs': maturedRDs,
      'closedRDs': closedRDs,
      'totalActiveAmount': totalActiveAmount,
      'totalExpectedMaturity': totalExpectedMaturity,
      'averageInterestRate': averageInterestRate,
      'expectedReturns': expectedReturns,
      'totalInstallmentsPaid': totalInstallmentsPaid,
      'totalInstallmentsDue': totalInstallmentsDue,
    };
  }

  double getReturnPercentage() {
    if (totalActiveAmount == 0) return 0;
    return (expectedReturns / totalActiveAmount) * 100;
  }
}

class RDListResponse {
  final List<dynamic> recurringDeposits;
  final int total;
  final Map<String, dynamic> filters;

  RDListResponse({
    required this.recurringDeposits,
    required this.total,
    required this.filters,
  });

  factory RDListResponse.fromJson(Map<String, dynamic> json) {
    return RDListResponse(
      recurringDeposits: json['recurringDeposits'] as List<dynamic>? ?? [],
      total: (json['total'] as num?)?.toInt() ?? 0,
      filters: json['filters'] as Map<String, dynamic>? ?? {},
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'recurringDeposits': recurringDeposits,
      'total': total,
      'filters': filters,
    };
  }
}

