class PPFMaturityModel {
  final double initialDeposit;
  final double annualDeposit;
  final double interestRate;
  final int durationYears;
  final double totalInvested;
  final double totalInterest;
  final double maturityAmount;
  final List<PPFYearlyBreakdown> yearlyBreakdown;

  PPFMaturityModel({
    required this.initialDeposit,
    required this.annualDeposit,
    required this.interestRate,
    required this.durationYears,
    required this.totalInvested,
    required this.totalInterest,
    required this.maturityAmount,
    required this.yearlyBreakdown,
  });

  factory PPFMaturityModel.fromJson(Map<String, dynamic> json) {
    return PPFMaturityModel(
      initialDeposit: (json['initialDeposit'] as num?)?.toDouble() ?? 0.0,
      annualDeposit: (json['annualDeposit'] as num?)?.toDouble() ?? 0.0,
      interestRate: (json['interestRate'] as num?)?.toDouble() ?? 0.0,
      durationYears: (json['durationYears'] as num?)?.toInt() ?? 15,
      totalInvested: (json['totalInvested'] as num?)?.toDouble() ?? 0.0,
      totalInterest: (json['totalInterest'] as num?)?.toDouble() ?? 0.0,
      maturityAmount: (json['maturityAmount'] as num?)?.toDouble() ?? 0.0,
      yearlyBreakdown: (json['yearlyBreakdown'] as List<dynamic>?)
              ?.map((item) => PPFYearlyBreakdown.fromJson(item as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'initialDeposit': initialDeposit,
      'annualDeposit': annualDeposit,
      'interestRate': interestRate,
      'durationYears': durationYears,
      'totalInvested': totalInvested,
      'totalInterest': totalInterest,
      'maturityAmount': maturityAmount,
      'yearlyBreakdown': yearlyBreakdown.map((item) => item.toJson()).toList(),
    };
  }
}

class PPFYearlyBreakdown {
  final int year;
  final double openingBalance;
  final double annualDeposit;
  final double interestEarned;
  final double closingBalance;

  PPFYearlyBreakdown({
    required this.year,
    required this.openingBalance,
    required this.annualDeposit,
    required this.interestEarned,
    required this.closingBalance,
  });

  factory PPFYearlyBreakdown.fromJson(Map<String, dynamic> json) {
    return PPFYearlyBreakdown(
      year: (json['year'] as num?)?.toInt() ?? 0,
      openingBalance: (json['openingBalance'] as num?)?.toDouble() ?? 0.0,
      annualDeposit: (json['annualDeposit'] as num?)?.toDouble() ?? 0.0,
      interestEarned: (json['interestEarned'] as num?)?.toDouble() ?? 0.0,
      closingBalance: (json['closingBalance'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'year': year,
      'openingBalance': openingBalance,
      'annualDeposit': annualDeposit,
      'interestEarned': interestEarned,
      'closingBalance': closingBalance,
    };
  }
}

