/// Bank Account Models
/// Represents bank accounts stored in the database

class BankAccount {
  final String id;
  final String userId;
  final String accountHolderName;
  final String? accountNumber; // Decrypted from backend
  final String? accountNumberLast4;
  final String ifscCode;
  final String bankName;
  final String? bankNameCustom;
  final String? branchName;
  final String? branchAddress;
  final String? branchCode;
  final String accountType;
  final String? accountTypeCustom;
  final double currentBalance;
  final double availableBalance;
  final double minimumBalance;
  final bool isActive;
  final bool isPrimary;
  final DateTime? accountOpeningDate;
  final String? notes;
  final List<String> tags;
  final DateTime createdAt;
  final DateTime updatedAt;

  BankAccount({
    required this.id,
    required this.userId,
    required this.accountHolderName,
    this.accountNumber,
    this.accountNumberLast4,
    required this.ifscCode,
    required this.bankName,
    this.bankNameCustom,
    this.branchName,
    this.branchAddress,
    this.branchCode,
    required this.accountType,
    this.accountTypeCustom,
    this.currentBalance = 0.0,
    this.availableBalance = 0.0,
    this.minimumBalance = 0.0,
    this.isActive = true,
    this.isPrimary = false,
    this.accountOpeningDate,
    this.notes,
    this.tags = const [],
    required this.createdAt,
    required this.updatedAt,
  });

  factory BankAccount.fromJson(Map<String, dynamic> json) {
    return BankAccount(
      id: json['id']?.toString() ?? '',
      userId: json['userId']?.toString() ?? json['user_id']?.toString() ?? '',
      accountHolderName: json['accountHolderName']?.toString() ?? 
                         json['account_holder_name']?.toString() ?? '',
      accountNumber: json['accountNumber']?.toString(),
      accountNumberLast4: json['accountNumberLast4']?.toString() ?? 
                          json['account_number_last_4']?.toString(),
      ifscCode: json['ifscCode']?.toString() ?? json['ifsc_code']?.toString() ?? '',
      bankName: json['bankName']?.toString() ?? json['bank_name']?.toString() ?? '',
      bankNameCustom: json['bankNameCustom']?.toString() ?? 
                      json['bank_name_custom']?.toString(),
      branchName: json['branchName']?.toString() ?? json['branch_name']?.toString(),
      branchAddress: json['branchAddress']?.toString() ?? 
                    json['branch_address']?.toString(),
      branchCode: json['branchCode']?.toString() ?? json['branch_code']?.toString(),
      accountType: json['accountType']?.toString() ?? 
                   json['account_type']?.toString() ?? '',
      accountTypeCustom: json['accountTypeCustom']?.toString() ?? 
                        json['account_type_custom']?.toString(),
      currentBalance: (json['currentBalance'] as num?)?.toDouble() ?? 
                      (json['current_balance'] as num?)?.toDouble() ?? 0.0,
      availableBalance: (json['availableBalance'] as num?)?.toDouble() ?? 
                        (json['available_balance'] as num?)?.toDouble() ?? 0.0,
      minimumBalance: (json['minimumBalance'] as num?)?.toDouble() ?? 
                      (json['minimum_balance'] as num?)?.toDouble() ?? 0.0,
      isActive: json['isActive'] as bool? ?? json['is_active'] as bool? ?? true,
      isPrimary: json['isPrimary'] as bool? ?? json['is_primary'] as bool? ?? false,
      accountOpeningDate: json['accountOpeningDate'] != null
          ? DateTime.parse(json['accountOpeningDate'] as String)
          : json['account_opening_date'] != null
              ? DateTime.parse(json['account_opening_date'] as String)
              : null,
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
      'accountHolderName': accountHolderName,
      'accountNumber': accountNumber,
      'ifscCode': ifscCode,
      'bankName': bankName,
      if (bankNameCustom != null) 'bankNameCustom': bankNameCustom,
      if (branchName != null) 'branchName': branchName,
      if (branchAddress != null) 'branchAddress': branchAddress,
      if (branchCode != null) 'branchCode': branchCode,
      'accountType': accountType,
      if (accountTypeCustom != null) 'accountTypeCustom': accountTypeCustom,
      'currentBalance': currentBalance,
      'availableBalance': availableBalance,
      'minimumBalance': minimumBalance,
      'isActive': isActive,
      'isPrimary': isPrimary,
      if (accountOpeningDate != null) 'accountOpeningDate': accountOpeningDate?.toIso8601String(),
      if (notes != null) 'notes': notes,
      if (tags.isNotEmpty) 'tags': tags,
    };
  }

  BankAccount copyWith({
    String? id,
    String? userId,
    String? accountHolderName,
    String? accountNumber,
    String? accountNumberLast4,
    String? ifscCode,
    String? bankName,
    String? bankNameCustom,
    String? branchName,
    String? branchAddress,
    String? branchCode,
    String? accountType,
    String? accountTypeCustom,
    double? currentBalance,
    double? availableBalance,
    double? minimumBalance,
    bool? isActive,
    bool? isPrimary,
    DateTime? accountOpeningDate,
    String? notes,
    List<String>? tags,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return BankAccount(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      accountHolderName: accountHolderName ?? this.accountHolderName,
      accountNumber: accountNumber ?? this.accountNumber,
      accountNumberLast4: accountNumberLast4 ?? this.accountNumberLast4,
      ifscCode: ifscCode ?? this.ifscCode,
      bankName: bankName ?? this.bankName,
      bankNameCustom: bankNameCustom ?? this.bankNameCustom,
      branchName: branchName ?? this.branchName,
      branchAddress: branchAddress ?? this.branchAddress,
      branchCode: branchCode ?? this.branchCode,
      accountType: accountType ?? this.accountType,
      accountTypeCustom: accountTypeCustom ?? this.accountTypeCustom,
      currentBalance: currentBalance ?? this.currentBalance,
      availableBalance: availableBalance ?? this.availableBalance,
      minimumBalance: minimumBalance ?? this.minimumBalance,
      isActive: isActive ?? this.isActive,
      isPrimary: isPrimary ?? this.isPrimary,
      accountOpeningDate: accountOpeningDate ?? this.accountOpeningDate,
      notes: notes ?? this.notes,
      tags: tags ?? this.tags,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class BankAccountSummary {
  final int totalAccounts;
  final double totalBalance;
  final int activeAccounts;
  final int primaryAccounts;

  BankAccountSummary({
    required this.totalAccounts,
    required this.totalBalance,
    required this.activeAccounts,
    required this.primaryAccounts,
  });

  factory BankAccountSummary.fromJson(Map<String, dynamic> json) {
    return BankAccountSummary(
      totalAccounts: (json['totalAccounts'] as num?)?.toInt() ?? 
                     (json['total_accounts'] as num?)?.toInt() ?? 0,
      totalBalance: (json['totalBalance'] as num?)?.toDouble() ?? 
                    (json['total_balance'] as num?)?.toDouble() ?? 0.0,
      activeAccounts: (json['activeAccounts'] as num?)?.toInt() ?? 
                      (json['active_accounts'] as num?)?.toInt() ?? 0,
      primaryAccounts: (json['primaryAccounts'] as num?)?.toInt() ?? 
                       (json['primary_accounts'] as num?)?.toInt() ?? 0,
    );
  }
}

