class StockModel {
  final String id;
  final String investmentId;
  final String stockSymbol;
  final String? stockName;
  final String? exchange;
  final String? isin;
  final String? brokerName;
  final String? brokerAccountNumber;
  final String? dematAccountNumber;
  final double numberOfShares;
  final double averagePurchasePrice;
  final double? currentPrice;
  final DateTime? lastUpdatedPrice;
  final double? previousClose;
  final double? dayChange;
  final double? dayChangePercent;
  final int? marketCap;
  final double? dividendYield;
  final double totalInvestment;
  final double? currentValue;
  final double? unrealizedGainLoss;
  final double? unrealizedGainLossPercent;
  final String? notes;
  final String investmentName;
  final double principalAmount;
  final DateTime purchaseDate;
  final String status;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final int? documentCount;
  final List<StockDocument>? documents;

  StockModel({
    required this.id,
    required this.investmentId,
    required this.stockSymbol,
    this.stockName,
    this.exchange,
    this.isin,
    this.brokerName,
    this.brokerAccountNumber,
    this.dematAccountNumber,
    required this.numberOfShares,
    required this.averagePurchasePrice,
    this.currentPrice,
    this.lastUpdatedPrice,
    this.previousClose,
    this.dayChange,
    this.dayChangePercent,
    this.marketCap,
    this.dividendYield,
    required this.totalInvestment,
    this.currentValue,
    this.unrealizedGainLoss,
    this.unrealizedGainLossPercent,
    this.notes,
    required this.investmentName,
    required this.principalAmount,
    required this.purchaseDate,
    required this.status,
    required this.createdAt,
    this.updatedAt,
    this.documentCount,
    this.documents,
  });

  factory StockModel.fromJson(Map<String, dynamic> json) {
    return StockModel(
      id: json['id']?.toString() ?? '',
      investmentId: json['investmentId']?.toString() ?? '',
      stockSymbol: json['stockSymbol']?.toString() ?? '',
      stockName: json['stockName']?.toString(),
      exchange: json['exchange']?.toString(),
      isin: json['isin']?.toString(),
      brokerName: json['brokerName']?.toString(),
      brokerAccountNumber: json['brokerAccountNumber']?.toString(),
      dematAccountNumber: json['dematAccountNumber']?.toString(),
      numberOfShares: (json['numberOfShares'] as num?)?.toDouble() ?? 0.0,
      averagePurchasePrice: (json['averagePurchasePrice'] as num?)?.toDouble() ?? 0.0,
      currentPrice: (json['currentPrice'] as num?)?.toDouble(),
      lastUpdatedPrice: json['lastUpdatedPrice'] != null
          ? DateTime.parse(json['lastUpdatedPrice'] as String)
          : null,
      previousClose: (json['previousClose'] as num?)?.toDouble(),
      dayChange: (json['dayChange'] as num?)?.toDouble(),
      dayChangePercent: (json['dayChangePercent'] as num?)?.toDouble(),
      marketCap: (json['marketCap'] as num?)?.toInt(),
      dividendYield: (json['dividendYield'] as num?)?.toDouble(),
      totalInvestment: (json['totalInvestment'] as num?)?.toDouble() ?? 0.0,
      currentValue: (json['currentValue'] as num?)?.toDouble(),
      unrealizedGainLoss: (json['unrealizedGainLoss'] as num?)?.toDouble(),
      unrealizedGainLossPercent: (json['unrealizedGainLossPercent'] as num?)?.toDouble(),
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
              .map((doc) => StockDocument.fromJson(doc as Map<String, dynamic>))
              .toList()
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'investmentId': investmentId,
      'stockSymbol': stockSymbol,
      'stockName': stockName,
      'exchange': exchange,
      'isin': isin,
      'brokerName': brokerName,
      'brokerAccountNumber': brokerAccountNumber,
      'dematAccountNumber': dematAccountNumber,
      'numberOfShares': numberOfShares,
      'averagePurchasePrice': averagePurchasePrice,
      'currentPrice': currentPrice,
      'lastUpdatedPrice': lastUpdatedPrice?.toIso8601String(),
      'previousClose': previousClose,
      'dayChange': dayChange,
      'dayChangePercent': dayChangePercent,
      'marketCap': marketCap,
      'dividendYield': dividendYield,
      'totalInvestment': totalInvestment,
      'currentValue': currentValue,
      'unrealizedGainLoss': unrealizedGainLoss,
      'unrealizedGainLossPercent': unrealizedGainLossPercent,
      'notes': notes,
      'investmentName': investmentName,
      'principalAmount': principalAmount,
      'purchaseDate': purchaseDate.toIso8601String(),
      'status': status,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
      'documentCount': documentCount,
      'documents': documents?.map((doc) => doc.toJson()).toList(),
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
    return stockName ?? stockSymbol;
  }
}

class StockDocument {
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

  StockDocument({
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

  factory StockDocument.fromJson(Map<String, dynamic> json) {
    return StockDocument(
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

