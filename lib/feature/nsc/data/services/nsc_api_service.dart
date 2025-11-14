import 'package:dio/dio.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/services/analytics_service.dart';
import '../../../../core/services/crashlytics_service.dart';
import '../../domain/models/nsc_model.dart';
import '../../domain/models/nsc_summary_model.dart';

class NSCApiService {
  final Dio _dio = ApiClient().dio;
  final AnalyticsService _analytics = AnalyticsService();
  final CrashlyticsService _crashlytics = CrashlyticsService();

  Future<NSCSummaryModel> getNSCSummary() async {
    try {
      await _analytics.logEvent(
        name: 'api_call_attempt',
        parameters: {
          'endpoint': 'nsc_summary',
          'method': 'GET',
        },
      );

      final response = await _dio.get(ApiEndpoints.nscSummary);

      if (response.statusCode == 200) {
        await _analytics.logEvent(
          name: 'api_call_success',
          parameters: {
            'endpoint': 'nsc_summary',
            'status_code': response.statusCode,
          },
        );
        
        final data = response.data['data'] as Map<String, dynamic>;
        return NSCSummaryModel.fromJson(data);
      } else {
        throw Exception('Failed to fetch NSC summary: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      await _crashlytics.recordApiError(
        endpoint: ApiEndpoints.nscSummary,
        statusCode: e.response?.statusCode ?? 0,
        error: e,
        stackTrace: e.stackTrace,
      );
      throw _handleDioException(e);
    } catch (e, stackTrace) {
      await _crashlytics.recordError(
        exception: e,
        stackTrace: stackTrace,
        reason: 'Unexpected error in getNSCSummary API call',
      );
      throw Exception('An unexpected error occurred: ${e.toString()}');
    }
  }

  Future<NSCListResponse> getNSCList({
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
          'endpoint': 'nsc_list',
          'method': 'GET',
          'limit': limit,
          'offset': offset,
        },
      );

      final endpoint = ApiEndpoints.nscList(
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
            'endpoint': 'nsc_list',
            'status_code': response.statusCode,
            'total_nscs': response.data['data']['total'],
          },
        );
        
