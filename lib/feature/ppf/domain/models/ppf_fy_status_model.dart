class PPFFYStatusModel {
  final int financialYear;
  final String fyStartDate;
  final String fyEndDate;
  final double currentFYContribution;
  final double fyLimit;
  final double remainingLimit;
  final double percentageUsed;

  PPFFYStatusModel({
    required this.financialYear,
    required this.fyStartDate,
    required this.fyEndDate,
    required this.currentFYContribution,
    required this.fyLimit,
    required this.remainingLimit,
    required this.percentageUsed,
  });

  factory PPFFYStatusModel.fromJson(Map<String, dynamic> json) {
    return PPFFYStatusModel(
      financialYear: (json['financialYear'] as num?)?.toInt() ?? 0,
      fyStartDate: json['fyStartDate']?.toString() ?? '',
      fyEndDate: json['fyEndDate']?.toString() ?? '',
      currentFYContribution: (json['currentFYContribution'] as num?)?.toDouble() ?? 0.0,
      fyLimit: (json['fyLimit'] as num?)?.toDouble() ?? 150000.0,
      remainingLimit: (json['remainingLimit'] as num?)?.toDouble() ?? 0.0,
      percentageUsed: (json['percentageUsed'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'financialYear': financialYear,
      'fyStartDate': fyStartDate,
      'fyEndDate': fyEndDate,
      'currentFYContribution': currentFYContribution,
      'fyLimit': fyLimit,
      'remainingLimit': remainingLimit,
      'percentageUsed': percentageUsed,
    };
  }

  String get fyDisplayText {
    return 'FY ${financialYear - 1}-${financialYear.toString().substring(2)}';
  }

  bool get isLimitReached {
    return remainingLimit <= 0;
  }

  bool get isNearLimit {
    return percentageUsed >= 80;
  }
}

