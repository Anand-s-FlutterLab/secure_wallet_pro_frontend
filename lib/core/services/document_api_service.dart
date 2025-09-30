import 'package:dio/dio.dart';
import '../network/dio_client.dart';
import '../constants/api_endpoints.dart';

/// Service for handling document download and presigned URL operations
class DocumentApiService {
  static final DocumentApiService _instance = DocumentApiService._internal();
  factory DocumentApiService() => _instance;
  
  DocumentApiService._internal();

  final Dio _dio = ApiClient().dio;

  /// Download a document by its ID
  /// Returns the file bytes that can be saved or displayed
  /// Optional [onProgress] callback receives download progress (0.0 to 1.0)
  Future<List<int>> downloadDocument(
    String documentId, {
    void Function(double progress)? onProgress,
  }) async {
    try {
      final response = await _dio.get(
        ApiEndpoints.fileDownload(documentId),
        options: Options(
          responseType: ResponseType.bytes,
          followRedirects: true,
          validateStatus: (status) => status! < 500,
        ),
        onReceiveProgress: (received, total) {
          if (total != -1 && onProgress != null) {
            final progress = received / total;
            onProgress(progress);
          }
        },
      );

      if (response.statusCode == 200) {
        return response.data as List<int>;
      } else {
        throw Exception('Failed to download document: ${response.statusCode}');
      }
    } on DioException catch (e) {
      if (e.response != null) {
        throw Exception('Failed to download: ${e.response?.statusMessage}');
      } else {
        throw Exception('Network error: ${e.message}');
      }
    } catch (e) {
      throw Exception('Unexpected error: $e');
    }
  }

  /// Get a fresh presigned URL for a document
  /// Returns the presigned URL and its expiration time
  Future<Map<String, dynamic>> getPresignedUrl(String documentId) async {
    try {
      final response = await _dio.get(
        ApiEndpoints.filePresignedUrl(documentId),
      );

      if (response.statusCode == 200 && response.data['success'] == true) {
        return response.data['data'] as Map<String, dynamic>;
      } else {
        throw Exception('Failed to get presigned URL');
      }
    } on DioException catch (e) {
      if (e.response != null) {
        throw Exception('Failed to get URL: ${e.response?.data['message'] ?? e.response?.statusMessage}');
      } else {
        throw Exception('Network error: ${e.message}');
      }
    } catch (e) {
      throw Exception('Unexpected error: $e');
    }
  }

  /// Check if a presigned URL is still valid
  bool isUrlValid(DateTime? expiresAt) {
    if (expiresAt == null) return false;
    return DateTime.now().isBefore(expiresAt);
  }
}
