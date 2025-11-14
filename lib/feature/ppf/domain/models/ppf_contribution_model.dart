class PPFContributionModel {
  final String id;
  final String ppfAccountId;
  final DateTime contributionDate;
  final double amount;
  final String? notes;
  final String? paymentReference;
  final DateTime createdAt;
  final DateTime? updatedAt;

  PPFContributionModel({
    required this.id,
    required this.ppfAccountId,
    required this.contributionDate,
    required this.amount,
    this.notes,
    this.paymentReference,
    required this.createdAt,
    this.updatedAt,
  });

  factory PPFContributionModel.fromJson(Map<String, dynamic> json) {
    return PPFContributionModel(
      id: json['id']?.toString() ?? '',
      ppfAccountId: json['ppfAccountId']?.toString() ?? '',
      contributionDate: json['contributionDate'] != null
          ? DateTime.parse(json['contributionDate'] as String)
          : DateTime.now(),
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      notes: json['notes']?.toString(),
      paymentReference: json['paymentReference']?.toString(),
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : DateTime.now(),
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'ppfAccountId': ppfAccountId,
      'contributionDate': contributionDate.toIso8601String().split('T')[0],
      'amount': amount,
      'notes': notes,
      'paymentReference': paymentReference,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }
}

class PPFContributionListResponse {
  final List<PPFContributionModel> contributions;

  PPFContributionListResponse({
    required this.contributions,
  });

  factory PPFContributionListResponse.fromJson(Map<String, dynamic> json) {
    return PPFContributionListResponse(
      contributions: (json['contributions'] as List<dynamic>?)
              ?.map((item) => PPFContributionModel.fromJson(item as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }
}

