class DonationSummaryModel {
  final double totalDonated;
  final int totalDonations;
  final double totalExpectedContribution;
  final int totalMonthsTracked;
  final int monthsContributed;
  final double yearDonated;
  final double yearExpected;
  final double pendingContribution;
  final double currentSalary;
  final double donationPercentage;
  final double monthlyExpectedContribution;

  DonationSummaryModel({
    required this.totalDonated,
    required this.totalDonations,
    required this.totalExpectedContribution,
    required this.totalMonthsTracked,
    required this.monthsContributed,
    required this.yearDonated,
    required this.yearExpected,
    required this.pendingContribution,
    required this.currentSalary,
    required this.donationPercentage,
    required this.monthlyExpectedContribution,
  });

  factory DonationSummaryModel.fromJson(Map<String, dynamic> json) {
    // Helper function to safely parse numeric values (handles both String and num)
    double _parseDouble(dynamic value) {
      if (value == null) return 0.0;
      if (value is num) return value.toDouble();
      if (value is String) return double.tryParse(value) ?? 0.0;
      return 0.0;
    }

    int _parseInt(dynamic value) {
      if (value == null) return 0;
      if (value is num) return value.toInt();
      if (value is String) return int.tryParse(value) ?? 0;
      return 0;
    }

    return DonationSummaryModel(
      totalDonated: _parseDouble(json['totalDonated'] ?? json['total_donated']),
      totalDonations: _parseInt(json['totalDonations'] ?? json['total_donations']),
      totalExpectedContribution: _parseDouble(json['totalExpectedContribution'] ?? json['total_expected_contribution']),
      totalMonthsTracked: _parseInt(json['totalMonthsTracked'] ?? json['total_months_tracked']),
      monthsContributed: _parseInt(json['monthsContributed'] ?? json['months_contributed']),
      yearDonated: _parseDouble(json['yearDonated'] ?? json['year_donated']),
      yearExpected: _parseDouble(json['yearExpected'] ?? json['year_expected']),
      pendingContribution: _parseDouble(json['pendingContribution'] ?? json['pending_contribution']),
      currentSalary: _parseDouble(json['currentSalary'] ?? json['current_salary']),
      donationPercentage: _parseDouble(json['donationPercentage'] ?? json['donation_percentage']) != 0.0
          ? _parseDouble(json['donationPercentage'] ?? json['donation_percentage'])
          : 2.0,
      monthlyExpectedContribution: _parseDouble(json['monthlyExpectedContribution'] ?? json['monthly_expected_contribution']),
    );
  }

  double get contributionCompletionRate {
    if (totalExpectedContribution == 0) return 0.0;
    return (totalDonated / totalExpectedContribution * 100).clamp(0.0, 100.0);
  }

  double get yearContributionCompletionRate {
    if (yearExpected == 0) return 0.0;
    return (yearDonated / yearExpected * 100).clamp(0.0, 100.0);
  }
}

