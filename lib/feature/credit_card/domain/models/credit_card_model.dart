/// Credit Card Models
/// Represents credit cards stored in the database

class CreditCard {
  final String id;
  final String userId;
  final String cardHolderName;
  final String? cardNumber; // Decrypted from backend
  final String? cardNumberLast4;
  final String? cvv; // Decrypted from backend (if stored)
  final int expiryMonth;
  final int expiryYear;
  final String cardType;
  final String cardNetwork;
  final String bankName;
  final String? bankNameCustom;
  final double creditLimit;
  final double availableCredit;
  final double currentBalance;
  final double minimumPaymentDue;
  final int? billingDate;
  final int? paymentDueDate;
  final bool isActive;
  final bool isPrimary;
  final bool isBlocked;
  final DateTime? cardIssueDate;
  final String? pin; // Decrypted from backend (if stored)
  final String? notes;
  final List<String> tags;
  final DateTime createdAt;
  final DateTime updatedAt;

  CreditCard({
    required this.id,
    required this.userId,
    required this.cardHolderName,
    this.cardNumber,
    this.cardNumberLast4,
    this.cvv,
    required this.expiryMonth,
    required this.expiryYear,
    required this.cardType,
    required this.cardNetwork,
    required this.bankName,
    this.bankNameCustom,
    this.creditLimit = 0.0,
    this.availableCredit = 0.0,
    this.currentBalance = 0.0,
    this.minimumPaymentDue = 0.0,
    this.billingDate,
    this.paymentDueDate,
    this.isActive = true,
    this.isPrimary = false,
    this.isBlocked = false,
    this.cardIssueDate,
    this.pin,
    this.notes,
    this.tags = const [],
    required this.createdAt,
    required this.updatedAt,
  });

  factory CreditCard.fromJson(Map<String, dynamic> json) {
    return CreditCard(
      id: json['id']?.toString() ?? '',
      userId: json['userId']?.toString() ?? json['user_id']?.toString() ?? '',
      cardHolderName: json['cardHolderName']?.toString() ?? 
                      json['card_holder_name']?.toString() ?? '',
      cardNumber: json['cardNumber']?.toString(),
      cardNumberLast4: json['cardNumberLast4']?.toString() ?? 
                       json['card_number_last_4']?.toString(),
      cvv: json['cvv']?.toString(),
      expiryMonth: (json['expiryMonth'] as num?)?.toInt() ?? 
                   (json['expiry_month'] as num?)?.toInt() ?? 1,
      expiryYear: (json['expiryYear'] as num?)?.toInt() ?? 
                  (json['expiry_year'] as num?)?.toInt() ?? 2000,
      cardType: json['cardType']?.toString() ?? 
                json['card_type']?.toString() ?? '',
      cardNetwork: json['cardNetwork']?.toString() ?? 
                   json['card_network']?.toString() ?? '',
      bankName: json['bankName']?.toString() ?? json['bank_name']?.toString() ?? '',
      bankNameCustom: json['bankNameCustom']?.toString() ?? 
                      json['bank_name_custom']?.toString(),
      creditLimit: (json['creditLimit'] as num?)?.toDouble() ?? 
                   (json['credit_limit'] as num?)?.toDouble() ?? 0.0,
      availableCredit: (json['availableCredit'] as num?)?.toDouble() ?? 
                       (json['available_credit'] as num?)?.toDouble() ?? 0.0,
      currentBalance: (json['currentBalance'] as num?)?.toDouble() ?? 
                      (json['current_balance'] as num?)?.toDouble() ?? 0.0,
      minimumPaymentDue: (json['minimumPaymentDue'] as num?)?.toDouble() ?? 
                         (json['minimum_payment_due'] as num?)?.toDouble() ?? 0.0,
      billingDate: (json['billingDate'] as num?)?.toInt() ?? 
                   (json['billing_date'] as num?)?.toInt(),
      paymentDueDate: (json['paymentDueDate'] as num?)?.toInt() ?? 
                      (json['payment_due_date'] as num?)?.toInt(),
      isActive: json['isActive'] as bool? ?? json['is_active'] as bool? ?? true,
      isPrimary: json['isPrimary'] as bool? ?? json['is_primary'] as bool? ?? false,
      isBlocked: json['isBlocked'] as bool? ?? json['is_blocked'] as bool? ?? false,
      cardIssueDate: json['cardIssueDate'] != null
          ? DateTime.parse(json['cardIssueDate'] as String)
          : json['card_issue_date'] != null
              ? DateTime.parse(json['card_issue_date'] as String)
              : null,
      pin: json['pin']?.toString(),
      notes: json['notes']?.toString(),
      tags: json['tags'] != null 
          ? List<String>.from(json['tags'] as List)
          : [],
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : DateTime.parse(json['created_at'] as String),
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'] as String)
          : DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'cardHolderName': cardHolderName,
      'cardNumber': cardNumber,
      if (cvv != null) 'cvv': cvv,
      'expiryMonth': expiryMonth,
      'expiryYear': expiryYear,
      'cardType': cardType,
      'cardNetwork': cardNetwork,
      'bankName': bankName,
      if (bankNameCustom != null) 'bankNameCustom': bankNameCustom,
      'creditLimit': creditLimit,
      'availableCredit': availableCredit,
      'currentBalance': currentBalance,
      'minimumPaymentDue': minimumPaymentDue,
      if (billingDate != null) 'billingDate': billingDate,
      if (paymentDueDate != null) 'paymentDueDate': paymentDueDate,
      'isActive': isActive,
      'isPrimary': isPrimary,
      'isBlocked': isBlocked,
      if (cardIssueDate != null) 'cardIssueDate': cardIssueDate?.toIso8601String(),
      if (pin != null) 'pin': pin,
      if (notes != null) 'notes': notes,
      if (tags.isNotEmpty) 'tags': tags,
    };
  }

