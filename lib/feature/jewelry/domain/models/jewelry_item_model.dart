/// Jewelry Item Models
/// Represents jewelry items stored in the database

class JewelryItem {
  final String id;
  final String userId;
  final String name;
  final String? description;
  final String? jewelryType; // necklace, ring, earring, etc.
  final String metalType; // 'gold' or 'silver'
  final String purity; // e.g., '24k', '22k', '92.5'
  final double weightGrams;
  final double wastagePercent;
  final String makingChargesType; // 'flat' or 'per_gram'
  final double makingChargesAmount;
  final double additionalStonesValue;
  final double taxPercent;
  final double? currentMetalPricePerGram;
  final double? currentValuation;
  final DateTime? lastValuationCalculatedAt;
  final DateTime? purchaseDate;
  final double? purchasePrice;
  final String? purchaseLocation;
  final String? notes;
  final List<String> tags;
  final DateTime createdAt;
  final DateTime updatedAt;

  JewelryItem({
    required this.id,
    required this.userId,
    required this.name,
    this.description,
    this.jewelryType,
    required this.metalType,
    required this.purity,
    required this.weightGrams,
    this.wastagePercent = 0.0,
    this.makingChargesType = 'flat',
    this.makingChargesAmount = 0.0,
    this.additionalStonesValue = 0.0,
    this.taxPercent = 0.0,
    this.currentMetalPricePerGram,
    this.currentValuation,
    this.lastValuationCalculatedAt,
    this.purchaseDate,
    this.purchasePrice,
    this.purchaseLocation,
    this.notes,
    this.tags = const [],
    required this.createdAt,
    required this.updatedAt,
  });

