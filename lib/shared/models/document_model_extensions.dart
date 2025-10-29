import 'document_model.dart';
import '../../feature/fd/domain/models/fd_model.dart';
import '../../feature/rd/domain/models/rd_model.dart';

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
