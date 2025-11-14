import 'document_model.dart';
import '../../feature/fd/domain/models/fd_model.dart';
import '../../feature/rd/domain/models/rd_model.dart';
import '../../feature/nsc/domain/models/nsc_model.dart';
import '../../feature/stock/domain/models/stock_model.dart';
import '../../feature/mutual_fund/domain/models/mutual_fund_model.dart';
import '../../feature/crypto/domain/models/crypto_model.dart';

extension FDDocumentExtension on FDDocument {
  DocumentModel toDocumentModel() {
    return DocumentModel(
      linkId: linkId,
      documentId: documentId,
      documentType: documentType,
      description: description,
      isPrimary: isPrimary,
      linkedAt: linkedAt,
      fileKey: fileKey,
      originalFilename: originalFilename,
      fileSize: fileSize,
      mimeType: mimeType,
      uploadedAt: uploadedAt,
      metadata: metadata,
      presignedUrl: presignedUrl,
      urlExpiresAt: urlExpiresAt,
      downloadEndpoint: downloadEndpoint,
      presignedUrlEndpoint: presignedUrlEndpoint,
      isImage: isImage,
      isPdf: isPdf,
      fileExtension: fileExtension,
    );
  }
}

extension RDDocumentExtension on RDDocument {
  DocumentModel toDocumentModel() {
    return DocumentModel(
      linkId: linkId,
      documentId: documentId,
      documentType: documentType,
      description: description,
      isPrimary: isPrimary,
      linkedAt: linkedAt,
      fileKey: fileKey,
      originalFilename: originalFilename,
      fileSize: fileSize,
      mimeType: mimeType,
      uploadedAt: uploadedAt,
      metadata: metadata,
      presignedUrl: presignedUrl,
      urlExpiresAt: urlExpiresAt,
      downloadEndpoint: downloadEndpoint,
      presignedUrlEndpoint: presignedUrlEndpoint,
      isImage: isImage,
      isPdf: isPdf,
      fileExtension: fileExtension,
    );
  }
}

extension FDDocumentListExtension on List<FDDocument> {
  List<DocumentModel> toDocumentModelList() {
    return map((doc) => doc.toDocumentModel()).toList();
  }
}

extension RDDocumentListExtension on List<RDDocument> {
  List<DocumentModel> toDocumentModelList() {
    return map((doc) => doc.toDocumentModel()).toList();
  }
}

extension NSCDocumentExtension on NSCDocument {
  DocumentModel toDocumentModel() {
    return DocumentModel(
      linkId: linkId,
      documentId: documentId,
      documentType: documentType,
      description: description,
      isPrimary: isPrimary,
      linkedAt: linkedAt,
      fileKey: fileKey,
      originalFilename: originalFilename,
      fileSize: fileSize,
      mimeType: mimeType,
      uploadedAt: uploadedAt,
      metadata: metadata,
      presignedUrl: presignedUrl,
      urlExpiresAt: urlExpiresAt,
      downloadEndpoint: downloadEndpoint,
      presignedUrlEndpoint: presignedUrlEndpoint,
      isImage: isImage,
      isPdf: isPdf,
      fileExtension: fileExtension,
    );
  }
}

extension NSCDocumentListExtension on List<NSCDocument> {
  List<DocumentModel> toDocumentModelList() {
    return map((doc) => doc.toDocumentModel()).toList();
  }
}

extension StockDocumentExtension on StockDocument {
  DocumentModel toDocumentModel() {
    return DocumentModel(
      linkId: linkId,
      documentId: documentId,
      documentType: documentType,
      description: description ?? '',
      isPrimary: isPrimary,
      linkedAt: linkedAt,
      fileKey: fileKey,
      originalFilename: originalFilename,
      fileSize: fileSize,
      mimeType: mimeType,
      uploadedAt: uploadedAt,
      metadata: metadata,
      presignedUrl: presignedUrl,
      urlExpiresAt: urlExpiresAt,
      downloadEndpoint: downloadEndpoint,
      presignedUrlEndpoint: presignedUrlEndpoint,
      isImage: isImage,
      isPdf: isPdf,
      fileExtension: fileExtension,
    );
  }
}

extension StockDocumentListExtension on List<StockDocument> {
  List<DocumentModel> toDocumentModelList() {
    return map((doc) => doc.toDocumentModel()).toList();
  }
}

extension MutualFundDocumentExtension on MutualFundDocument {
  DocumentModel toDocumentModel() {
    return DocumentModel(
      linkId: linkId,
      documentId: documentId,
      documentType: documentType,
      description: description ?? '',
      isPrimary: isPrimary,
      linkedAt: linkedAt,
      fileKey: fileKey,
      originalFilename: originalFilename,
      fileSize: fileSize,
      mimeType: mimeType,
      uploadedAt: uploadedAt,
      metadata: metadata,
      presignedUrl: presignedUrl,
      urlExpiresAt: urlExpiresAt,
      downloadEndpoint: downloadEndpoint,
      presignedUrlEndpoint: presignedUrlEndpoint,
      isImage: isImage,
      isPdf: isPdf,
      fileExtension: fileExtension,
    );
  }
}

extension MutualFundDocumentListExtension on List<MutualFundDocument> {
  List<DocumentModel> toDocumentModelList() {
    return map((doc) => doc.toDocumentModel()).toList();
  }
}

extension CryptoDocumentExtension on CryptoDocument {
  DocumentModel toDocumentModel() {
    return DocumentModel(
      linkId: linkId,
      documentId: documentId,
      documentType: documentType,
      description: description ?? '',
      isPrimary: isPrimary,
      linkedAt: linkedAt,
      fileKey: fileKey,
      originalFilename: originalFilename,
      fileSize: fileSize,
      mimeType: mimeType,
      uploadedAt: uploadedAt,
      metadata: metadata,
      presignedUrl: presignedUrl,
      urlExpiresAt: urlExpiresAt,
      downloadEndpoint: downloadEndpoint,
      presignedUrlEndpoint: presignedUrlEndpoint,
      isImage: isImage,
      isPdf: isPdf,
      fileExtension: fileExtension,
    );
  }
}

extension CryptoDocumentListExtension on List<CryptoDocument> {
  List<DocumentModel> toDocumentModelList() {
    return map((doc) => doc.toDocumentModel()).toList();
  }
}
