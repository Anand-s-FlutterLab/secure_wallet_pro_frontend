class PPFModel {
  final String id;
  final String userId;
  final DateTime initialDepositDate;
  final double initialDepositAmount;
  final double annualDeposit;
  final double interestRate;
  final int durationYears;
  final String? nomineeName;
  final String? bankName;
  final DateTime createdAt;
  final DateTime updatedAt;

  PPFModel({
    required this.id,
    required this.userId,
    required this.initialDepositDate,
    required this.initialDepositAmount,
    required this.annualDeposit,
    required this.interestRate,
    required this.durationYears,
    this.nomineeName,
    this.bankName,
    required this.createdAt,
    required this.updatedAt,
  });

  factory PPFModel.fromJson(Map<String, dynamic> json) {
    return PPFModel(
      id: json['id']?.toString() ?? '',
      userId: json['userId']?.toString() ?? '',
      initialDepositDate: json['initialDepositDate'] != null
          ? DateTime.parse(json['initialDepositDate'] as String)
          : DateTime.now(),
      initialDepositAmount: (json['initialDepositAmount'] as num?)?.toDouble() ?? 0.0,
      annualDeposit: (json['annualDeposit'] as num?)?.toDouble() ?? 0.0,
      interestRate: (json['interestRate'] as num?)?.toDouble() ?? 0.0,
      durationYears: (json['durationYears'] as num?)?.toInt() ?? 15,
      nomineeName: json['nomineeName']?.toString(),
      bankName: json['bankName']?.toString(),
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : DateTime.now(),
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'] as String)
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'initialDepositDate': initialDepositDate.toIso8601String(),
      'initialDepositAmount': initialDepositAmount,
      'annualDeposit': annualDeposit,
      'interestRate': interestRate,
      'durationYears': durationYears,
      'nomineeName': nomineeName,
      'bankName': bankName,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  // Helper methods
  DateTime get maturityDate {
    return DateTime(
      initialDepositDate.year + durationYears,
      initialDepositDate.month,
      initialDepositDate.day,
    );
  }

  int get daysToMaturity {
    return maturityDate.difference(DateTime.now()).inDays;
  }

  bool get isMatured {
    return DateTime.now().isAfter(maturityDate);
  }

  double get totalInvested {
    return initialDepositAmount + (annualDeposit * durationYears);
  }
}

class PPFListResponse {
  final List<PPFModel> ppfAccounts;
  final int total;

  PPFListResponse({
    required this.ppfAccounts,
    required this.total,
  });

  factory PPFListResponse.fromJson(Map<String, dynamic> json) {
    return PPFListResponse(
      ppfAccounts: (json['ppfAccounts'] as List<dynamic>?)
              ?.map((item) => PPFModel.fromJson(item as Map<String, dynamic>))
              .toList() ??
          [],
      total: (json['total'] as num?)?.toInt() ?? 0,
    );
  }
}

