import 'dart:convert';

class DonationModel {
  final String id;
  final String? investmentId;
  final String donationName;
  final String donationType; // 'religious', 'charity', 'ngo', 'other'
  final String? recipientName;
  final String? recipientAddress;
  final double donationAmount;
  final DateTime donationDate;
  final String? paymentMethod;
  final String? paymentReference;
  final bool isTaxDeductible;
  final String? taxDeductionSection;
  final String? receiptNumber;
  final DateTime? receiptDate;
  final List<String>? coversMonths;
  final String? notes;
  final List<String>? tags;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int? documentCount;
  final List<DonationDocument>? documents;

  DonationModel({
    required this.id,
    this.investmentId,
    required this.donationName,
    required this.donationType,
    this.recipientName,
    this.recipientAddress,
    required this.donationAmount,
    required this.donationDate,
    this.paymentMethod,
    this.paymentReference,
    required this.isTaxDeductible,
    this.taxDeductionSection,
    this.receiptNumber,
    this.receiptDate,
    this.coversMonths,
    this.notes,
    this.tags,
    required this.createdAt,
    required this.updatedAt,
    this.documentCount,
    this.documents,
  });

  factory DonationModel.fromJson(Map<String, dynamic> json) {
    // Helper function to safely parse numeric values (handles both String and num)
    double _parseDouble(dynamic value) {
      if (value == null) return 0.0;
      if (value is num) return value.toDouble();
      if (value is String) return double.tryParse(value) ?? 0.0;
      return 0.0;
    }

    int _parseInt(dynamic value) {
      if (value == null) return 0;
      if (value is num) return value.toInt();
      if (value is String) return int.tryParse(value) ?? 0;
      return 0;
    }

    return DonationModel(
      id: json['id']?.toString() ?? '',
      investmentId: json['investmentId']?.toString(),
      donationName: json['donationName']?.toString() ?? json['donation_name']?.toString() ?? '',
      donationType: json['donationType']?.toString() ?? json['donation_type']?.toString() ?? 'religious',
      recipientName: json['recipientName']?.toString() ?? json['recipient_name']?.toString(),
      recipientAddress: json['recipientAddress']?.toString() ?? json['recipient_address']?.toString(),
      donationAmount: _parseDouble(json['donationAmount'] ?? json['donation_amount']),
      donationDate: json['donationDate'] != null 
          ? DateTime.parse(json['donationDate'] as String)
          : json['donation_date'] != null
              ? DateTime.parse(json['donation_date'] as String)
              : DateTime.now(),
      paymentMethod: json['paymentMethod']?.toString() ?? json['payment_method']?.toString(),
      paymentReference: json['paymentReference']?.toString() ?? json['payment_reference']?.toString(),
      isTaxDeductible: json['isTaxDeductible'] == true || json['is_tax_deductible'] == true,
      taxDeductionSection: json['taxDeductionSection']?.toString() ?? json['tax_deduction_section']?.toString(),
      receiptNumber: json['receiptNumber']?.toString() ?? json['receipt_number']?.toString(),
      receiptDate: json['receiptDate'] != null
          ? DateTime.parse(json['receiptDate'] as String)
          : json['receipt_date'] != null
              ? DateTime.tryParse(json['receipt_date'] as String)
              : null,
      coversMonths: json['coversMonths'] != null
          ? (json['coversMonths'] is List
              ? (json['coversMonths'] as List).map((e) => e.toString()).toList()
              : null)
          : json['covers_months'] != null
              ? (json['covers_months'] is String
                  ? List<String>.from(jsonDecode(json['covers_months']))
                  : (json['covers_months'] is List
                      ? (json['covers_months'] as List).map((e) => e.toString()).toList()
                      : null))
              : null,
      notes: json['notes']?.toString(),
      tags: json['tags'] != null
          ? (json['tags'] is List
              ? (json['tags'] as List).map((e) => e.toString()).toList()
              : null)
          : null,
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
      documentCount: _parseInt(json['documentCount'] ?? json['document_count']) != 0
          ? _parseInt(json['documentCount'] ?? json['document_count'])
          : null,
      documents: json['documents'] != null
          ? (json['documents'] as List)
              .map((doc) => DonationDocument.fromJson(doc as Map<String, dynamic>))
              .toList()
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'donationName': donationName,
      'donationType': donationType,
      'recipientName': recipientName,
      'recipientAddress': recipientAddress,
      'donationAmount': donationAmount,
      'donationDate': donationDate.toIso8601String().split('T')[0],
      'paymentMethod': paymentMethod,
      'paymentReference': paymentReference,
      'isTaxDeductible': isTaxDeductible,
      'taxDeductionSection': taxDeductionSection,
      'receiptNumber': receiptNumber,
      'receiptDate': receiptDate?.toIso8601String().split('T')[0],
      'coversMonths': coversMonths,
      'notes': notes,
      'tags': tags,
    };
  }
}

class DonationDocument {
  final String linkId;
  final String documentId;
  final String? documentType;
  final String? description;
  final bool isPrimary;
  final DateTime linkedAt;
  final String fileKey;
  final String originalFilename;
  final int fileSize;
  final String mimeType;
  final DateTime uploadedAt;

  DonationDocument({
    required this.linkId,
    required this.documentId,
    this.documentType,
    this.description,
    required this.isPrimary,
    required this.linkedAt,
    required this.fileKey,
    required this.originalFilename,
    required this.fileSize,
    required this.mimeType,
    required this.uploadedAt,
  });

  factory DonationDocument.fromJson(Map<String, dynamic> json) {
    // Helper function to safely parse numeric values (handles both String and num)
    int _parseInt(dynamic value) {
      if (value == null) return 0;
      if (value is num) return value.toInt();
      if (value is String) return int.tryParse(value) ?? 0;
      return 0;
    }

    return DonationDocument(
      linkId: json['linkId']?.toString() ?? json['link_id']?.toString() ?? '',
      documentId: json['documentId']?.toString() ?? json['document_id']?.toString() ?? '',
      documentType: json['documentType']?.toString() ?? json['document_type']?.toString(),
      description: json['description']?.toString(),
      isPrimary: json['isPrimary'] == true || json['is_primary'] == true,
      linkedAt: json['linkedAt'] != null
          ? DateTime.parse(json['linkedAt'] as String)
          : json['linked_at'] != null
              ? DateTime.parse(json['linked_at'] as String)
              : DateTime.now(),
      fileKey: json['fileKey']?.toString() ?? json['file_key']?.toString() ?? '',
      originalFilename: json['originalFilename']?.toString() ?? json['original_filename']?.toString() ?? '',
      fileSize: _parseInt(json['fileSize'] ?? json['file_size']),
      mimeType: json['mimeType']?.toString() ?? json['mime_type']?.toString() ?? '',
      uploadedAt: json['uploadedAt'] != null
          ? DateTime.parse(json['uploadedAt'] as String)
          : json['uploaded_at'] != null
              ? DateTime.parse(json['uploaded_at'] as String)
              : DateTime.now(),
    );
  }
}

