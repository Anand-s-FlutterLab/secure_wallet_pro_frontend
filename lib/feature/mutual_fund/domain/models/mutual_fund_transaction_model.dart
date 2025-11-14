class MutualFundTransactionModel {
  final String id;
  final String type; // 'SIP', 'investment', 'redemption', etc.
  final DateTime date;
  final double amount;
  final String? description;
  final String? fundName;
  final String? investmentName;
  final String? mutualFundId;
  final double? nav;
  final double? units;
  final String? notes;

  MutualFundTransactionModel({
    required this.id,
    required this.type,
    required this.date,
    required this.amount,
    this.description,
    this.fundName,
    this.investmentName,
    this.mutualFundId,
    this.nav,
    this.units,
    this.notes,
  });

  factory MutualFundTransactionModel.fromJson(Map<String, dynamic> json) {
    return MutualFundTransactionModel(
      id: json['id']?.toString() ?? '',
      type: json['type']?.toString() ?? '',
      date: json['date'] != null
          ? DateTime.parse(json['date'] as String)
          : DateTime.now(),
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      description: json['description']?.toString(),
      fundName: json['fundName']?.toString(),
      investmentName: json['investmentName']?.toString(),
      mutualFundId: json['mutualFundId']?.toString(),
      nav: (json['nav'] as num?)?.toDouble(),
      units: (json['units'] as num?)?.toDouble(),
      notes: json['notes']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type,
      'date': date.toIso8601String(),
      'amount': amount,
      'description': description,
      'fundName': fundName,
      'investmentName': investmentName,
      'mutualFundId': mutualFundId,
      'nav': nav,
      'units': units,
      'notes': notes,
    };
  }

  bool isSip() {
    return type == 'SIP';
  }
}