  CreditCard copyWith({
    String? id,
    String? userId,
    String? cardHolderName,
    String? cardNumber,
    String? cardNumberLast4,
    String? cvv,
    int? expiryMonth,
    int? expiryYear,
    String? cardType,
    String? cardNetwork,
    String? bankName,
    String? bankNameCustom,
    double? creditLimit,
    double? availableCredit,
    double? currentBalance,
    double? minimumPaymentDue,
    int? billingDate,
    int? paymentDueDate,
    bool? isActive,
    bool? isPrimary,
    bool? isBlocked,
    DateTime? cardIssueDate,
    String? pin,
    String? notes,
    List<String>? tags,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return CreditCard(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      cardHolderName: cardHolderName ?? this.cardHolderName,
      cardNumber: cardNumber ?? this.cardNumber,
      cardNumberLast4: cardNumberLast4 ?? this.cardNumberLast4,
      cvv: cvv ?? this.cvv,
      expiryMonth: expiryMonth ?? this.expiryMonth,
      expiryYear: expiryYear ?? this.expiryYear,
      cardType: cardType ?? this.cardType,
      cardNetwork: cardNetwork ?? this.cardNetwork,
      bankName: bankName ?? this.bankName,
      bankNameCustom: bankNameCustom ?? this.bankNameCustom,
      creditLimit: creditLimit ?? this.creditLimit,
      availableCredit: availableCredit ?? this.availableCredit,
      currentBalance: currentBalance ?? this.currentBalance,
      minimumPaymentDue: minimumPaymentDue ?? this.minimumPaymentDue,
      billingDate: billingDate ?? this.billingDate,
      paymentDueDate: paymentDueDate ?? this.paymentDueDate,
      isActive: isActive ?? this.isActive,
      isPrimary: isPrimary ?? this.isPrimary,
      isBlocked: isBlocked ?? this.isBlocked,
      cardIssueDate: cardIssueDate ?? this.cardIssueDate,
      pin: pin ?? this.pin,
      notes: notes ?? this.notes,
      tags: tags ?? this.tags,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  String get formattedExpiryDate {
    return '${expiryMonth.toString().padLeft(2, '0')}/${expiryYear.toString().substring(2)}';
  }

  bool get isExpired {
    final now = DateTime.now();
    return expiryYear < now.year || 
           (expiryYear == now.year && expiryMonth < now.month);
  }

  bool get isExpiringSoon {
    final now = DateTime.now();
    final monthsUntilExpiry = (expiryYear - now.year) * 12 + (expiryMonth - now.month);
    return monthsUntilExpiry <= 3 && monthsUntilExpiry > 0;
  }
}

class CreditCardSummary {
  final int totalCards;
  final double totalCreditLimit;
  final double totalAvailableCredit;
  final double totalCurrentBalance;
  final int activeCards;
  final int primaryCards;

  CreditCardSummary({
    required this.totalCards,
    required this.totalCreditLimit,
    required this.totalAvailableCredit,
    required this.totalCurrentBalance,
    required this.activeCards,
    required this.primaryCards,
  });

  factory CreditCardSummary.fromJson(Map<String, dynamic> json) {
    return CreditCardSummary(
      totalCards: (json['totalCards'] as num?)?.toInt() ?? 
                 (json['total_cards'] as num?)?.toInt() ?? 0,
      totalCreditLimit: (json['totalCreditLimit'] as num?)?.toDouble() ?? 
                        (json['total_credit_limit'] as num?)?.toDouble() ?? 0.0,
      totalAvailableCredit: (json['totalAvailableCredit'] as num?)?.toDouble() ?? 
                            (json['total_available_credit'] as num?)?.toDouble() ?? 0.0,
      totalCurrentBalance: (json['totalCurrentBalance'] as num?)?.toDouble() ?? 
                           (json['total_current_balance'] as num?)?.toDouble() ?? 0.0,
      activeCards: (json['activeCards'] as num?)?.toInt() ?? 
                   (json['active_cards'] as num?)?.toInt() ?? 0,
      primaryCards: (json['primaryCards'] as num?)?.toInt() ?? 
                    (json['primary_cards'] as num?)?.toInt() ?? 0,
    );
  }
}

