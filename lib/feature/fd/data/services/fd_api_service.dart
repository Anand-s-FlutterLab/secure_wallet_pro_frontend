import 'package:dio/dio.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/services/analytics_service.dart';
import '../../../../core/services/crashlytics_service.dart';
import '../../domain/models/fd_model.dart';
import '../../domain/models/fd_summary_model.dart';

class FDApiService {
  final Dio _dio = ApiClient().dio;
  final AnalyticsService _analytics = AnalyticsService();
  final CrashlyticsService _crashlytics = CrashlyticsService();

  /// Get FD Summary
  Future<FDSummaryModel> getFDSummary() async {
    try {
      await _analytics.logEvent(
        name: 'api_call_attempt',
        parameters: {
          'endpoint': 'fd_summary',
          'method': 'GET',
        },
      );

      final response = await _dio.get(ApiEndpoints.fdSummary);

      if (response.statusCode == 200) {
        await _analytics.logEvent(
          name: 'api_call_success',
          parameters: {
            'endpoint': 'fd_summary',
            'status_code': response.statusCode,
          },
        );
        
        final data = response.data['data'] as Map<String, dynamic>;
        return FDSummaryModel.fromJson(data);
      } else {
        throw Exception('Failed to fetch FD summary: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      await _crashlytics.recordApiError(
        endpoint: ApiEndpoints.fdSummary,
        statusCode: e.response?.statusCode ?? 0,
        error: e,
        stackTrace: e.stackTrace,
      );
      throw _handleDioException(e);
    } catch (e, stackTrace) {
      await _crashlytics.recordError(
        exception: e,
        stackTrace: stackTrace,
        reason: 'Unexpected error in getFDSummary API call',
      );
      throw Exception('An unexpected error occurred: ${e.toString()}');
    }
  }

  /// Get FD List with pagination and filters
  Future<FDListResponse> getFDList({
    String? status,
    int limit = 10,
    int offset = 0,
    String sortBy = 'created_at',
    String sortOrder = 'DESC',
  }) async {
    try {
      await _analytics.logEvent(
        name: 'api_call_attempt',
        parameters: {
          'endpoint': 'fd_list',
          'method': 'GET',
          'limit': limit,
          'offset': offset,
        },
      );

      final endpoint = ApiEndpoints.fdList(
        status: status,
        limit: limit,
        offset: offset,
        sortBy: sortBy,
        sortOrder: sortOrder,
      );

      final response = await _dio.get(endpoint);

      if (response.statusCode == 200) {
        await _analytics.logEvent(
          name: 'api_call_success',
          parameters: {
            'endpoint': 'fd_list',
            'status_code': response.statusCode,
            'total_fds': response.data['data']['total'],
          },
        );
        
        final data = response.data['data'] as Map<String, dynamic>;
        return FDListResponse.fromJson(data);
      } else {
        throw Exception('Failed to fetch FD list: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      await _crashlytics.recordApiError(
        endpoint: ApiEndpoints.fdBase,
        statusCode: e.response?.statusCode ?? 0,
        error: e,
        stackTrace: e.stackTrace,
      );
      throw _handleDioException(e);
    } catch (e, stackTrace) {
      await _crashlytics.recordError(
        exception: e,
        stackTrace: stackTrace,
        reason: 'Unexpected error in getFDList API call',
      );
      throw Exception('An unexpected error occurred: ${e.toString()}');
    }
  }

  /// Get FD Details by ID
  Future<FDModel> getFDDetails(String id) async {
    try {
      await _analytics.logEvent(
        name: 'api_call_attempt',
        parameters: {
          'endpoint': 'fd_details',
          'method': 'GET',
          'fd_id': id,
        },
      );

      final response = await _dio.get(ApiEndpoints.fdById(id));

      if (response.statusCode == 200) {
        await _analytics.logEvent(
          name: 'api_call_success',
          parameters: {
            'endpoint': 'fd_details',
            'status_code': response.statusCode,
          },
        );
        
        final data = response.data['data'] as Map<String, dynamic>;
        return FDModel.fromJson(data);
      } else {
        throw Exception('Failed to fetch FD details: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      await _crashlytics.recordApiError(
        endpoint: ApiEndpoints.fdById(id),
        statusCode: e.response?.statusCode ?? 0,
        error: e,
        stackTrace: e.stackTrace,
      );
      throw _handleDioException(e);
    } catch (e, stackTrace) {
      await _crashlytics.recordError(
        exception: e,
        stackTrace: stackTrace,
        reason: 'Unexpected error in getFDDetails API call',
      );
      throw Exception('An unexpected error occurred: ${e.toString()}');
    }
  }

  /// Create FD with Files
  Future<FDModel> createFDWithFiles({
    required String investmentName,
    required String bankName,
    required String branchName,
    required String ifscCode,
    required String fdNumber,
    required String certificateNumber,
    required double principalAmount,
    required double interestRate,
    required int tenureMonths,
    required String fdType,
    required String purchaseDate,
    required double maturityAmount,
    required String nomineeName,
    String? nomineeRelationship, // Optional field
    required bool autoRenewal,
    String? specialInstructions,
    List<MultipartFile>? files,
  }) async {
    try {
      await _analytics.logEvent(
        name: 'api_call_attempt',
        parameters: {
          'endpoint': 'create_fd_with_files',
          'method': 'POST',
          'has_files': files != null && files.isNotEmpty,
        },
      );

      final formData = FormData.fromMap({
        'investmentName': investmentName,
        'bankName': bankName,
        'branchName': branchName,
        'ifscCode': ifscCode,
        'fdNumber': fdNumber,
        'certificateNumber': certificateNumber,
        'principalAmount': principalAmount,
        'interestRate': interestRate,
        'tenureMonths': tenureMonths,
        'fdType': fdType,
        'purchaseDate': purchaseDate,
        'maturityAmount': maturityAmount,
        'nomineeName': nomineeName,
        if (nomineeRelationship != null) 'nomineeRelationship': nomineeRelationship,
        'autoRenewal': autoRenewal,
        if (specialInstructions != null) 'specialInstructions': specialInstructions,
        if (files != null && files.isNotEmpty) 'files': files,
      });

      final response = await _dio.post(
        ApiEndpoints.fdWithFiles,
        data: formData,
        options: Options(
          headers: {
            'Content-Type': 'multipart/form-data',
          },
        ),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        await _analytics.logEvent(
          name: 'api_call_success',
          parameters: {
            'endpoint': 'create_fd_with_files',
            'status_code': response.statusCode,
          },
        );
        
        final data = response.data['data'] as Map<String, dynamic>;
        return FDModel.fromJson(data);
      } else {
        throw Exception('Failed to create FD: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      await _crashlytics.recordApiError(
        endpoint: ApiEndpoints.fdWithFiles,
        statusCode: e.response?.statusCode ?? 0,
        error: e,
        stackTrace: e.stackTrace,
      );
      throw _handleDioException(e);
    } catch (e, stackTrace) {
      await _crashlytics.recordError(
        exception: e,
        stackTrace: stackTrace,
        reason: 'Unexpected error in createFDWithFiles API call',
      );
      throw Exception('An unexpected error occurred: ${e.toString()}');
    }
  }

  /// Update FD
  Future<FDModel> updateFD(String id, Map<String, dynamic> data) async {
    try {
      await _analytics.logEvent(
        name: 'api_call_attempt',
        parameters: {
          'endpoint': 'update_fd',
          'method': 'PUT',
          'fd_id': id,
        },
      );

      final response = await _dio.put(
        ApiEndpoints.fdById(id),
        data: data,
      );

      if (response.statusCode == 200) {
        await _analytics.logEvent(
          name: 'api_call_success',
          parameters: {
            'endpoint': 'update_fd',
            'status_code': response.statusCode,
          },
        );
        
        final responseData = response.data['data'] as Map<String, dynamic>;
        return FDModel.fromJson(responseData);
      } else {
        throw Exception('Failed to update FD: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      await _crashlytics.recordApiError(
        endpoint: ApiEndpoints.fdById(id),
        statusCode: e.response?.statusCode ?? 0,
        error: e,
        stackTrace: e.stackTrace,
      );
      throw _handleDioException(e);
    } catch (e, stackTrace) {
      await _crashlytics.recordError(
        exception: e,
        stackTrace: stackTrace,
        reason: 'Unexpected error in updateFD API call',
      );
      throw Exception('An unexpected error occurred: ${e.toString()}');
    }
  }

  /// Update FD with Files
  Future<FDModel> updateFDWithFiles({
    required String id,
    String? investmentName,
    String? bankName,
    String? branchName,
    String? ifscCode,
    String? fdNumber,
    String? certificateNumber,
    double? principalAmount,
    double? interestRate,
    int? tenureMonths,
    String? fdType,
    String? purchaseDate,
    double? maturityAmount,
    String? nomineeName,
    String? nomineeRelationship,
    bool? autoRenewal,
    String? specialInstructions,
    List<MultipartFile>? files,
  }) async {
    try {
      await _analytics.logEvent(
        name: 'api_call_attempt',
        parameters: {
          'endpoint': 'update_fd_with_files',
          'method': 'PUT',
          'fd_id': id,
          'has_files': files != null && files.isNotEmpty,
        },
      );

      final formData = FormData.fromMap({
        if (investmentName != null) 'investmentName': investmentName,
        if (bankName != null) 'bankName': bankName,
        if (branchName != null) 'branchName': branchName,
        if (ifscCode != null) 'ifscCode': ifscCode,
        if (fdNumber != null) 'fdNumber': fdNumber,
        if (certificateNumber != null) 'certificateNumber': certificateNumber,
        if (principalAmount != null) 'principalAmount': principalAmount,
        if (interestRate != null) 'interestRate': interestRate,
        if (tenureMonths != null) 'tenureMonths': tenureMonths,
        if (fdType != null) 'fdType': fdType,
        if (purchaseDate != null) 'purchaseDate': purchaseDate,
        if (maturityAmount != null) 'maturityAmount': maturityAmount,
        if (nomineeName != null) 'nomineeName': nomineeName,
        if (nomineeRelationship != null) 'nomineeRelationship': nomineeRelationship,
        if (autoRenewal != null) 'autoRenewal': autoRenewal,
        if (specialInstructions != null) 'specialInstructions': specialInstructions,
        if (files != null && files.isNotEmpty) 'files': files,
      });

      final response = await _dio.put(
        ApiEndpoints.fdByIdWithFiles(id),
        data: formData,
        options: Options(
          headers: {
            'Content-Type': 'multipart/form-data',
          },
        ),
      );

      if (response.statusCode == 200) {
        await _analytics.logEvent(
          name: 'api_call_success',
          parameters: {
            'endpoint': 'update_fd_with_files',
            'status_code': response.statusCode,
          },
        );
        
        final data = response.data['data'] as Map<String, dynamic>;
        return FDModel.fromJson(data);
      } else {
        throw Exception('Failed to update FD: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      await _crashlytics.recordApiError(
        endpoint: ApiEndpoints.fdByIdWithFiles(id),
        statusCode: e.response?.statusCode ?? 0,
        error: e,
        stackTrace: e.stackTrace,
      );
      throw _handleDioException(e);
    } catch (e, stackTrace) {
      await _crashlytics.recordError(
        exception: e,
        stackTrace: stackTrace,
        reason: 'Unexpected error in updateFDWithFiles API call',
      );
      throw Exception('An unexpected error occurred: ${e.toString()}');
    }
  }

  /// Delete FD
  Future<void> deleteFD(String id) async {
    try {
      await _analytics.logEvent(
        name: 'api_call_attempt',
        parameters: {
          'endpoint': 'delete_fd',
          'method': 'DELETE',
          'fd_id': id,
        },
      );

      final response = await _dio.delete(ApiEndpoints.fdById(id));

      if (response.statusCode == 200 || response.statusCode == 204) {
        await _analytics.logEvent(
          name: 'api_call_success',
          parameters: {
            'endpoint': 'delete_fd',
            'status_code': response.statusCode,
          },
        );
      } else {
        throw Exception('Failed to delete FD: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      await _crashlytics.recordApiError(
        endpoint: ApiEndpoints.fdById(id),
        statusCode: e.response?.statusCode ?? 0,
        error: e,
        stackTrace: e.stackTrace,
      );
      throw _handleDioException(e);
    } catch (e, stackTrace) {
      await _crashlytics.recordError(
        exception: e,
        stackTrace: stackTrace,
        reason: 'Unexpected error in deleteFD API call',
      );
      throw Exception('An unexpected error occurred: ${e.toString()}');
    }
  }

  /// Delete Document from FD
  Future<Map<String, dynamic>> deleteDocument(String fdId, String documentId) async {
    try {
      await _analytics.logEvent(
        name: 'api_call_attempt',
        parameters: {
          'endpoint': 'delete_document',
          'method': 'DELETE',
          'fd_id': fdId,
          'document_id': documentId,
        },
      );

      final response = await _dio.delete(
        ApiEndpoints.deleteDocument(fdId, documentId),
      );

      if (response.statusCode == 200) {
        await _analytics.logEvent(
          name: 'api_call_success',
          parameters: {
            'endpoint': 'delete_document',
            'status_code': response.statusCode,
          },
        );
        
        return response.data['data'] as Map<String, dynamic>;
      } else {
        throw Exception('Failed to delete document: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      await _crashlytics.recordApiError(
        endpoint: ApiEndpoints.deleteDocument(fdId, documentId),
        statusCode: e.response?.statusCode ?? 0,
        error: e,
        stackTrace: e.stackTrace,
      );
      throw _handleDioException(e);
    } catch (e, stackTrace) {
      await _crashlytics.recordError(
        exception: e,
        stackTrace: stackTrace,
        reason: 'Unexpected error in deleteDocument API call',
      );
      throw Exception('An unexpected error occurred: ${e.toString()}');
    }
  }

  /// Handle Dio exceptions and convert them to user-friendly messages
  String _handleDioException(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
        return 'Connection timeout. Please check your internet connection.';
      case DioExceptionType.sendTimeout:
        return 'Request timeout. Please try again.';
      case DioExceptionType.receiveTimeout:
        return 'Server response timeout. Please try again.';
      case DioExceptionType.badResponse:
        final statusCode = e.response?.statusCode;
        final message = e.response?.data?['message'] ?? e.response?.statusMessage;
        
        switch (statusCode) {
          case 400:
            return message ?? 'Invalid request. Please check your input.';
          case 401:
            return 'Authentication failed. Please login again.';
          case 403:
            return 'Access denied. You don\'t have permission to perform this action.';
          case 404:
            return 'FD not found. It may have been deleted.';
          case 422:
            return message ?? 'Invalid data provided. Please check your input.';
          case 500:
            return 'Server error. Please try again later.';
          default:
            return message ?? 'An error occurred. Please try again.';
        }
      case DioExceptionType.cancel:
        return 'Request was cancelled.';
      case DioExceptionType.connectionError:
        return 'Connection error. Please check your internet connection.';
      case DioExceptionType.unknown:
        return 'An unexpected error occurred. Please try again.';
      default:
        return 'An error occurred: ${e.message}';
    }
  }
}
