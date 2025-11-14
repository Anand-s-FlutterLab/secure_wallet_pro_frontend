import 'package:dio/dio.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/services/analytics_service.dart';
import '../../../../core/services/crashlytics_service.dart';
import '../../domain/models/crypto_model.dart';
import '../../domain/models/crypto_summary_model.dart';

class CryptoApiService {
  final Dio _dio = ApiClient().dio;
  final AnalyticsService _analytics = AnalyticsService();
  final CrashlyticsService _crashlytics = CrashlyticsService();

  Future<CryptoSummaryModel> getCryptoSummary() async {
    try {
      await _analytics.logEvent(
        name: 'api_call_attempt',
        parameters: {
          'endpoint': 'crypto_summary',
          'method': 'GET',
        },
      );

      final response = await _dio.get(ApiEndpoints.cryptoSummary);

      if (response.statusCode == 200) {
        await _analytics.logEvent(
          name: 'api_call_success',
          parameters: {
            'endpoint': 'crypto_summary',
            'status_code': response.statusCode,
          },
        );
        
        final data = response.data['data'] as Map<String, dynamic>;
        return CryptoSummaryModel.fromJson(data);
      } else {
        throw Exception('Failed to fetch crypto summary: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      await _crashlytics.recordApiError(
        endpoint: ApiEndpoints.cryptoSummary,
        statusCode: e.response?.statusCode ?? 0,
        error: e,
        stackTrace: e.stackTrace,
      );
      throw _handleDioException(e);
    } catch (e, stackTrace) {
      await _crashlytics.recordError(
        exception: e,
        stackTrace: stackTrace,
        reason: 'Unexpected error in getCryptoSummary API call',
      );
      throw Exception('An unexpected error occurred: ${e.toString()}');
    }
  }

  Future<CryptoListResponse> getCryptoList({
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
          'endpoint': 'crypto_list',
          'method': 'GET',
          'limit': limit,
          'offset': offset,
        },
      );

      final endpoint = ApiEndpoints.cryptoList(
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
            'endpoint': 'crypto_list',
            'status_code': response.statusCode,
            'total_cryptos': response.data['data']['total'],
          },
        );
        