  factory JewelryItem.fromJson(Map<String, dynamic> json) {
    return JewelryItem(
      id: json['id']?.toString() ?? '',
      userId: json['userId']?.toString() ?? json['user_id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      description: json['description']?.toString(),
      jewelryType: json['jewelryType']?.toString() ?? json['jewelry_type']?.toString(),
      metalType: json['metalType']?.toString() ?? json['metal_type']?.toString() ?? '',
      purity: json['purity']?.toString() ?? '',
      weightGrams: (json['weightGrams'] as num?)?.toDouble() ?? 
                   (json['weight_grams'] as num?)?.toDouble() ?? 0.0,
      wastagePercent: (json['wastagePercent'] as num?)?.toDouble() ?? 
                      (json['wastage_percent'] as num?)?.toDouble() ?? 0.0,
      makingChargesType: json['makingChargesType']?.toString() ?? 
                         json['making_charges_type']?.toString() ?? 'flat',
      makingChargesAmount: (json['makingChargesAmount'] as num?)?.toDouble() ?? 
                          (json['making_charges_amount'] as num?)?.toDouble() ?? 0.0,
      additionalStonesValue: (json['additionalStonesValue'] as num?)?.toDouble() ?? 
                             (json['additional_stones_value'] as num?)?.toDouble() ?? 0.0,
      taxPercent: (json['taxPercent'] as num?)?.toDouble() ?? 
                  (json['tax_percent'] as num?)?.toDouble() ?? 0.0,
      currentMetalPricePerGram: (json['currentMetalPricePerGram'] as num?)?.toDouble() ?? 
                                 (json['current_metal_price_per_gram'] as num?)?.toDouble(),
      currentValuation: (json['currentValuation'] as num?)?.toDouble() ?? 
                        (json['current_valuation'] as num?)?.toDouble(),
      lastValuationCalculatedAt: json['lastValuationCalculatedAt'] != null
          ? DateTime.parse(json['lastValuationCalculatedAt'] as String)
          : json['last_valuation_calculated_at'] != null
              ? DateTime.parse(json['last_valuation_calculated_at'] as String)
              : null,
      purchaseDate: json['purchaseDate'] != null
          ? DateTime.parse(json['purchaseDate'] as String)
          : json['purchase_date'] != null
              ? DateTime.parse(json['purchase_date'] as String)
              : null,
      purchasePrice: (json['purchasePrice'] as num?)?.toDouble() ?? 
                     (json['purchase_price'] as num?)?.toDouble(),
      purchaseLocation: json['purchaseLocation']?.toString() ?? 
                        json['purchase_location']?.toString(),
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
      'name': name,
      'description': description,
      'jewelryType': jewelryType,
      'metalType': metalType,
      'purity': purity,
      'weightGrams': weightGrams,
      'wastagePercent': wastagePercent,
      'makingChargesType': makingChargesType,
      'makingChargesAmount': makingChargesAmount,
      'additionalStonesValue': additionalStonesValue,
      'taxPercent': taxPercent,
      'purchaseDate': purchaseDate?.toIso8601String(),
      'purchasePrice': purchasePrice,
      'purchaseLocation': purchaseLocation,
      'notes': notes,
      'tags': tags,
    };
  }

  JewelryItem copyWith({
    String? id,
    String? userId,
    String? name,
    String? description,
    String? jewelryType,
    String? metalType,
    String? purity,
    double? weightGrams,
    double? wastagePercent,
    String? makingChargesType,
    double? makingChargesAmount,
    double? additionalStonesValue,
    double? taxPercent,
    double? currentMetalPricePerGram,
    double? currentValuation,
    DateTime? lastValuationCalculatedAt,
    DateTime? purchaseDate,
    double? purchasePrice,
    String? purchaseLocation,
    String? notes,
    List<String>? tags,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return JewelryItem(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      description: description ?? this.description,
      jewelryType: jewelryType ?? this.jewelryType,
      metalType: metalType ?? this.metalType,
      purity: purity ?? this.purity,
      weightGrams: weightGrams ?? this.weightGrams,
      wastagePercent: wastagePercent ?? this.wastagePercent,
      makingChargesType: makingChargesType ?? this.makingChargesType,
      makingChargesAmount: makingChargesAmount ?? this.makingChargesAmount,
      additionalStonesValue: additionalStonesValue ?? this.additionalStonesValue,
      taxPercent: taxPercent ?? this.taxPercent,
      currentMetalPricePerGram: currentMetalPricePerGram ?? this.currentMetalPricePerGram,
      currentValuation: currentValuation ?? this.currentValuation,
      lastValuationCalculatedAt: lastValuationCalculatedAt ?? this.lastValuationCalculatedAt,
      purchaseDate: purchaseDate ?? this.purchaseDate,
      purchasePrice: purchasePrice ?? this.purchasePrice,
      purchaseLocation: purchaseLocation ?? this.purchaseLocation,
      notes: notes ?? this.notes,
      tags: tags ?? this.tags,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class JewelryDocument {
  final String linkId;
  final String documentId;
  final String documentType;
  final String? description;
  final bool isPrimary;
  final DateTime linkedAt;
  final String fileKey;
  final String originalFilename;
  final int fileSize;
  final String mimeType;
  final DateTime uploadedAt;

  JewelryDocument({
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
  });

  factory JewelryDocument.fromJson(Map<String, dynamic> json) {
    return JewelryDocument(
      linkId: json['linkId']?.toString() ?? json['link_id']?.toString() ?? '',
      documentId: json['documentId']?.toString() ?? json['document_id']?.toString() ?? '',
      documentType: json['documentType']?.toString() ?? json['document_type']?.toString() ?? '',
      description: json['description']?.toString(),
      isPrimary: json['isPrimary'] as bool? ?? json['is_primary'] as bool? ?? false,
      linkedAt: json['linkedAt'] != null
          ? DateTime.parse(json['linkedAt'] as String)
          : DateTime.parse(json['linked_at'] as String),
      fileKey: json['fileKey']?.toString() ?? json['file_key']?.toString() ?? '',
      originalFilename: json['originalFilename']?.toString() ?? 
                         json['original_filename']?.toString() ?? '',
      fileSize: (json['fileSize'] as num?)?.toInt() ?? 
                (json['file_size'] as num?)?.toInt() ?? 0,
      mimeType: json['mimeType']?.toString() ?? json['mime_type']?.toString() ?? '',
      uploadedAt: json['uploadedAt'] != null
          ? DateTime.parse(json['uploadedAt'] as String)
          : DateTime.parse(json['uploaded_at'] as String),
    );
  }
}

class JewelrySummary {
  final int totalItems;
  final double totalWeightGrams;
  final double totalCurrentValuation;
  final Map<String, JewelrySummaryByMetal> byMetalType;

  JewelrySummary({
    required this.totalItems,
    required this.totalWeightGrams,
    required this.totalCurrentValuation,
    required this.byMetalType,
  });

  factory JewelrySummary.fromJson(Map<String, dynamic> json) {
    final byMetalType = <String, JewelrySummaryByMetal>{};
    if (json['byMetalType'] != null) {
      (json['byMetalType'] as Map<String, dynamic>).forEach((key, value) {
        byMetalType[key] = JewelrySummaryByMetal.fromJson(value as Map<String, dynamic>);
      });
    }

    return JewelrySummary(
      totalItems: (json['totalItems'] as num?)?.toInt() ?? 
                  (json['total_items'] as num?)?.toInt() ?? 0,
      totalWeightGrams: (json['totalWeightGrams'] as num?)?.toDouble() ?? 
                        (json['total_weight_grams'] as num?)?.toDouble() ?? 0.0,
      totalCurrentValuation: (json['totalCurrentValuation'] as num?)?.toDouble() ?? 
                             (json['total_current_valuation'] as num?)?.toDouble() ?? 0.0,
      byMetalType: byMetalType,
    );
  }
}

class JewelrySummaryByMetal {
  final int totalItems;
  final double totalWeightGrams;
  final double totalCurrentValuation;

  JewelrySummaryByMetal({
    required this.totalItems,
    required this.totalWeightGrams,
    required this.totalCurrentValuation,
  });

  factory JewelrySummaryByMetal.fromJson(Map<String, dynamic> json) {
    return JewelrySummaryByMetal(
      totalItems: (json['totalItems'] as num?)?.toInt() ?? 
                  (json['total_items'] as num?)?.toInt() ?? 0,
      totalWeightGrams: (json['totalWeightGrams'] as num?)?.toDouble() ?? 
                        (json['total_weight_grams'] as num?)?.toDouble() ?? 0.0,
      totalCurrentValuation: (json['totalCurrentValuation'] as num?)?.toDouble() ?? 
                             (json['total_current_valuation'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

