import 'package:dio/dio.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/services/analytics_service.dart';
import '../../../../core/services/crashlytics_service.dart';
import '../../domain/models/ppf_model.dart';
import '../../domain/models/ppf_maturity_model.dart';
import '../../domain/models/ppf_contribution_model.dart';
import '../../domain/models/ppf_fy_status_model.dart';

class PPFApiService {
  final Dio _dio = ApiClient().dio;
  final AnalyticsService _analytics = AnalyticsService();
  final CrashlyticsService _crashlytics = CrashlyticsService();

  /// Get PPF List with pagination and filters
  Future<PPFListResponse> getPPFList({
    int? limit,
    int? offset,
    String? sortBy,
    String? sortOrder,
  }) async {
    try {
      await _analytics.logEvent(
        name: 'api_call_attempt',
        parameters: {
          'endpoint': 'ppf_list',
          'method': 'GET',
          'limit': limit,
          'offset': offset,
        },
      );

      final endpoint = ApiEndpoints.ppfList(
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
            'endpoint': 'ppf_list',
            'status_code': response.statusCode,
            'total_ppfs': response.data['data']['total'],
          },
        );

        final data = response.data['data'] as Map<String, dynamic>;
        return PPFListResponse.fromJson(data);
      } else {
        throw Exception('Failed to fetch PPF list: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      await _crashlytics.recordApiError(
        endpoint: ApiEndpoints.ppfBase,
        statusCode: e.response?.statusCode ?? 0,
        error: e,
        stackTrace: e.stackTrace,
      );
      throw _handleDioException(e);
    } catch (e, stackTrace) {
      await _crashlytics.recordError(
        exception: e,
        stackTrace: stackTrace,
        reason: 'Unexpected error in getPPFList API call',
      );
      throw Exception('An unexpected error occurred: ${e.toString()}');
    }
  }

  /// Get PPF Details by ID
  Future<PPFModel> getPPFDetails(String id) async {
    try {
      await _analytics.logEvent(
        name: 'api_call_attempt',
        parameters: {
          'endpoint': 'ppf_details',
          'method': 'GET',
          'ppf_id': id,
        },
      );

      final response = await _dio.get(ApiEndpoints.ppfById(id));

      if (response.statusCode == 200) {
        await _analytics.logEvent(
          name: 'api_call_success',
          parameters: {
            'endpoint': 'ppf_details',
            'status_code': response.statusCode,
          },
        );

        final data = response.data['data'] as Map<String, dynamic>;
        return PPFModel.fromJson(data);
      } else {
        throw Exception('Failed to fetch PPF details: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      await _crashlytics.recordApiError(
        endpoint: ApiEndpoints.ppfById(id),
        statusCode: e.response?.statusCode ?? 0,
        error: e,
        stackTrace: e.stackTrace,
      );
      throw _handleDioException(e);
    } catch (e, stackTrace) {
      await _crashlytics.recordError(
        exception: e,
        stackTrace: stackTrace,
        reason: 'Unexpected error in getPPFDetails API call',
      );
      throw Exception('An unexpected error occurred: ${e.toString()}');
    }
  }

  /// Create PPF
  Future<PPFModel> createPPF({
    required String initialDepositDate,
    required double initialDepositAmount,
    required double annualDeposit,
    required double interestRate,
    required int durationYears,
    String? nomineeName,
    String? bankName,
  }) async {
    try {
      await _analytics.logEvent(
        name: 'api_call_attempt',
        parameters: {
          'endpoint': 'create_ppf',
          'method': 'POST',
        },
      );

      final response = await _dio.post(
        ApiEndpoints.ppfBase,
        data: {
          'initialDepositDate': initialDepositDate,
          'initialDepositAmount': initialDepositAmount,
          'annualDeposit': annualDeposit,
          'interestRate': interestRate,
          'durationYears': durationYears,
          if (nomineeName != null) 'nomineeName': nomineeName,
          if (bankName != null) 'bankName': bankName,
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        await _analytics.logEvent(
          name: 'api_call_success',
          parameters: {
            'endpoint': 'create_ppf',
            'status_code': response.statusCode,
          },
        );

        final data = response.data['data'] as Map<String, dynamic>;
        return PPFModel.fromJson(data);
      } else {
        throw Exception('Failed to create PPF: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      await _crashlytics.recordApiError(
        endpoint: ApiEndpoints.ppfBase,
        statusCode: e.response?.statusCode ?? 0,
        error: e,
        stackTrace: e.stackTrace,
      );
      throw _handleDioException(e);
    } catch (e, stackTrace) {
      await _crashlytics.recordError(
        exception: e,
        stackTrace: stackTrace,
        reason: 'Unexpected error in createPPF API call',
      );
      throw Exception('An unexpected error occurred: ${e.toString()}');
    }
  }

  /// Update PPF
  Future<PPFModel> updatePPF(String id, Map<String, dynamic> data) async {
    try {
      await _analytics.logEvent(
        name: 'api_call_attempt',
        parameters: {
          'endpoint': 'update_ppf',
          'method': 'PUT',
          'ppf_id': id,
        },
      );

      final response = await _dio.put(
        ApiEndpoints.ppfById(id),
        data: data,
      );

      if (response.statusCode == 200) {
        await _analytics.logEvent(
          name: 'api_call_success',
          parameters: {
            'endpoint': 'update_ppf',
            'status_code': response.statusCode,
          },
        );

        final responseData = response.data['data'] as Map<String, dynamic>;
        return PPFModel.fromJson(responseData);
      } else {
        throw Exception('Failed to update PPF: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      await _crashlytics.recordApiError(
        endpoint: ApiEndpoints.ppfById(id),
        statusCode: e.response?.statusCode ?? 0,
        error: e,
        stackTrace: e.stackTrace,
      );
      throw _handleDioException(e);
    } catch (e, stackTrace) {
      await _crashlytics.recordError(
        exception: e,
        stackTrace: stackTrace,
        reason: 'Unexpected error in updatePPF API call',
      );
      throw Exception('An unexpected error occurred: ${e.toString()}');
    }
  }

  /// Delete PPF
  Future<void> deletePPF(String id) async {
    try {
      await _analytics.logEvent(
        name: 'api_call_attempt',
        parameters: {
          'endpoint': 'delete_ppf',
          'method': 'DELETE',
          'ppf_id': id,
        },
      );

      final response = await _dio.delete(ApiEndpoints.ppfById(id));

      if (response.statusCode == 200 || response.statusCode == 204) {
        await _analytics.logEvent(
          name: 'api_call_success',
          parameters: {
            'endpoint': 'delete_ppf',
            'status_code': response.statusCode,
          },
        );
      } else {
        throw Exception('Failed to delete PPF: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      await _crashlytics.recordApiError(
        endpoint: ApiEndpoints.ppfById(id),
        statusCode: e.response?.statusCode ?? 0,
        error: e,
        stackTrace: e.stackTrace,
      );
      throw _handleDioException(e);
    } catch (e, stackTrace) {
      await _crashlytics.recordError(
        exception: e,
        stackTrace: stackTrace,
        reason: 'Unexpected error in deletePPF API call',
      );
      throw Exception('An unexpected error occurred: ${e.toString()}');
    }
  }

  /// Get PPF Maturity Calculation
  Future<PPFMaturityModel> getPPFMaturity(String id) async {
    try {
      await _analytics.logEvent(
        name: 'api_call_attempt',
        parameters: {
          'endpoint': 'ppf_maturity',
          'method': 'GET',
          'ppf_id': id,
        },
      );

      final response = await _dio.get(ApiEndpoints.ppfMaturity(id));

      if (response.statusCode == 200) {
        await _analytics.logEvent(
          name: 'api_call_success',
          parameters: {
            'endpoint': 'ppf_maturity',
            'status_code': response.statusCode,
          },
        );

        final data = response.data['data'] as Map<String, dynamic>;
        return PPFMaturityModel.fromJson(data);
      } else {
        throw Exception('Failed to fetch PPF maturity: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      await _crashlytics.recordApiError(
        endpoint: ApiEndpoints.ppfMaturity(id),
        statusCode: e.response?.statusCode ?? 0,
        error: e,
        stackTrace: e.stackTrace,
      );
      throw _handleDioException(e);
    } catch (e, stackTrace) {
      await _crashlytics.recordError(
        exception: e,
        stackTrace: stackTrace,
        reason: 'Unexpected error in getPPFMaturity API call',
      );
      throw Exception('An unexpected error occurred: ${e.toString()}');
    }
  }

  /// Add a monthly contribution
  Future<PPFContributionModel> addContribution({
    required String ppfId,
    required String contributionDate,
    required double amount,
    String? notes,
    String? paymentReference,
  }) async {
    try {
      await _analytics.logEvent(
        name: 'api_call_attempt',
        parameters: {
          'endpoint': 'add_ppf_contribution',
          'method': 'POST',
          'ppf_id': ppfId,
        },
      );

      final response = await _dio.post(
        ApiEndpoints.ppfContributions(ppfId),
        data: {
          'contributionDate': contributionDate,
          'amount': amount,
          if (notes != null) 'notes': notes,
          if (paymentReference != null) 'paymentReference': paymentReference,
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        await _analytics.logEvent(
          name: 'api_call_success',
          parameters: {
            'endpoint': 'add_ppf_contribution',
            'status_code': response.statusCode,
          },
        );

        final data = response.data['data'] as Map<String, dynamic>;
        return PPFContributionModel.fromJson(data);
      } else {
        throw Exception('Failed to add contribution: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      await _crashlytics.recordApiError(
        endpoint: ApiEndpoints.ppfContributions(ppfId),
        statusCode: e.response?.statusCode ?? 0,
        error: e,
        stackTrace: e.stackTrace,
      );
      throw _handleDioException(e);
    } catch (e, stackTrace) {
      await _crashlytics.recordError(
        exception: e,
        stackTrace: stackTrace,
        reason: 'Unexpected error in addContribution API call',
      );
      throw Exception('An unexpected error occurred: ${e.toString()}');
    }
  }

  /// Get all contributions for a PPF account
  Future<PPFContributionListResponse> getContributions({
    required String ppfId,
    int? limit,
    int? offset,
    String? sortBy,
    String? sortOrder,
    String? startDate,
    String? endDate,
  }) async {
    try {
      await _analytics.logEvent(
        name: 'api_call_attempt',
        parameters: {
          'endpoint': 'get_ppf_contributions',
          'method': 'GET',
          'ppf_id': ppfId,
        },
      );

      final queryParams = <String, dynamic>{};
      if (limit != null) queryParams['limit'] = limit;
      if (offset != null) queryParams['offset'] = offset;
      if (sortBy != null) queryParams['sortBy'] = sortBy;
      if (sortOrder != null) queryParams['sortOrder'] = sortOrder;
      if (startDate != null) queryParams['startDate'] = startDate;
      if (endDate != null) queryParams['endDate'] = endDate;

      String endpoint = ApiEndpoints.ppfContributions(ppfId);
      if (queryParams.isNotEmpty) {
        final query = queryParams.entries
            .map((e) => '${e.key}=${e.value}')
            .join('&');
        endpoint = '$endpoint?$query';
      }

      final response = await _dio.get(endpoint);

      if (response.statusCode == 200) {
        await _analytics.logEvent(
          name: 'api_call_success',
          parameters: {
            'endpoint': 'get_ppf_contributions',
            'status_code': response.statusCode,
          },
        );

        final data = response.data['data'] as Map<String, dynamic>;
        return PPFContributionListResponse.fromJson(data);
      } else {
        throw Exception('Failed to fetch contributions: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      await _crashlytics.recordApiError(
        endpoint: ApiEndpoints.ppfContributions(ppfId),
        statusCode: e.response?.statusCode ?? 0,
        error: e,
        stackTrace: e.stackTrace,
      );
      throw _handleDioException(e);
    } catch (e, stackTrace) {
      await _crashlytics.recordError(
        exception: e,
        stackTrace: stackTrace,
        reason: 'Unexpected error in getContributions API call',
      );
      throw Exception('An unexpected error occurred: ${e.toString()}');
    }
  }

  /// Get financial year status
  Future<PPFFYStatusModel> getFYStatus({
    required String ppfId,
    String? date,
  }) async {
    try {
      await _analytics.logEvent(
        name: 'api_call_attempt',
        parameters: {
          'endpoint': 'get_ppf_fy_status',
          'method': 'GET',
          'ppf_id': ppfId,
        },
      );

      String endpoint = ApiEndpoints.ppfFYStatus(ppfId);
      if (date != null) {
        endpoint = '$endpoint?date=$date';
      }

      final response = await _dio.get(endpoint);

      if (response.statusCode == 200) {
        await _analytics.logEvent(
          name: 'api_call_success',
          parameters: {
            'endpoint': 'get_ppf_fy_status',
            'status_code': response.statusCode,
          },
        );

        final data = response.data['data'] as Map<String, dynamic>;
        return PPFFYStatusModel.fromJson(data);
      } else {
        throw Exception('Failed to fetch FY status: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      await _crashlytics.recordApiError(
        endpoint: ApiEndpoints.ppfFYStatus(ppfId),
        statusCode: e.response?.statusCode ?? 0,
        error: e,
        stackTrace: e.stackTrace,
      );
      throw _handleDioException(e);
    } catch (e, stackTrace) {
      await _crashlytics.recordError(
        exception: e,
        stackTrace: stackTrace,
        reason: 'Unexpected error in getFYStatus API call',
      );
      throw Exception('An unexpected error occurred: ${e.toString()}');
    }
  }

  /// Delete a contribution
  Future<void> deleteContribution({
    required String ppfId,
    required String contributionId,
  }) async {
    try {
      await _analytics.logEvent(
        name: 'api_call_attempt',
        parameters: {
          'endpoint': 'delete_ppf_contribution',
          'method': 'DELETE',
          'ppf_id': ppfId,
          'contribution_id': contributionId,
        },
      );

      final response = await _dio.delete(
        ApiEndpoints.ppfDeleteContribution(ppfId, contributionId),
      );

      if (response.statusCode == 200 || response.statusCode == 204) {
        await _analytics.logEvent(
          name: 'api_call_success',
          parameters: {
            'endpoint': 'delete_ppf_contribution',
            'status_code': response.statusCode,
          },
        );
      } else {
        throw Exception('Failed to delete contribution: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      await _crashlytics.recordApiError(
        endpoint: ApiEndpoints.ppfDeleteContribution(ppfId, contributionId),
        statusCode: e.response?.statusCode ?? 0,
        error: e,
        stackTrace: e.stackTrace,
      );
      throw _handleDioException(e);
    } catch (e, stackTrace) {
      await _crashlytics.recordError(
        exception: e,
        stackTrace: stackTrace,
        reason: 'Unexpected error in deleteContribution API call',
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
            return 'PPF account not found. It may have been deleted.';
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

