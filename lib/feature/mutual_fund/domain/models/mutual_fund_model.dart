class MutualFundModel {
  final String id;
  final String investmentId;
  final String fundName;
  final String? fundCode;
  final String? isin;
  final String? amfiCode;
  final String? amcName;
  final String? amcCode;
  final String? fundType;
  final String? fundCategory;
  final String? brokerName;
  final String? distributorName;
  final String? folioNumber;
  final String? brokerAccountNumber;
  final double numberOfUnits;
  final double averagePurchaseNav;
  final double? currentNav;
  final DateTime? lastUpdatedNav;
  final double? previousNav;
  final double? navChange;
  final double? navChangePercent;
  final double totalInvestment;
  final double? currentValue;
  final double? unrealizedGainLoss;
  final double? unrealizedGainLossPercent;
  final bool isSip;
  final double? sipAmount;
  final String? sipFrequency;
  final DateTime? sipStartDate;
  final DateTime? sipEndDate;
  final String? dividendOption;
  final double? lastDividendAmount;
  final DateTime? lastDividendDate;
  final String? notes;
  final String investmentName;
  final double principalAmount;
  final DateTime purchaseDate;
  final String status;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final int? documentCount;
  final List<MutualFundDocument>? documents;
  final List<SipEntry>? sipEntries;

  MutualFundModel({
    required this.id,
    required this.investmentId,
    required this.fundName,
    this.fundCode,
    this.isin,
    this.amfiCode,
    this.amcName,
    this.amcCode,
    this.fundType,
    this.fundCategory,
    this.brokerName,
    this.distributorName,
    this.folioNumber,
    this.brokerAccountNumber,
    required this.numberOfUnits,
    required this.averagePurchaseNav,
    this.currentNav,
    this.lastUpdatedNav,
    this.previousNav,
    this.navChange,
    this.navChangePercent,
    required this.totalInvestment,
    this.currentValue,
    this.unrealizedGainLoss,
    this.unrealizedGainLossPercent,
    required this.isSip,
    this.sipAmount,
    this.sipFrequency,
    this.sipStartDate,
    this.sipEndDate,
    this.dividendOption,
    this.lastDividendAmount,
    this.lastDividendDate,
    this.notes,
    required this.investmentName,
    required this.principalAmount,
    required this.purchaseDate,
    required this.status,
    required this.createdAt,
    this.updatedAt,
    this.documentCount,
    this.documents,
    this.sipEntries,
  });

  factory MutualFundModel.fromJson(Map<String, dynamic> json) {
    return MutualFundModel(
      id: json['id']?.toString() ?? '',
      investmentId: json['investmentId']?.toString() ?? '',
      fundName: json['fundName']?.toString() ?? '',
      fundCode: json['fundCode']?.toString(),
      isin: json['isin']?.toString(),
      amfiCode: json['amfiCode']?.toString(),
      amcName: json['amcName']?.toString(),
      amcCode: json['amcCode']?.toString(),
      fundType: json['fundType']?.toString(),
      fundCategory: json['fundCategory']?.toString(),
      brokerName: json['brokerName']?.toString(),
      distributorName: json['distributorName']?.toString(),
      folioNumber: json['folioNumber']?.toString(),
      brokerAccountNumber: json['brokerAccountNumber']?.toString(),
      numberOfUnits: (json['numberOfUnits'] as num?)?.toDouble() ?? 0.0,
      averagePurchaseNav: (json['averagePurchaseNav'] as num?)?.toDouble() ?? 0.0,
      currentNav: (json['currentNav'] as num?)?.toDouble(),
      lastUpdatedNav: json['lastUpdatedNav'] != null
          ? DateTime.parse(json['lastUpdatedNav'] as String)
          : null,
      previousNav: (json['previousNav'] as num?)?.toDouble(),
      navChange: (json['navChange'] as num?)?.toDouble(),
      navChangePercent: (json['navChangePercent'] as num?)?.toDouble(),
      totalInvestment: (json['totalInvestment'] as num?)?.toDouble() ?? 0.0,
      currentValue: (json['currentValue'] as num?)?.toDouble(),
      unrealizedGainLoss: (json['unrealizedGainLoss'] as num?)?.toDouble(),
      unrealizedGainLossPercent: (json['unrealizedGainLossPercent'] as num?)?.toDouble(),
      isSip: json['isSip'] == true,
      sipAmount: (json['sipAmount'] as num?)?.toDouble(),
      sipFrequency: json['sipFrequency']?.toString(),
      sipStartDate: json['sipStartDate'] != null
          ? DateTime.parse(json['sipStartDate'] as String)
          : null,
      sipEndDate: json['sipEndDate'] != null
          ? DateTime.parse(json['sipEndDate'] as String)
          : null,
      dividendOption: json['dividendOption']?.toString(),
      lastDividendAmount: (json['lastDividendAmount'] as num?)?.toDouble(),
      lastDividendDate: json['lastDividendDate'] != null
          ? DateTime.parse(json['lastDividendDate'] as String)
          : null,
      notes: json['notes']?.toString(),
      investmentName: json['investmentName']?.toString() ?? '',
      principalAmount: (json['principalAmount'] as num?)?.toDouble() ?? 0.0,
      purchaseDate: json['purchaseDate'] != null
          ? DateTime.parse(json['purchaseDate'] as String)
          : DateTime.now(),
      status: json['status']?.toString() ?? 'active',
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : DateTime.now(),
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'] as String)
          : null,
      documentCount: (json['documentCount'] as num?)?.toInt(),
      documents: json['documents'] != null
          ? (json['documents'] as List)
              .map((doc) => MutualFundDocument.fromJson(doc as Map<String, dynamic>))
              .toList()
          : null,
      sipEntries: json['sipEntries'] != null
          ? (json['sipEntries'] as List)
              .map((entry) => SipEntry.fromJson(entry as Map<String, dynamic>))
              .toList()
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'investmentId': investmentId,
      'fundName': fundName,
      'fundCode': fundCode,
      'isin': isin,
      'amfiCode': amfiCode,
      'amcName': amcName,
      'amcCode': amcCode,
      'fundType': fundType,
      'fundCategory': fundCategory,
      'brokerName': brokerName,
      'distributorName': distributorName,
      'folioNumber': folioNumber,
      'brokerAccountNumber': brokerAccountNumber,
      'numberOfUnits': numberOfUnits,
      'averagePurchaseNav': averagePurchaseNav,
      'currentNav': currentNav,
      'lastUpdatedNav': lastUpdatedNav?.toIso8601String(),
      'previousNav': previousNav,
      'navChange': navChange,
      'navChangePercent': navChangePercent,
      'totalInvestment': totalInvestment,
      'currentValue': currentValue,
      'unrealizedGainLoss': unrealizedGainLoss,
      'unrealizedGainLossPercent': unrealizedGainLossPercent,
      'isSip': isSip,
      'sipAmount': sipAmount,
      'sipFrequency': sipFrequency,
      'sipStartDate': sipStartDate?.toIso8601String(),
      'sipEndDate': sipEndDate?.toIso8601String(),
      'dividendOption': dividendOption,
      'lastDividendAmount': lastDividendAmount,
      'lastDividendDate': lastDividendDate?.toIso8601String(),
      'notes': notes,
      'investmentName': investmentName,
      'principalAmount': principalAmount,
      'purchaseDate': purchaseDate.toIso8601String(),
      'status': status,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
      'documentCount': documentCount,
      'documents': documents?.map((doc) => doc.toJson()).toList(),
      'sipEntries': sipEntries?.map((entry) => entry.toJson()).toList(),
    };
  }

  bool isGain() {
    return (unrealizedGainLoss ?? 0) > 0;
  }

  bool isLoss() {
    return (unrealizedGainLoss ?? 0) < 0;
  }

  String getStatusColor() {
    switch (status.toLowerCase()) {
      case 'active':
        return 'green';
      case 'closed':
        return 'grey';
      default:
        return 'orange';
    }
  }

  String getDisplayName() {
    return investmentName.isNotEmpty ? investmentName : fundName;
  }
}

