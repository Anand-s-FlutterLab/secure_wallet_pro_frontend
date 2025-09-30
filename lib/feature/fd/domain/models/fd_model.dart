class FDModel {
  final String id;
  final String investmentId;
  final String fdNumber;
  final String certificateNumber;
  final String investmentName;
  final String bankName;
  final String branchName;
  final String? branchCode;
  final String ifscCode;
  final String fdType;
  final double principalAmount;
  final double interestRate;
  final int tenureMonths;
  final String? compoundingFrequency;
  final DateTime purchaseDate;
  final DateTime maturityDate;
  final double maturityAmount;
  final double calculatedMaturityAmount;
  final bool autoRenewal;
  final String nomineeName;
  final String? nomineeRelationship;
  final int nomineeSharePercentage;
  final bool? prematureWithdrawalAllowed;
  final double? penaltyRate;
  final int? minTenureForPremature;
  final String? specialInstructions;
  final String status;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int? documentCount;
  final List<FDDocument>? documents;

  FDModel({
    required this.id,
    required this.investmentId,
    required this.fdNumber,
    required this.certificateNumber,
    required this.investmentName,
    required this.bankName,
    required this.branchName,
    this.branchCode,
    required this.ifscCode,
    required this.fdType,
    required this.principalAmount,
    required this.interestRate,
    required this.tenureMonths,
    this.compoundingFrequency,
    required this.purchaseDate,
    required this.maturityDate,
    required this.maturityAmount,
    required this.calculatedMaturityAmount,
    required this.autoRenewal,
    required this.nomineeName,
    this.nomineeRelationship,
    required this.nomineeSharePercentage,
    this.prematureWithdrawalAllowed,
    this.penaltyRate,
    this.minTenureForPremature,
    this.specialInstructions,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    this.documentCount,
    this.documents,
  });

  factory FDModel.fromJson(Map<String, dynamic> json) {
    return FDModel(
      id: json['id']?.toString() ?? '',
      investmentId: json['investmentId']?.toString() ?? '',
      fdNumber: json['fdNumber']?.toString() ?? '',
      certificateNumber: json['certificateNumber']?.toString() ?? '',
      investmentName: json['investmentName']?.toString() ?? '',
      bankName: json['bankName']?.toString() ?? '',
      branchName: json['branchName']?.toString() ?? '',
      branchCode: json['branchCode']?.toString(),
      ifscCode: json['ifscCode']?.toString() ?? '',
      fdType: json['fdType']?.toString() ?? 'regular',
      principalAmount: (json['principalAmount'] as num?)?.toDouble() ?? 0.0,
      interestRate: (json['interestRate'] as num?)?.toDouble() ?? 0.0,
      tenureMonths: (json['tenureMonths'] as num?)?.toInt() ?? 0,
      compoundingFrequency: json['compoundingFrequency']?.toString(),
      purchaseDate: json['purchaseDate'] != null 
          ? DateTime.parse(json['purchaseDate'] as String)
          : DateTime.now(),
      maturityDate: json['maturityDate'] != null
          ? DateTime.parse(json['maturityDate'] as String)
          : DateTime.now(),
      maturityAmount: (json['maturityAmount'] as num?)?.toDouble() ?? 0.0,
      calculatedMaturityAmount: (json['calculatedMaturityAmount'] as num?)?.toDouble() ?? 0.0,
      autoRenewal: json['autoRenewal'] == true,
      nomineeName: json['nomineeName']?.toString() ?? '',
      nomineeRelationship: json['nomineeRelationship']?.toString(),
      nomineeSharePercentage: (json['nomineeSharePercentage'] as num?)?.toInt() ?? 100,
      prematureWithdrawalAllowed: json['prematureWithdrawalAllowed'] as bool?,
      penaltyRate: json['penaltyRate'] != null 
          ? (json['penaltyRate'] as num).toDouble() 
          : null,
      minTenureForPremature: (json['minTenureForPremature'] as num?)?.toInt(),
      specialInstructions: json['specialInstructions']?.toString(),
      status: json['status']?.toString() ?? 'active',
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : DateTime.now(),
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'] as String)
          : DateTime.now(),
      documentCount: (json['documentCount'] as num?)?.toInt(),
      documents: json['documents'] != null
          ? (json['documents'] as List)
              .map((doc) => FDDocument.fromJson(doc as Map<String, dynamic>))
              .toList()
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'investmentId': investmentId,
      'fdNumber': fdNumber,
      'certificateNumber': certificateNumber,
      'investmentName': investmentName,
      'bankName': bankName,
      'branchName': branchName,
      'branchCode': branchCode,
      'ifscCode': ifscCode,
      'fdType': fdType,
      'principalAmount': principalAmount,
      'interestRate': interestRate,
      'tenureMonths': tenureMonths,
      'compoundingFrequency': compoundingFrequency,
      'purchaseDate': purchaseDate.toIso8601String(),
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
      'specialInstructions': specialInstructions,
      'status': status,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'documentCount': documentCount,
      'documents': documents?.map((doc) => doc.toJson()).toList(),
    };
  }

  // Helper methods
  int getDaysToMaturity() {
    return maturityDate.difference(DateTime.now()).inDays;
  }

  bool isMatured() {
    return DateTime.now().isAfter(maturityDate);
  }

  double getExpectedReturns() {
    return maturityAmount - principalAmount;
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
}

class FDDocument {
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

  FDDocument({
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

  factory FDDocument.fromJson(Map<String, dynamic> json) {
    return FDDocument(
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

  // Get file size in human-readable format
  String getFormattedFileSize() {
    final bytes = int.tryParse(fileSize) ?? 0;
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
}
