class SalarySettingsModel {
  final String id;
  final String userId;
  final double monthlySalary;
  final double donationPercentage;
  final DateTime effectiveFrom;
  final DateTime? effectiveTo;
  final String currency;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  SalarySettingsModel({
    required this.id,
    required this.userId,
    required this.monthlySalary,
    required this.donationPercentage,
    required this.effectiveFrom,
    this.effectiveTo,
    required this.currency,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  factory SalarySettingsModel.fromJson(Map<String, dynamic> json) {
    // Helper function to safely parse numeric values (handles both String and num)
    double _parseDouble(dynamic value) {
      if (value == null) return 0.0;
      if (value is num) return value.toDouble();
      if (value is String) return double.tryParse(value) ?? 0.0;
      return 0.0;
    }

    return SalarySettingsModel(
      id: json['id']?.toString() ?? '',
      userId: json['userId']?.toString() ?? json['user_id']?.toString() ?? '',
      monthlySalary: _parseDouble(json['monthlySalary'] ?? json['monthly_salary']),
      donationPercentage: _parseDouble(json['donationPercentage'] ?? json['donation_percentage']) != 0.0
          ? _parseDouble(json['donationPercentage'] ?? json['donation_percentage'])
          : 2.0,
      effectiveFrom: json['effectiveFrom'] != null
          ? DateTime.parse(json['effectiveFrom'] as String)
          : json['effective_from'] != null
              ? DateTime.parse(json['effective_from'] as String)
              : DateTime.now(),
      effectiveTo: json['effectiveTo'] != null
          ? DateTime.parse(json['effectiveTo'] as String)
          : json['effective_to'] != null
              ? DateTime.tryParse(json['effective_to'] as String)
              : null,
      currency: json['currency']?.toString() ?? 'INR',
      notes: json['notes']?.toString(),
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

  Map<String, dynamic> toJson() {
    return {
      'monthlySalary': monthlySalary,
      'donationPercentage': donationPercentage,
      'effectiveFrom': effectiveFrom.toIso8601String().split('T')[0],
      'currency': currency,
      'notes': notes,
    };
  }

  double get monthlyExpectedContribution => monthlySalary * donationPercentage / 100;
}

