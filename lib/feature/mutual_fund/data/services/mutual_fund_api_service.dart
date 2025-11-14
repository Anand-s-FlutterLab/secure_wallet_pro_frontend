import 'package:dio/dio.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/services/analytics_service.dart';
import '../../../../core/services/crashlytics_service.dart';
import '../../domain/models/mutual_fund_model.dart';
import '../../domain/models/mutual_fund_summary_model.dart';
import '../../domain/models/mutual_fund_analytics_model.dart';
import '../../domain/models/mutual_fund_portfolio_model.dart';
import '../../domain/models/mutual_fund_insights_model.dart';
import '../../domain/models/mutual_fund_transaction_model.dart';

class MutualFundApiService {
  final Dio _dio = ApiClient().dio;
  final AnalyticsService _analytics = AnalyticsService();
  final CrashlyticsService _crashlytics = CrashlyticsService();

  Future<MutualFundSummaryModel> getMutualFundSummary() async {
    try {
      await _analytics.logEvent(
        name: 'api_call_attempt',
        parameters: {
          'endpoint': 'mutual_fund_summary',
          'method': 'GET',
        },
      );

      final response = await _dio.get(ApiEndpoints.mutualFundSummary);

      if (response.statusCode == 200) {
        await _analytics.logEvent(
          name: 'api_call_success',
          parameters: {
            'endpoint': 'mutual_fund_summary',
            'status_code': response.statusCode,
          },
        );
        
        final data = response.data['data'] as Map<String, dynamic>;
        return MutualFundSummaryModel.fromJson(data);
      } else {
        throw Exception('Failed to fetch mutual fund summary: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      await _crashlytics.recordApiError(
        endpoint: ApiEndpoints.mutualFundSummary,
        statusCode: e.response?.statusCode ?? 0,
        error: e,
        stackTrace: e.stackTrace,
      );
      throw _handleDioException(e);
    } catch (e, stackTrace) {
      await _crashlytics.recordError(
        exception: e,
        stackTrace: stackTrace,
        reason: 'Unexpected error in getMutualFundSummary API call',
      );
      throw Exception('An unexpected error occurred: ${e.toString()}');
    }
  }

  Future<MutualFundAnalyticsModel> getMutualFundAnalytics() async {
    try {
      await _analytics.logEvent(
        name: 'api_call_attempt',
        parameters: {
          'endpoint': 'mutual_fund_analytics',
          'method': 'GET',
        },
      );

      final response = await _dio.get(ApiEndpoints.mutualFundAnalytics);

      if (response.statusCode == 200) {
        await _analytics.logEvent(
          name: 'api_call_success',
          parameters: {
            'endpoint': 'mutual_fund_analytics',
            'status_code': response.statusCode,
          },
        );
        
        final data = response.data['data'] as Map<String, dynamic>;
        return MutualFundAnalyticsModel.fromJson(data);
      } else {
        throw Exception('Failed to fetch mutual fund analytics: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      await _crashlytics.recordApiError(
        endpoint: ApiEndpoints.mutualFundAnalytics,
        statusCode: e.response?.statusCode ?? 0,
        error: e,
        stackTrace: e.stackTrace,
      );
      throw _handleDioException(e);
    } catch (e, stackTrace) {
      await _crashlytics.recordError(
        exception: e,
        stackTrace: stackTrace,
        reason: 'Unexpected error in getMutualFundAnalytics API call',
      );
      throw Exception('An unexpected error occurred: ${e.toString()}');
    }
  }

  Future<MutualFundListResponse> getMutualFundList({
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
          'endpoint': 'mutual_fund_list',
          'method': 'GET',
          'limit': limit,
          'offset': offset,
        },
      );

      final endpoint = ApiEndpoints.mutualFundList(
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
            'endpoint': 'mutual_fund_list',
            'status_code': response.statusCode,
            'total_mutual_funds': response.data['data']['total'],
          },
        );
        
        final data = response.data['data'] as Map<String, dynamic>;
        return MutualFundListResponse.fromJson(data);
      } else {
        throw Exception('Failed to fetch mutual fund list: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      await _crashlytics.recordApiError(
        endpoint: ApiEndpoints.mutualFundBase,
        statusCode: e.response?.statusCode ?? 0,
        error: e,
        stackTrace: e.stackTrace,
      );
      throw _handleDioException(e);
    } catch (e, stackTrace) {
      await _crashlytics.recordError(
        exception: e,
        stackTrace: stackTrace,
        reason: 'Unexpected error in getMutualFundList API call',
      );
      throw Exception('An unexpected error occurred: ${e.toString()}');
    }
  }

  Future<MutualFundModel> getMutualFundDetails(String id) async {
    try {
      await _analytics.logEvent(
        name: 'api_call_attempt',
        parameters: {
          'endpoint': 'mutual_fund_details',
          'method': 'GET',
          'mutual_fund_id': id,
        },
      );

      final response = await _dio.get(ApiEndpoints.mutualFundById(id));

      if (response.statusCode == 200) {
        await _analytics.logEvent(
          name: 'api_call_success',
          parameters: {
            'endpoint': 'mutual_fund_details',
            'status_code': response.statusCode,
          },
        );
        
        final data = response.data['data'] as Map<String, dynamic>;
        return MutualFundModel.fromJson(data);
      } else {
        throw Exception('Failed to fetch mutual fund details: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      await _crashlytics.recordApiError(
        endpoint: ApiEndpoints.mutualFundById(id),
        statusCode: e.response?.statusCode ?? 0,
        error: e,
        stackTrace: e.stackTrace,
      );
      throw _handleDioException(e);
    } catch (e, stackTrace) {
      await _crashlytics.recordError(
        exception: e,
        stackTrace: stackTrace,
        reason: 'Unexpected error in getMutualFundDetails API call',
      );
      throw Exception('An unexpected error occurred: ${e.toString()}');
    }
  }

  Future<MutualFundModel> createMutualFund(Map<String, dynamic> data) async {
    try {
      await _analytics.logEvent(
        name: 'api_call_attempt',
        parameters: {
          'endpoint': 'create_mutual_fund',
          'method': 'POST',
        },
      );

      final response = await _dio.post(
        ApiEndpoints.mutualFundBase,
        data: data,
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        await _analytics.logEvent(
          name: 'api_call_success',
          parameters: {
            'endpoint': 'create_mutual_fund',
            'status_code': response.statusCode,
          },
        );
        
        final responseData = response.data['data'] as Map<String, dynamic>;
        return MutualFundModel.fromJson(responseData);
      } else {
        throw Exception('Failed to create mutual fund: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      await _crashlytics.recordApiError(
        endpoint: ApiEndpoints.mutualFundBase,
        statusCode: e.response?.statusCode ?? 0,
        error: e,
        stackTrace: e.stackTrace,
      );
      throw _handleDioException(e);
    } catch (e, stackTrace) {
      await _crashlytics.recordError(
        exception: e,
        stackTrace: stackTrace,
        reason: 'Unexpected error in createMutualFund API call',
      );
      throw Exception('An unexpected error occurred: ${e.toString()}');
    }
  }

  Future<MutualFundModel> updateMutualFund(String id, Map<String, dynamic> data) async {
    try {
      await _analytics.logEvent(
        name: 'api_call_attempt',
        parameters: {
          'endpoint': 'update_mutual_fund',
          'method': 'PUT',
          'mutual_fund_id': id,
        },
      );

      final response = await _dio.put(
        ApiEndpoints.mutualFundById(id),
        data: data,
      );

      if (response.statusCode == 200) {
        await _analytics.logEvent(
          name: 'api_call_success',
          parameters: {
            'endpoint': 'update_mutual_fund',
            'status_code': response.statusCode,
          },
        );
        
        final responseData = response.data['data'] as Map<String, dynamic>;
        return MutualFundModel.fromJson(responseData);
      } else {
        throw Exception('Failed to update mutual fund: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      await _crashlytics.recordApiError(
        endpoint: ApiEndpoints.mutualFundById(id),
        statusCode: e.response?.statusCode ?? 0,
        error: e,
        stackTrace: e.stackTrace,
      );
      throw _handleDioException(e);
    } catch (e, stackTrace) {
      await _crashlytics.recordError(
        exception: e,
        stackTrace: stackTrace,
        reason: 'Unexpected error in updateMutualFund API call',
      );
      throw Exception('An unexpected error occurred: ${e.toString()}');
    }
  }

  Future<void> deleteMutualFund(String id) async {
    try {
      await _analytics.logEvent(
        name: 'api_call_attempt',
        parameters: {
          'endpoint': 'delete_mutual_fund',
          'method': 'DELETE',
          'mutual_fund_id': id,
        },
      );

      final response = await _dio.delete(ApiEndpoints.mutualFundById(id));

      if (response.statusCode == 200 || response.statusCode == 204) {
        await _analytics.logEvent(
          name: 'api_call_success',
          parameters: {
            'endpoint': 'delete_mutual_fund',
            'status_code': response.statusCode,
          },
        );
      } else {
        throw Exception('Failed to delete mutual fund: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      await _crashlytics.recordApiError(
        endpoint: ApiEndpoints.mutualFundById(id),
        statusCode: e.response?.statusCode ?? 0,
        error: e,
        stackTrace: e.stackTrace,
      );
      throw _handleDioException(e);
    } catch (e, stackTrace) {
      await _crashlytics.recordError(
        exception: e,
        stackTrace: stackTrace,
        reason: 'Unexpected error in deleteMutualFund API call',
      );
      throw Exception('An unexpected error occurred: ${e.toString()}');
    }
  }

  Future<Map<String, dynamic>> updateMutualFundNav({String? mutualFundId}) async {
    try {
      await _analytics.logEvent(
        name: 'api_call_attempt',
        parameters: {
          'endpoint': 'update_mutual_fund_nav',
          'method': 'POST',
          'mutual_fund_id': mutualFundId ?? 'all',
        },
      );

      final endpoint = mutualFundId != null
          ? ApiEndpoints.mutualFundUpdateNavById(mutualFundId)
          : ApiEndpoints.mutualFundUpdateNav;

      final response = await _dio.post(endpoint);

      if (response.statusCode == 200) {
        await _analytics.logEvent(
          name: 'api_call_success',
          parameters: {
            'endpoint': 'update_mutual_fund_nav',
            'status_code': response.statusCode,
          },
        );
        
        return response.data['data'] as Map<String, dynamic>;
      } else {
        throw Exception('Failed to update mutual fund NAV: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      await _crashlytics.recordApiError(
        endpoint: mutualFundId != null
            ? ApiEndpoints.mutualFundUpdateNavById(mutualFundId)
            : ApiEndpoints.mutualFundUpdateNav,
        statusCode: e.response?.statusCode ?? 0,
        error: e,
        stackTrace: e.stackTrace,
      );
      throw _handleDioException(e);
    } catch (e, stackTrace) {
      await _crashlytics.recordError(
        exception: e,
        stackTrace: stackTrace,
        reason: 'Unexpected error in updateMutualFundNav API call',
      );
      throw Exception('An unexpected error occurred: ${e.toString()}');
    }
  }

  Future<void> uploadMutualFundDocuments({
    required String mutualFundId,
    required List<String> documentIds,
    String documentType = 'statement',
    String? description,
    bool isPrimary = false,
  }) async {
    try {
      await _analytics.logEvent(
        name: 'api_call_attempt',
        parameters: {
          'endpoint': 'upload_mutual_fund_documents',
          'method': 'POST',
          'mutual_fund_id': mutualFundId,
        },
      );

      final response = await _dio.post(
        ApiEndpoints.mutualFundDocuments(mutualFundId),
        data: {
          'documentIds': documentIds,
          'documentType': documentType,
          'description': description,
          'isPrimary': isPrimary,
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        await _analytics.logEvent(
          name: 'api_call_success',
          parameters: {
            'endpoint': 'upload_mutual_fund_documents',
            'status_code': response.statusCode,
          },
        );
      } else {
        throw Exception('Failed to upload documents: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      await _crashlytics.recordApiError(
        endpoint: ApiEndpoints.mutualFundDocuments(mutualFundId),
        statusCode: e.response?.statusCode ?? 0,
        error: e,
        stackTrace: e.stackTrace,
      );
      throw _handleDioException(e);
    } catch (e, stackTrace) {
      await _crashlytics.recordError(
        exception: e,
        stackTrace: stackTrace,
        reason: 'Unexpected error in uploadMutualFundDocuments API call',
      );
      throw Exception('An unexpected error occurred: ${e.toString()}');
    }
  }

  Future<List<MutualFundDocument>> getMutualFundDocuments(String mutualFundId) async {
    try {
      await _analytics.logEvent(
        name: 'api_call_attempt',
        parameters: {
          'endpoint': 'get_mutual_fund_documents',
          'method': 'GET',
          'mutual_fund_id': mutualFundId,
        },
      );

      final response = await _dio.get(ApiEndpoints.mutualFundDocuments(mutualFundId));

      if (response.statusCode == 200) {
        await _analytics.logEvent(
          name: 'api_call_success',
          parameters: {
            'endpoint': 'get_mutual_fund_documents',
            'status_code': response.statusCode,
          },
        );
        
        final data = response.data['data'] as Map<String, dynamic>;
        final documents = data['documents'] as List<dynamic>? ?? [];
        return documents
            .map((doc) => MutualFundDocument.fromJson(doc as Map<String, dynamic>))
            .toList();
      } else {
        throw Exception('Failed to fetch documents: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      await _crashlytics.recordApiError(
        endpoint: ApiEndpoints.mutualFundDocuments(mutualFundId),
        statusCode: e.response?.statusCode ?? 0,
        error: e,
        stackTrace: e.stackTrace,
      );
      throw _handleDioException(e);
    } catch (e, stackTrace) {
      await _crashlytics.recordError(
        exception: e,
        stackTrace: stackTrace,
        reason: 'Unexpected error in getMutualFundDocuments API call',
      );
      throw Exception('An unexpected error occurred: ${e.toString()}');
    }
  }

  Future<List<MutualFundPortfolioModel>> getMutualFundPortfolio() async {
    try {
      await _analytics.logEvent(
        name: 'api_call_attempt',
        parameters: {
          'endpoint': 'mutual_fund_portfolio',
          'method': 'GET',
        },
      );

      final response = await _dio.get(ApiEndpoints.mutualFundPortfolio);

      if (response.statusCode == 200) {
        await _analytics.logEvent(
          name: 'api_call_success',
          parameters: {
            'endpoint': 'mutual_fund_portfolio',
            'status_code': response.statusCode,
          },
        );
        
        final data = response.data['data'] as List<dynamic>;
        return data
            .map((item) => MutualFundPortfolioModel.fromJson(item as Map<String, dynamic>))
            .toList();
      } else {
        throw Exception('Failed to fetch mutual fund portfolio: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      await _crashlytics.recordApiError(
        endpoint: ApiEndpoints.mutualFundPortfolio,
        statusCode: e.response?.statusCode ?? 0,
        error: e,
        stackTrace: e.stackTrace,
      );
      throw _handleDioException(e);
    } catch (e, stackTrace) {
      await _crashlytics.recordError(
        exception: e,
        stackTrace: stackTrace,
        reason: 'Unexpected error in getMutualFundPortfolio API call',
      );
      throw Exception('An unexpected error occurred: ${e.toString()}');
    }
  }

  Future<MutualFundInsightsModel> getMutualFundInsights() async {
    try {
      await _analytics.logEvent(
        name: 'api_call_attempt',
        parameters: {
          'endpoint': 'mutual_fund_insights',
          'method': 'GET',
        },
      );

      final response = await _dio.get(ApiEndpoints.mutualFundInsights);

      if (response.statusCode == 200) {
        await _analytics.logEvent(
          name: 'api_call_success',
          parameters: {
            'endpoint': 'mutual_fund_insights',
            'status_code': response.statusCode,
          },
        );
        
        final data = response.data['data'] as Map<String, dynamic>;
        return MutualFundInsightsModel.fromJson(data);
      } else {
        throw Exception('Failed to fetch mutual fund insights: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      await _crashlytics.recordApiError(
        endpoint: ApiEndpoints.mutualFundInsights,
        statusCode: e.response?.statusCode ?? 0,
        error: e,
        stackTrace: e.stackTrace,
      );
      throw _handleDioException(e);
    } catch (e, stackTrace) {
      await _crashlytics.recordError(
        exception: e,
        stackTrace: stackTrace,
        reason: 'Unexpected error in getMutualFundInsights API call',
      );
      throw Exception('An unexpected error occurred: ${e.toString()}');
    }
  }

  Future<List<MutualFundTransactionModel>> getMutualFundTransactions({int limit = 20}) async {
    try {
      await _analytics.logEvent(
        name: 'api_call_attempt',
        parameters: {
          'endpoint': 'mutual_fund_transactions',
          'method': 'GET',
          'limit': limit,
        },
      );

      final response = await _dio.get(
        ApiEndpoints.mutualFundTransactions,
        queryParameters: {'limit': limit},
      );

      if (response.statusCode == 200) {
        await _analytics.logEvent(
          name: 'api_call_success',
          parameters: {
            'endpoint': 'mutual_fund_transactions',
            'status_code': response.statusCode,
          },
        );
        
        final data = response.data['data'] as List<dynamic>;
        return data
            .map((item) => MutualFundTransactionModel.fromJson(item as Map<String, dynamic>))
            .toList();
      } else {
        throw Exception('Failed to fetch mutual fund transactions: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      await _crashlytics.recordApiError(
        endpoint: ApiEndpoints.mutualFundTransactions,
        statusCode: e.response?.statusCode ?? 0,
        error: e,
        stackTrace: e.stackTrace,
      );
      throw _handleDioException(e);
    } catch (e, stackTrace) {
      await _crashlytics.recordError(
        exception: e,
        stackTrace: stackTrace,
        reason: 'Unexpected error in getMutualFundTransactions API call',
      );
      throw Exception('An unexpected error occurred: ${e.toString()}');
    }
  }

  Future<Map<String, dynamic>> getNavFromIsin(String isin) async {
    try {
      await _analytics.logEvent(
        name: 'api_call_attempt',
        parameters: {
          'endpoint': 'get_nav_from_isin',
          'method': 'GET',
          'isin': isin,
        },
      );

      final response = await _dio.get(ApiEndpoints.mutualFundNavFromIsin(isin));

      if (response.statusCode == 200) {
        await _analytics.logEvent(
          name: 'api_call_success',
          parameters: {
            'endpoint': 'get_nav_from_isin',
            'status_code': response.statusCode,
          },
        );
        
        return response.data['data'] as Map<String, dynamic>;
      } else {
        throw Exception('Failed to fetch NAV from ISIN: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      await _crashlytics.recordApiError(
        endpoint: ApiEndpoints.mutualFundNavFromIsin(isin),
        statusCode: e.response?.statusCode ?? 0,
        error: e,
        stackTrace: e.stackTrace,
      );
      throw _handleDioException(e);
    } catch (e, stackTrace) {
      await _crashlytics.recordError(
        exception: e,
        stackTrace: stackTrace,
        reason: 'Unexpected error in getNavFromIsin API call',
      );
      throw Exception('An unexpected error occurred: ${e.toString()}');
    }
  }

  Future<SipEntry> updateSipEntry({
    required String sipEntryId,
    DateTime? sipDate,
    double? sipAmount,
    double? nav,
    double? units,
    String? notes,
  }) async {
    try {
      await _analytics.logEvent(
        name: 'api_call_attempt',
        parameters: {
          'endpoint': 'update_sip_entry',
          'method': 'PUT',
          'sip_entry_id': sipEntryId,
        },
      );

      final data = <String, dynamic>{};
      if (sipDate != null) data['sipDate'] = sipDate.toIso8601String().split('T')[0];
      if (sipAmount != null) data['sipAmount'] = sipAmount;
      if (nav != null) data['nav'] = nav;
      if (units != null) data['units'] = units;
      if (notes != null) data['notes'] = notes;

      final response = await _dio.put(
        ApiEndpoints.updateSipEntry(sipEntryId),
        data: data,
      );

      if (response.statusCode == 200) {
        await _analytics.logEvent(
          name: 'api_call_success',
          parameters: {
            'endpoint': 'update_sip_entry',
            'status_code': response.statusCode,
          },
        );
        
        final responseData = response.data['data'] as Map<String, dynamic>;
        return SipEntry.fromJson(responseData);
      } else {
        throw Exception('Failed to update SIP entry: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      await _crashlytics.recordApiError(
        endpoint: ApiEndpoints.updateSipEntry(sipEntryId),
        statusCode: e.response?.statusCode ?? 0,
        error: e,
        stackTrace: e.stackTrace,
      );
      throw _handleDioException(e);
    } catch (e, stackTrace) {
      await _crashlytics.recordError(
        exception: e,
        stackTrace: stackTrace,
        reason: 'Unexpected error in updateSipEntry API call',
      );
      throw Exception('An unexpected error occurred: ${e.toString()}');
    }
  }

  Future<void> deleteSipEntry(String sipEntryId) async {
    try {
      await _analytics.logEvent(
        name: 'api_call_attempt',
        parameters: {
          'endpoint': 'delete_sip_entry',
          'method': 'DELETE',
          'sip_entry_id': sipEntryId,
        },
      );

      final response = await _dio.delete(ApiEndpoints.deleteSipEntry(sipEntryId));

      if (response.statusCode == 200 || response.statusCode == 204) {
        await _analytics.logEvent(
          name: 'api_call_success',
          parameters: {
            'endpoint': 'delete_sip_entry',
            'status_code': response.statusCode,
          },
        );
      } else {
        throw Exception('Failed to delete SIP entry: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      await _crashlytics.recordApiError(
        endpoint: ApiEndpoints.deleteSipEntry(sipEntryId),
        statusCode: e.response?.statusCode ?? 0,
        error: e,
        stackTrace: e.stackTrace,
      );
      throw _handleDioException(e);
    } catch (e, stackTrace) {
      await _crashlytics.recordError(
        exception: e,
        stackTrace: stackTrace,
        reason: 'Unexpected error in deleteSipEntry API call',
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
            return 'Mutual fund not found. It may have been deleted.';
          case 409:
            return message ?? 'Mutual fund already exists.';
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