class MutualFundDocument {
  final String linkId;
  final String documentId;
  final String documentType;
  final String? description;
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

  MutualFundDocument({
    required this.linkId,
    required this.documentId,
    required this.documentType,
    this.description,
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

  factory MutualFundDocument.fromJson(Map<String, dynamic> json) {
    return MutualFundDocument(
      linkId: json['linkId']?.toString() ?? '',
      documentId: json['documentId']?.toString() ?? '',
      documentType: json['documentType']?.toString() ?? '',
      description: json['description']?.toString(),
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

class SipEntry {
  final String id;
  final DateTime sipDate;
  final double sipAmount;
  final double nav;
  final double units;
  final double investmentValue;
  final String? notes;
  final DateTime createdAt;
  final DateTime? updatedAt;

  SipEntry({
    required this.id,
    required this.sipDate,
    required this.sipAmount,
    required this.nav,
    required this.units,
    required this.investmentValue,
    this.notes,
    required this.createdAt,
    this.updatedAt,
  });

  factory SipEntry.fromJson(Map<String, dynamic> json) {
    return SipEntry(
      id: json['id']?.toString() ?? '',
      sipDate: json['sipDate'] != null
          ? DateTime.parse(json['sipDate'] as String)
          : DateTime.now(),
      sipAmount: (json['sipAmount'] as num?)?.toDouble() ?? 0.0,
      nav: (json['nav'] as num?)?.toDouble() ?? 0.0,
      units: (json['units'] as num?)?.toDouble() ?? 0.0,
      investmentValue: (json['investmentValue'] as num?)?.toDouble() ?? 0.0,
      notes: json['notes']?.toString(),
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
      'sipDate': sipDate.toIso8601String(),
      'sipAmount': sipAmount,
      'nav': nav,
      'units': units,
      'investmentValue': investmentValue,
      'notes': notes,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }
}

