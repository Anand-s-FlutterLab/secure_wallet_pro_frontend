class RDModel {
  final String id;
  final String investmentId;
  final String rdNumber;
  final String certificateNumber;
  final String investmentName;
  final String bankName;
  final String branchName;
  final String? branchCode;
  final String ifscCode;
  final double installmentAmount;
  final String frequency;
  final int tenureMonths;
  final double interestRate;
  final String compoundingFrequency;
  final int totalInstallments;
  final DateTime startDate;
  final DateTime maturityDate;
  final double maturityAmount;
  final double calculatedMaturityAmount;
  final bool autoRenewal;
  final String nomineeName;
  final String? nomineeRelationship;
  final double nomineeSharePercentage;
  final bool? prematureWithdrawalAllowed;
  final double penaltyRate;
  final int minTenureForPremature;
  final DateTime? nextInstallmentDate;
  final int totalPaidInstallments;
  final double totalAmountPaid;
  final String? specialInstructions;
  final String status;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int? documentCount;
  final int totalInstallmentsCount;
  final int paidInstallmentsCount;
  final int overdueInstallmentsCount;
  final List<RDDocument>? documents;

  RDModel({
    required this.id,
    required this.investmentId,
    required this.rdNumber,
    required this.certificateNumber,
    required this.investmentName,
    required this.bankName,
    required this.branchName,
    this.branchCode,
    required this.ifscCode,
    required this.installmentAmount,
    required this.frequency,
    required this.tenureMonths,
    required this.interestRate,
    required this.compoundingFrequency,
    required this.totalInstallments,
    required this.startDate,
    required this.maturityDate,
    required this.maturityAmount,
    required this.calculatedMaturityAmount,
    required this.autoRenewal,
    required this.nomineeName,
    this.nomineeRelationship,
    required this.nomineeSharePercentage,
    this.prematureWithdrawalAllowed,
    required this.penaltyRate,
    required this.minTenureForPremature,
    this.nextInstallmentDate,
    required this.totalPaidInstallments,
    required this.totalAmountPaid,
    this.specialInstructions,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    this.documentCount,
    required this.totalInstallmentsCount,
    required this.paidInstallmentsCount,
    required this.overdueInstallmentsCount,
    this.documents,
  });

  factory RDModel.fromJson(Map<String, dynamic> json) {
    return RDModel(
      id: json['id']?.toString() ?? '',
      investmentId: json['investmentId']?.toString() ?? '',
      rdNumber: json['rdNumber']?.toString() ?? '',
      certificateNumber: json['certificateNumber']?.toString() ?? '',
      investmentName: json['investmentName']?.toString() ?? '',
      bankName: json['bankName']?.toString() ?? '',
      branchName: json['branchName']?.toString() ?? '',
      branchCode: json['branchCode']?.toString(),
      ifscCode: json['ifscCode']?.toString() ?? '',
      installmentAmount: (json['installmentAmount'] as num?)?.toDouble() ?? 0.0,
      frequency: json['frequency']?.toString() ?? 'monthly',
      tenureMonths: (json['tenureMonths'] as num?)?.toInt() ?? 0,
      interestRate: (json['interestRate'] as num?)?.toDouble() ?? 0.0,
      compoundingFrequency: json['compoundingFrequency']?.toString() ?? 'quarterly',
      totalInstallments: (json['totalInstallments'] as num?)?.toInt() ?? 0,
      startDate: json['startDate'] != null 
          ? DateTime.parse(json['startDate'] as String)
          : DateTime.now(),
      maturityDate: json['maturityDate'] != null
          ? DateTime.parse(json['maturityDate'] as String)
          : DateTime.now(),
      maturityAmount: (json['maturityAmount'] as num?)?.toDouble() ?? 0.0,
      calculatedMaturityAmount: (json['calculatedMaturityAmount'] as num?)?.toDouble() ?? 0.0,
      autoRenewal: json['autoRenewal'] == true,
      nomineeName: json['nomineeName']?.toString() ?? '',
      nomineeRelationship: json['nomineeRelationship']?.toString(),
      nomineeSharePercentage: (json['nomineeSharePercentage'] as num?)?.toDouble() ?? 100.0,
      prematureWithdrawalAllowed: json['prematureWithdrawalAllowed'] as bool?,
      penaltyRate: (json['penaltyRate'] as num?)?.toDouble() ?? 0.0,
      minTenureForPremature: (json['minTenureForPremature'] as num?)?.toInt() ?? 6,
      nextInstallmentDate: json['nextInstallmentDate'] != null
          ? DateTime.parse(json['nextInstallmentDate'] as String)
          : null,
      totalPaidInstallments: (json['totalPaidInstallments'] as num?)?.toInt() ?? 0,
      totalAmountPaid: (json['totalAmountPaid'] as num?)?.toDouble() ?? 0.0,
      specialInstructions: json['specialInstructions']?.toString(),
      status: json['status']?.toString() ?? 'active',
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : DateTime.now(),
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'] as String)
          : DateTime.now(),
      documentCount: (json['documentCount'] as num?)?.toInt(),
      totalInstallmentsCount: (json['totalInstallmentsCount'] as num?)?.toInt() ?? 0,
      paidInstallmentsCount: (json['paidInstallmentsCount'] as num?)?.toInt() ?? 0,
      overdueInstallmentsCount: (json['overdueInstallmentsCount'] as num?)?.toInt() ?? 0,
      documents: json['documents'] != null
          ? (json['documents'] as List)
              .map((doc) => RDDocument.fromJson(doc as Map<String, dynamic>))
              .toList()
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'investmentId': investmentId,
      'rdNumber': rdNumber,
      'certificateNumber': certificateNumber,
      'investmentName': investmentName,
      'bankName': bankName,
      'branchName': branchName,
      'branchCode': branchCode,
      'ifscCode': ifscCode,
      'installmentAmount': installmentAmount,
      'frequency': frequency,
      'tenureMonths': tenureMonths,
      'interestRate': interestRate,
      'compoundingFrequency': compoundingFrequency,
      'totalInstallments': totalInstallments,
      'startDate': startDate.toIso8601String(),
      'maturityDate': maturityDate.toIso8601String(),
      'maturityAmount': maturityAmount,
      'calculatedMaturityAmount': calculatedMaturityAmount,
      'autoRenewal': autoRenewal,
      'nomineeName': nomineeName,
      'nomineeRelationship': nomineeRelationship,
      'nomineeSharePercentage': nomineeSharePercentage,
      'prematureWithdrawalAllowed': prematureWithdrawalAllowed,
      'penaltyRate': penaltyRate,
      'minTenureForPremature': minTenureForPremature,
      'nextInstallmentDate': nextInstallmentDate?.toIso8601String(),
      'totalPaidInstallments': totalPaidInstallments,
      'totalAmountPaid': totalAmountPaid,
      'specialInstructions': specialInstructions,
      'status': status,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'documentCount': documentCount,
      'totalInstallmentsCount': totalInstallmentsCount,
      'paidInstallmentsCount': paidInstallmentsCount,
      'overdueInstallmentsCount': overdueInstallmentsCount,
      'documents': documents?.map((doc) => doc.toJson()).toList(),
    };
  }

  int getDaysToMaturity() {
    return maturityDate.difference(DateTime.now()).inDays;
  }

  bool isMatured() {
    return DateTime.now().isAfter(maturityDate);
  }

  double getExpectedReturns() {
    // Expected returns = Total interest earned = Maturity amount - Total principal invested
    // Use calculatedMaturityAmount if available (more accurate), otherwise use maturityAmount
    final effectiveMaturityAmount = calculatedMaturityAmount > 0 
        ? calculatedMaturityAmount 
        : maturityAmount;
    final totalPrincipalInvested = totalInstallments * installmentAmount;
    return effectiveMaturityAmount - totalPrincipalInvested;
  }
  
  /// Get the effective maturity amount (prefers calculated over user-provided)
  double getEffectiveMaturityAmount() {
    return calculatedMaturityAmount > 0 
        ? calculatedMaturityAmount 
        : maturityAmount;
  }

  String getStatusColor() {
    switch (status.toLowerCase()) {
      case 'active':
        return 'green';
      case 'matured':
        return 'blue';
      case 'closed':
        return 'grey';
      default:
        return 'orange';
    }
  }

  int getPendingInstallments() {
    return totalInstallments - paidInstallmentsCount;
  }

  double getCompletionPercentage() {
    if (totalInstallments == 0) return 0;
    return (paidInstallmentsCount / totalInstallments) * 100;
  }
}

