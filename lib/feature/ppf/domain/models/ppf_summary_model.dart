class PPFSummaryModel {
  final double totalInvested;
  final double currentValue;
  final double interestEarned;
  final double expectedMaturity;
  final int totalAccounts;
  final DateTime? nextMaturityDate;

  PPFSummaryModel({
    required this.totalInvested,
    required this.currentValue,
    required this.interestEarned,
    required this.expectedMaturity,
    required this.totalAccounts,
    this.nextMaturityDate,
  });

  factory PPFSummaryModel.fromJson(Map<String, dynamic> json) {
    return PPFSummaryModel(
      totalInvested: (json['totalInvested'] as num?)?.toDouble() ?? 0.0,
      currentValue: (json['currentValue'] as num?)?.toDouble() ?? 0.0,
      interestEarned: (json['interestEarned'] as num?)?.toDouble() ?? 0.0,
      expectedMaturity: (json['expectedMaturity'] as num?)?.toDouble() ?? 0.0,
      totalAccounts: (json['totalAccounts'] as num?)?.toInt() ?? 0,
      nextMaturityDate: json['nextMaturityDate'] != null
          ? DateTime.parse(json['nextMaturityDate'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'totalInvested': totalInvested,
      'currentValue': currentValue,
      'interestEarned': interestEarned,
      'expectedMaturity': expectedMaturity,
      'totalAccounts': totalAccounts,
      'nextMaturityDate': nextMaturityDate?.toIso8601String(),
    };
  }
}

