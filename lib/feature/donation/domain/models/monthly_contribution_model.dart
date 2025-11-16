class MonthlyContributionModel {
  final String id;
  final String userId;
  final DateTime contributionMonth;
  final double monthlySalary;
  final double contributionPercentage;
  final double expectedContribution;
  final bool isContributed;
  final String? actualDonationId;
  final DateTime createdAt;
  final DateTime updatedAt;

  MonthlyContributionModel({
    required this.id,
    required this.userId,
    required this.contributionMonth,
    required this.monthlySalary,
    required this.contributionPercentage,
    required this.expectedContribution,
    required this.isContributed,
    this.actualDonationId,
    required this.createdAt,
    required this.updatedAt,
  });

  factory MonthlyContributionModel.fromJson(Map<String, dynamic> json) {
    // Helper function to safely parse numeric values (handles both String and num)
    double _parseDouble(dynamic value) {
      if (value == null) return 0.0;
      if (value is num) return value.toDouble();
      if (value is String) return double.tryParse(value) ?? 0.0;
      return 0.0;
    }

    return MonthlyContributionModel(
      id: json['id']?.toString() ?? '',
      userId: json['userId']?.toString() ?? json['user_id']?.toString() ?? '',
      contributionMonth: json['contributionMonth'] != null
          ? DateTime.parse(json['contributionMonth'] as String)
          : json['contribution_month'] != null
              ? DateTime.parse(json['contribution_month'] as String)
              : DateTime.now(),
      monthlySalary: _parseDouble(json['monthlySalary'] ?? json['monthly_salary']),
      contributionPercentage: _parseDouble(json['contributionPercentage'] ?? json['contribution_percentage']) != 0.0
          ? _parseDouble(json['contributionPercentage'] ?? json['contribution_percentage'])
          : 2.0,
      expectedContribution: _parseDouble(json['expectedContribution'] ?? json['expected_contribution']),
      isContributed: json['isContributed'] == true || json['is_contributed'] == true,
      actualDonationId: json['actualDonationId']?.toString() ?? json['actual_donation_id']?.toString(),
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : json['created_at'] != null
              ? DateTime.parse(json['created_at'] as String)
              : DateTime.now(),
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'] as String)
          : json['updated_at'] != null
              ? DateTime.parse(json['updated_at'] as String)
              : DateTime.now(),
    );
  }
}

