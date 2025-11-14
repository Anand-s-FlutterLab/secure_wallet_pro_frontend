class NSCModel {
  final String id;
  final String investmentId;
  final String certificateNumber;
  final String investmentName;
  final String postOfficeName;
  final String? postOfficeCode;
  final String? postOfficeAddress;
  final String? district;
  final String? state;
  final String? pinCode;
  final double principalAmount;
  final double interestRate;
  final int tenureYears;
  final DateTime purchaseDate;
  final DateTime maturityDate;
  final double maturityAmount;
  final double calculatedMaturityAmount;
  final String? nomineeName;
  final String? nomineeRelationship;
  final double nomineeSharePercentage;
  final bool prematureWithdrawalAllowed;
  final String? specialInstructions;
  final String status;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int? documentCount;
  final List<NSCDocument>? documents;

  NSCModel({
    required this.id,
    required this.investmentId,
    required this.certificateNumber,
    required this.investmentName,
    required this.postOfficeName,
    this.postOfficeCode,
    this.postOfficeAddress,
    this.district,
    this.state,
    this.pinCode,
    required this.principalAmount,
    required this.interestRate,
    required this.tenureYears,
    required this.purchaseDate,
    required this.maturityDate,
    required this.maturityAmount,
    required this.calculatedMaturityAmount,
    this.nomineeName,
    this.nomineeRelationship,
    required this.nomineeSharePercentage,
    required this.prematureWithdrawalAllowed,
    this.specialInstructions,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    this.documentCount,
    this.documents,
  });

  factory NSCModel.fromJson(Map<String, dynamic> json) {
    return NSCModel(
      id: json['id']?.toString() ?? '',
      investmentId: json['investmentId']?.toString() ?? '',
      certificateNumber: json['certificateNumber']?.toString() ?? '',
      investmentName: json['investmentName']?.toString() ?? '',
      postOfficeName: json['postOfficeName']?.toString() ?? '',
      postOfficeCode: json['postOfficeCode']?.toString(),
      postOfficeAddress: json['postOfficeAddress']?.toString(),
      district: json['district']?.toString(),
      state: json['state']?.toString(),
      pinCode: json['pinCode']?.toString(),
      principalAmount: (json['principalAmount'] as num?)?.toDouble() ?? 0.0,
      interestRate: (json['interestRate'] as num?)?.toDouble() ?? 0.0,
      tenureYears: (json['tenureYears'] as num?)?.toInt() ?? 5,
      purchaseDate: json['purchaseDate'] != null 
          ? DateTime.parse(json['purchaseDate'] as String)
          : DateTime.now(),
      maturityDate: json['maturityDate'] != null
          ? DateTime.parse(json['maturityDate'] as String)
          : DateTime.now(),
      maturityAmount: (json['maturityAmount'] as num?)?.toDouble() ?? 0.0,
      calculatedMaturityAmount: (json['calculatedMaturityAmount'] as num?)?.toDouble() ?? 0.0,
      nomineeName: json['nomineeName']?.toString(),
      nomineeRelationship: json['nomineeRelationship']?.toString(),
      nomineeSharePercentage: (json['nomineeSharePercentage'] as num?)?.toDouble() ?? 100.0,
      prematureWithdrawalAllowed: json['prematureWithdrawalAllowed'] == true,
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
              .map((doc) => NSCDocument.fromJson(doc as Map<String, dynamic>))
              .toList()
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'investmentId': investmentId,
      'certificateNumber': certificateNumber,
      'investmentName': investmentName,
      'postOfficeName': postOfficeName,
      'postOfficeCode': postOfficeCode,
      'postOfficeAddress': postOfficeAddress,
      'district': district,
      'state': state,
      'pinCode': pinCode,
      'principalAmount': principalAmount,
      'interestRate': interestRate,
      'tenureYears': tenureYears,
      'purchaseDate': purchaseDate.toIso8601String(),
      'maturityDate': maturityDate.toIso8601String(),
      'maturityAmount': maturityAmount,
      'calculatedMaturityAmount': calculatedMaturityAmount,
      'nomineeName': nomineeName,
      'nomineeRelationship': nomineeRelationship,
      'nomineeSharePercentage': nomineeSharePercentage,
      'prematureWithdrawalAllowed': prematureWithdrawalAllowed,
      'specialInstructions': specialInstructions,
      'status': status,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'documentCount': documentCount,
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

class NSCDocument {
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

  NSCDocument({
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

  factory NSCDocument.fromJson(Map<String, dynamic> json) {
    return NSCDocument(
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