        final data = response.data['data'] as Map<String, dynamic>;
        return CryptoListResponse.fromJson(data);
      } else {
        throw Exception('Failed to fetch crypto list: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      await _crashlytics.recordApiError(
        endpoint: ApiEndpoints.cryptoBase,
        statusCode: e.response?.statusCode ?? 0,
        error: e,
        stackTrace: e.stackTrace,
      );
      throw _handleDioException(e);
    } catch (e, stackTrace) {
      await _crashlytics.recordError(
        exception: e,
        stackTrace: stackTrace,
        reason: 'Unexpected error in getCryptoList API call',
      );
      throw Exception('An unexpected error occurred: ${e.toString()}');
    }
  }

  Future<CryptoModel> getCryptoDetails(String id) async {
    try {
      await _analytics.logEvent(
        name: 'api_call_attempt',
        parameters: {
          'endpoint': 'crypto_details',
          'method': 'GET',
          'crypto_id': id,
        },
      );

      final response = await _dio.get(ApiEndpoints.cryptoById(id));

      if (response.statusCode == 200) {
        await _analytics.logEvent(
          name: 'api_call_success',
          parameters: {
            'endpoint': 'crypto_details',
            'status_code': response.statusCode,
          },
        );
        
        final data = response.data['data'] as Map<String, dynamic>;
        return CryptoModel.fromJson(data);
      } else {
        throw Exception('Failed to fetch crypto details: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      await _crashlytics.recordApiError(
        endpoint: ApiEndpoints.cryptoById(id),
        statusCode: e.response?.statusCode ?? 0,
        error: e,
        stackTrace: e.stackTrace,
      );
      throw _handleDioException(e);
    } catch (e, stackTrace) {
      await _crashlytics.recordError(
        exception: e,
        stackTrace: stackTrace,
        reason: 'Unexpected error in getCryptoDetails API call',
      );
      throw Exception('An unexpected error occurred: ${e.toString()}');
    }
  }

  Future<CryptoModel> createCrypto(Map<String, dynamic> data) async {
    try {
      await _analytics.logEvent(
        name: 'api_call_attempt',
        parameters: {
          'endpoint': 'create_crypto',
          'method': 'POST',
        },
      );

      final response = await _dio.post(
        ApiEndpoints.cryptoBase,
        data: data,
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        await _analytics.logEvent(
          name: 'api_call_success',
          parameters: {
            'endpoint': 'create_crypto',
            'status_code': response.statusCode,
          },
        );
        
        final responseData = response.data['data'] as Map<String, dynamic>;
        return CryptoModel.fromJson(responseData);
      } else {
        throw Exception('Failed to create crypto: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      await _crashlytics.recordApiError(
        endpoint: ApiEndpoints.cryptoBase,
        statusCode: e.response?.statusCode ?? 0,
        error: e,
        stackTrace: e.stackTrace,
      );
      throw _handleDioException(e);
    } catch (e, stackTrace) {
      await _crashlytics.recordError(
        exception: e,
        stackTrace: stackTrace,
        reason: 'Unexpected error in createCrypto API call',
      );
      throw Exception('An unexpected error occurred: ${e.toString()}');
    }
  }

  Future<CryptoModel> updateCrypto(String id, Map<String, dynamic> data) async {
    try {
      await _analytics.logEvent(
        name: 'api_call_attempt',
        parameters: {
          'endpoint': 'update_crypto',
          'method': 'PUT',
          'crypto_id': id,
        },
      );

      final response = await _dio.put(
        ApiEndpoints.cryptoById(id),
        data: data,
      );

      if (response.statusCode == 200) {
        await _analytics.logEvent(
          name: 'api_call_success',
          parameters: {
            'endpoint': 'update_crypto',
            'status_code': response.statusCode,
          },
        );
        
        final responseData = response.data['data'] as Map<String, dynamic>;
        return CryptoModel.fromJson(responseData);
      } else {
        throw Exception('Failed to update crypto: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      await _crashlytics.recordApiError(
        endpoint: ApiEndpoints.cryptoById(id),
        statusCode: e.response?.statusCode ?? 0,
        error: e,
        stackTrace: e.stackTrace,
      );
      throw _handleDioException(e);
    } catch (e, stackTrace) {
      await _crashlytics.recordError(
        exception: e,
        stackTrace: stackTrace,
        reason: 'Unexpected error in updateCrypto API call',
      );
      throw Exception('An unexpected error occurred: ${e.toString()}');
    }
  }

  Future<void> deleteCrypto(String id) async {
    try {
      await _analytics.logEvent(
        name: 'api_call_attempt',
        parameters: {
          'endpoint': 'delete_crypto',
          'method': 'DELETE',
          'crypto_id': id,
        },
      );

      final response = await _dio.delete(ApiEndpoints.cryptoById(id));

      if (response.statusCode == 200 || response.statusCode == 204) {
        await _analytics.logEvent(
          name: 'api_call_success',
          parameters: {
            'endpoint': 'delete_crypto',
            'status_code': response.statusCode,
          },
        );
      } else {
        throw Exception('Failed to delete crypto: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      await _crashlytics.recordApiError(
        endpoint: ApiEndpoints.cryptoById(id),
        statusCode: e.response?.statusCode ?? 0,
        error: e,
        stackTrace: e.stackTrace,
      );
      throw _handleDioException(e);
    } catch (e, stackTrace) {
      await _crashlytics.recordError(
        exception: e,
        stackTrace: stackTrace,
        reason: 'Unexpected error in deleteCrypto API call',
      );
      throw Exception('An unexpected error occurred: ${e.toString()}');
    }
  }

  Future<Map<String, dynamic>> updateCryptoPrices({String? cryptoId}) async {
    try {
      await _analytics.logEvent(
        name: 'api_call_attempt',
        parameters: {
          'endpoint': 'update_crypto_prices',
          'method': 'POST',
          'crypto_id': cryptoId ?? 'all',
        },
      );

      final endpoint = cryptoId != null
          ? ApiEndpoints.cryptoUpdatePricesById(cryptoId)
          : ApiEndpoints.cryptoUpdatePrices;

      final response = await _dio.post(endpoint);

      if (response.statusCode == 200) {
        await _analytics.logEvent(
          name: 'api_call_success',
          parameters: {
            'endpoint': 'update_crypto_prices',
            'status_code': response.statusCode,
          },
        );
        
        return response.data['data'] as Map<String, dynamic>;
      } else {
        throw Exception('Failed to update crypto prices: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      await _crashlytics.recordApiError(
        endpoint: cryptoId != null
            ? ApiEndpoints.cryptoUpdatePricesById(cryptoId)
            : ApiEndpoints.cryptoUpdatePrices,
        statusCode: e.response?.statusCode ?? 0,
        error: e,
        stackTrace: e.stackTrace,
      );
      throw _handleDioException(e);
    } catch (e, stackTrace) {
      await _crashlytics.recordError(
        exception: e,
        stackTrace: stackTrace,
        reason: 'Unexpected error in updateCryptoPrices API call',
      );
      throw Exception('An unexpected error occurred: ${e.toString()}');
    }
  }

  Future<void> uploadCryptoDocuments({
    required String cryptoId,
    required List<String> documentIds,
    String documentType = 'transaction_receipt',
    String? description,
    bool isPrimary = false,
  }) async {
    try {
      await _analytics.logEvent(
        name: 'api_call_attempt',
        parameters: {
          'endpoint': 'upload_crypto_documents',
          'method': 'POST',
          'crypto_id': cryptoId,
        },
      );

      final response = await _dio.post(
        ApiEndpoints.cryptoDocuments(cryptoId),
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
            'endpoint': 'upload_crypto_documents',
            'status_code': response.statusCode,
          },
        );
      } else {
        throw Exception('Failed to upload documents: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      await _crashlytics.recordApiError(
        endpoint: ApiEndpoints.cryptoDocuments(cryptoId),
        statusCode: e.response?.statusCode ?? 0,
        error: e,
        stackTrace: e.stackTrace,
      );
      throw _handleDioException(e);
    } catch (e, stackTrace) {
      await _crashlytics.recordError(
        exception: e,
        stackTrace: stackTrace,
        reason: 'Unexpected error in uploadCryptoDocuments API call',
      );
      throw Exception('An unexpected error occurred: ${e.toString()}');
    }
  }

  Future<List<CryptoDocument>> getCryptoDocuments(String cryptoId) async {
    try {
      await _analytics.logEvent(
        name: 'api_call_attempt',
        parameters: {
          'endpoint': 'get_crypto_documents',
          'method': 'GET',
          'crypto_id': cryptoId,
        },
      );

      final response = await _dio.get(ApiEndpoints.cryptoDocuments(cryptoId));

      if (response.statusCode == 200) {
        await _analytics.logEvent(
          name: 'api_call_success',
          parameters: {
            'endpoint': 'get_crypto_documents',
            'status_code': response.statusCode,
          },
        );
        
        final data = response.data['data'] as Map<String, dynamic>;
        final documents = data['documents'] as List<dynamic>? ?? [];
        return documents
            .map((doc) => CryptoDocument.fromJson(doc as Map<String, dynamic>))
            .toList();
      } else {
        throw Exception('Failed to fetch documents: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      await _crashlytics.recordApiError(
        endpoint: ApiEndpoints.cryptoDocuments(cryptoId),
        statusCode: e.response?.statusCode ?? 0,
        error: e,
        stackTrace: e.stackTrace,
      );
      throw _handleDioException(e);
    } catch (e, stackTrace) {
      await _crashlytics.recordError(
        exception: e,
        stackTrace: stackTrace,
        reason: 'Unexpected error in getCryptoDocuments API call',
      );
      throw Exception('An unexpected error occurred: ${e.toString()}');
    }
  }

  Future<List<CryptoModel>> getPortfolio() async {
    try {
      await _analytics.logEvent(
        name: 'api_call_attempt',
        parameters: {
          'endpoint': 'crypto_portfolio',
          'method': 'GET',
        },
      );

      final response = await _dio.get(ApiEndpoints.cryptoPortfolio);

      if (response.statusCode == 200) {
        await _analytics.logEvent(
          name: 'api_call_success',
          parameters: {
            'endpoint': 'crypto_portfolio',
            'status_code': response.statusCode,
          },
        );
        
        final data = response.data['data'] as Map<String, dynamic>;
        final cryptos = data['cryptocurrencies'] as List<dynamic>? ?? [];
        return cryptos
            .map((crypto) => CryptoModel.fromJson(crypto as Map<String, dynamic>))
            .toList();
      } else {
        throw Exception('Failed to fetch portfolio: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      await _crashlytics.recordApiError(
        endpoint: ApiEndpoints.cryptoPortfolio,
        statusCode: e.response?.statusCode ?? 0,
        error: e,
        stackTrace: e.stackTrace,
      );
      throw _handleDioException(e);
    } catch (e, stackTrace) {
      await _crashlytics.recordError(
        exception: e,
        stackTrace: stackTrace,
        reason: 'Unexpected error in getPortfolio API call',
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
            return 'Cryptocurrency not found. It may have been deleted.';
          case 409:
            return message ?? 'Cryptocurrency already exists.';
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