        final data = response.data['data'] as Map<String, dynamic>;
        return NSCListResponse.fromJson(data);
      } else {
        throw Exception('Failed to fetch NSC list: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      await _crashlytics.recordApiError(
        endpoint: ApiEndpoints.nscBase,
        statusCode: e.response?.statusCode ?? 0,
        error: e,
        stackTrace: e.stackTrace,
      );
      throw _handleDioException(e);
    } catch (e, stackTrace) {
      await _crashlytics.recordError(
        exception: e,
        stackTrace: stackTrace,
        reason: 'Unexpected error in getNSCList API call',
      );
      throw Exception('An unexpected error occurred: ${e.toString()}');
    }
  }

  Future<NSCModel> getNSCDetails(String id) async {
    try {
      await _analytics.logEvent(
        name: 'api_call_attempt',
        parameters: {
          'endpoint': 'nsc_details',
          'method': 'GET',
          'nsc_id': id,
        },
      );

      final response = await _dio.get(ApiEndpoints.nscById(id));

      if (response.statusCode == 200) {
        await _analytics.logEvent(
          name: 'api_call_success',
          parameters: {
            'endpoint': 'nsc_details',
            'status_code': response.statusCode,
          },
        );
        
        final data = response.data['data'] as Map<String, dynamic>;
        return NSCModel.fromJson(data);
      } else {
        throw Exception('Failed to fetch NSC details: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      await _crashlytics.recordApiError(
        endpoint: ApiEndpoints.nscById(id),
        statusCode: e.response?.statusCode ?? 0,
        error: e,
        stackTrace: e.stackTrace,
      );
      throw _handleDioException(e);
    } catch (e, stackTrace) {
      await _crashlytics.recordError(
        exception: e,
        stackTrace: stackTrace,
        reason: 'Unexpected error in getNSCDetails API call',
      );
      throw Exception('An unexpected error occurred: ${e.toString()}');
    }
  }

  Future<NSCModel> createNSCWithFiles({
    required String investmentName,
    required String certificateNumber,
    required String postOfficeName,
    String? postOfficeCode,
    String? postOfficeAddress,
    String? district,
    String? state,
    String? pinCode,
    required double principalAmount,
    required double interestRate,
    required int tenureYears,
    required String purchaseDate,
    double? maturityAmount,
    String? nomineeName,
    String? nomineeRelationship,
    double? nomineeSharePercentage,
    required bool prematureWithdrawalAllowed,
    String? specialInstructions,
    dynamic files,
  }) async {
    try {
      await _analytics.logEvent(
        name: 'api_call_attempt',
        parameters: {
          'endpoint': 'create_nsc_with_files',
          'method': 'POST',
          'has_files': files != null && files.isNotEmpty,
        },
      );

      final formData = FormData.fromMap({
        'investmentName': investmentName,
        'certificateNumber': certificateNumber,
        'postOfficeName': postOfficeName,
        if (postOfficeCode != null) 'postOfficeCode': postOfficeCode,
        if (postOfficeAddress != null) 'postOfficeAddress': postOfficeAddress,
        if (district != null) 'district': district,
        if (state != null) 'state': state,
        if (pinCode != null) 'pinCode': pinCode,
        'principalAmount': principalAmount,
        'interestRate': interestRate,
        'tenureYears': tenureYears,
        'purchaseDate': purchaseDate,
        if (maturityAmount != null) 'maturityAmount': maturityAmount,
        if (nomineeName != null) 'nomineeName': nomineeName,
        if (nomineeRelationship != null) 'nomineeRelationship': nomineeRelationship,
        if (nomineeSharePercentage != null) 'nomineeSharePercentage': nomineeSharePercentage,
        'prematureWithdrawalAllowed': prematureWithdrawalAllowed,
        if (specialInstructions != null) 'specialInstructions': specialInstructions,
        if (files != null && files.isNotEmpty) 'files': files,
      });

      final response = await _dio.post(
        ApiEndpoints.nscWithFiles,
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
            'endpoint': 'create_nsc_with_files',
            'status_code': response.statusCode,
          },
        );
        
        final data = response.data['data'] as Map<String, dynamic>;
        return NSCModel.fromJson(data);
      } else {
        throw Exception('Failed to create NSC: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      await _crashlytics.recordApiError(
        endpoint: ApiEndpoints.nscWithFiles,
        statusCode: e.response?.statusCode ?? 0,
        error: e,
        stackTrace: e.stackTrace,
      );
      throw _handleDioException(e);
    } catch (e, stackTrace) {
      await _crashlytics.recordError(
        exception: e,
        stackTrace: stackTrace,
        reason: 'Unexpected error in createNSCWithFiles API call',
      );
      throw Exception('An unexpected error occurred: ${e.toString()}');
    }
  }

  Future<NSCModel> updateNSC(String id, Map<String, dynamic> data) async {
    try {
      await _analytics.logEvent(
        name: 'api_call_attempt',
        parameters: {
          'endpoint': 'update_nsc',
          'method': 'PUT',
          'nsc_id': id,
        },
      );

      final response = await _dio.put(
        ApiEndpoints.nscById(id),
        data: data,
      );

      if (response.statusCode == 200) {
        await _analytics.logEvent(
          name: 'api_call_success',
          parameters: {
            'endpoint': 'update_nsc',
            'status_code': response.statusCode,
          },
        );
        
        final responseData = response.data['data'] as Map<String, dynamic>;
        return NSCModel.fromJson(responseData);
      } else {
        throw Exception('Failed to update NSC: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      await _crashlytics.recordApiError(
        endpoint: ApiEndpoints.nscById(id),
        statusCode: e.response?.statusCode ?? 0,
        error: e,
        stackTrace: e.stackTrace,
      );
      throw _handleDioException(e);
    } catch (e, stackTrace) {
      await _crashlytics.recordError(
        exception: e,
        stackTrace: stackTrace,
        reason: 'Unexpected error in updateNSC API call',
      );
      throw Exception('An unexpected error occurred: ${e.toString()}');
    }
  }

  Future<NSCModel> updateNSCWithFiles({
    required String id,
    String? investmentName,
    String? certificateNumber,
    String? postOfficeName,
    String? postOfficeCode,
    String? postOfficeAddress,
    String? district,
    String? state,
    String? pinCode,
    double? principalAmount,
    double? interestRate,
    int? tenureYears,
    String? purchaseDate,
    double? maturityAmount,
    String? nomineeName,
    String? nomineeRelationship,
    double? nomineeSharePercentage,
    bool? prematureWithdrawalAllowed,
    String? specialInstructions,
    List<MultipartFile>? files,
  }) async {
    try {
      await _analytics.logEvent(
        name: 'api_call_attempt',
        parameters: {
          'endpoint': 'update_nsc_with_files',
          'method': 'PUT',
          'nsc_id': id,
          'has_files': files != null && files.isNotEmpty,
        },
      );

      final formData = FormData.fromMap({
        if (investmentName != null) 'investmentName': investmentName,
        if (certificateNumber != null) 'certificateNumber': certificateNumber,
        if (postOfficeName != null) 'postOfficeName': postOfficeName,
        if (postOfficeCode != null) 'postOfficeCode': postOfficeCode,
        if (postOfficeAddress != null) 'postOfficeAddress': postOfficeAddress,
        if (district != null) 'district': district,
        if (state != null) 'state': state,
        if (pinCode != null) 'pinCode': pinCode,
        if (principalAmount != null) 'principalAmount': principalAmount,
        if (interestRate != null) 'interestRate': interestRate,
        if (tenureYears != null) 'tenureYears': tenureYears,
        if (purchaseDate != null) 'purchaseDate': purchaseDate,
        if (maturityAmount != null) 'maturityAmount': maturityAmount,
        if (nomineeName != null) 'nomineeName': nomineeName,
        if (nomineeRelationship != null) 'nomineeRelationship': nomineeRelationship,
        if (nomineeSharePercentage != null) 'nomineeSharePercentage': nomineeSharePercentage,
        if (prematureWithdrawalAllowed != null) 'prematureWithdrawalAllowed': prematureWithdrawalAllowed,
        if (specialInstructions != null) 'specialInstructions': specialInstructions,
        if (files != null && files.isNotEmpty) 'files': files,
      });

      final response = await _dio.put(
        ApiEndpoints.nscByIdWithFiles(id),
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
            'endpoint': 'update_nsc_with_files',
            'status_code': response.statusCode,
          },
        );
        
        final data = response.data['data'] as Map<String, dynamic>;
        return NSCModel.fromJson(data);
      } else {
        throw Exception('Failed to update NSC: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      await _crashlytics.recordApiError(
        endpoint: ApiEndpoints.nscByIdWithFiles(id),
        statusCode: e.response?.statusCode ?? 0,
        error: e,
        stackTrace: e.stackTrace,
      );
      throw _handleDioException(e);
    } catch (e, stackTrace) {
      await _crashlytics.recordError(
        exception: e,
        stackTrace: stackTrace,
        reason: 'Unexpected error in updateNSCWithFiles API call',
      );
      throw Exception('An unexpected error occurred: ${e.toString()}');
    }
  }

  Future<void> deleteNSC(String id) async {
    try {
      await _analytics.logEvent(
        name: 'api_call_attempt',
        parameters: {
          'endpoint': 'delete_nsc',
          'method': 'DELETE',
          'nsc_id': id,
        },
      );

      final response = await _dio.delete(ApiEndpoints.nscById(id));

      if (response.statusCode == 200 || response.statusCode == 204) {
        await _analytics.logEvent(
          name: 'api_call_success',
          parameters: {
            'endpoint': 'delete_nsc',
            'status_code': response.statusCode,
          },
        );
      } else {
        throw Exception('Failed to delete NSC: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      await _crashlytics.recordApiError(
        endpoint: ApiEndpoints.nscById(id),
        statusCode: e.response?.statusCode ?? 0,
        error: e,
        stackTrace: e.stackTrace,
      );
      throw _handleDioException(e);
    } catch (e, stackTrace) {
      await _crashlytics.recordError(
        exception: e,
        stackTrace: stackTrace,
        reason: 'Unexpected error in deleteNSC API call',
      );
      throw Exception('An unexpected error occurred: ${e.toString()}');
    }
  }

  Future<Map<String, dynamic>> calculateMaturity({
    required double principalAmount,
    required double interestRate,
    int tenureYears = 5,
  }) async {
    try {
      await _analytics.logEvent(
        name: 'api_call_attempt',
        parameters: {
          'endpoint': 'nsc_calculate',
          'method': 'POST',
        },
      );

      final response = await _dio.post(
        ApiEndpoints.nscCalculate,
        data: {
          'principalAmount': principalAmount,
          'interestRate': interestRate,
          'tenureYears': tenureYears,
        },
      );

      if (response.statusCode == 200) {
        await _analytics.logEvent(
          name: 'api_call_success',
          parameters: {
            'endpoint': 'nsc_calculate',
            'status_code': response.statusCode,
          },
        );
        
        return response.data['data'] as Map<String, dynamic>;
      } else {
        throw Exception('Failed to calculate maturity: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      await _crashlytics.recordApiError(
        endpoint: ApiEndpoints.nscCalculate,
        statusCode: e.response?.statusCode ?? 0,
        error: e,
        stackTrace: e.stackTrace,
      );
      throw _handleDioException(e);
    } catch (e, stackTrace) {
      await _crashlytics.recordError(
        exception: e,
        stackTrace: stackTrace,
        reason: 'Unexpected error in calculateMaturity API call',
      );
      throw Exception('An unexpected error occurred: ${e.toString()}');
    }
  }

  Future<void> deleteDocument(String nscId, String documentId) async {
    try {
      await _analytics.logEvent(
        name: 'api_call_attempt',
        parameters: {
          'endpoint': 'delete_nsc_document',
          'method': 'DELETE',
          'nsc_id': nscId,
          'document_id': documentId,
        },
      );

      final response = await _dio.delete(
        ApiEndpoints.nscDeleteDocument(nscId, documentId),
      );

      if (response.statusCode == 200 || response.statusCode == 204) {
        await _analytics.logEvent(
          name: 'api_call_success',
          parameters: {
            'endpoint': 'delete_nsc_document',
            'status_code': response.statusCode,
          },
        );
      } else {
        throw Exception('Failed to delete document: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      await _crashlytics.recordApiError(
        endpoint: ApiEndpoints.nscDeleteDocument(nscId, documentId),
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
            return 'NSC not found. It may have been deleted.';
          case 409:
            return message ?? 'Certificate number already exists.';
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