class RDDocument {
  final String linkId;
  final String documentId;
  final String documentType;
  final String description;
  final bool isPrimary;
  final DateTime linkedAt;
  final String fileKey;
  final String originalFilename;
  final String fileSize;
  final String mimeType;
  final DateTime uploadedAt;
  final Map<String, dynamic>? metadata;
  final String? presignedUrl;
  final DateTime? urlExpiresAt;
  final String? downloadEndpoint;
  final String? presignedUrlEndpoint;
  final bool? isImage;
  final bool? isPdf;
  final String? fileExtension;

  RDDocument({
    required this.linkId,
    required this.documentId,
    required this.documentType,
    required this.description,
    required this.isPrimary,
    required this.linkedAt,
    required this.fileKey,
    required this.originalFilename,
    required this.fileSize,
    required this.mimeType,
    required this.uploadedAt,
    this.metadata,
    this.presignedUrl,
    this.urlExpiresAt,
    this.downloadEndpoint,
    this.presignedUrlEndpoint,
    this.isImage,
    this.isPdf,
    this.fileExtension,
  });

  factory RDDocument.fromJson(Map<String, dynamic> json) {
    return RDDocument(
      linkId: json['linkId']?.toString() ?? '',
      documentId: json['documentId']?.toString() ?? '',
      documentType: json['documentType']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      isPrimary: json['isPrimary'] == true,
      linkedAt: json['linkedAt'] != null
          ? DateTime.parse(json['linkedAt'] as String)
          : DateTime.now(),
      fileKey: json['fileKey']?.toString() ?? '',
      originalFilename: json['originalFilename']?.toString() ?? '',
      fileSize: json['fileSize']?.toString() ?? '0',
      mimeType: json['mimeType']?.toString() ?? '',
      uploadedAt: json['uploadedAt'] != null
          ? DateTime.parse(json['uploadedAt'] as String)
          : DateTime.now(),
      metadata: json['metadata'] as Map<String, dynamic>?,
      presignedUrl: json['presignedUrl']?.toString(),
      urlExpiresAt: json['urlExpiresAt'] != null
          ? DateTime.parse(json['urlExpiresAt'] as String)
          : null,
      downloadEndpoint: json['downloadEndpoint']?.toString(),
      presignedUrlEndpoint: json['presignedUrlEndpoint']?.toString(),
      isImage: json['isImage'] as bool?,
      isPdf: json['isPdf'] as bool?,
      fileExtension: json['fileExtension']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'linkId': linkId,
      'documentId': documentId,
      'documentType': documentType,
      'description': description,
      'isPrimary': isPrimary,
      'linkedAt': linkedAt.toIso8601String(),
      'fileKey': fileKey,
      'originalFilename': originalFilename,
      'fileSize': fileSize,
      'mimeType': mimeType,
      'uploadedAt': uploadedAt.toIso8601String(),
      'metadata': metadata,
      'presignedUrl': presignedUrl,
      'urlExpiresAt': urlExpiresAt?.toIso8601String(),
      'downloadEndpoint': downloadEndpoint,
      'presignedUrlEndpoint': presignedUrlEndpoint,
      'isImage': isImage,
      'isPdf': isPdf,
      'fileExtension': fileExtension,
    };
  }

  String getFormattedFileSize() {
    final bytes = int.tryParse(fileSize) ?? 0;
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
}

