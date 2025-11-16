import 'package:dio/dio.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/services/analytics_service.dart';
import '../../../../core/services/crashlytics_service.dart';
import '../../domain/models/credit_card_model.dart';

class CreditCardApiService {
  final Dio _dio = ApiClient().dio;
  final AnalyticsService _analytics = AnalyticsService();
  final CrashlyticsService _crashlytics = CrashlyticsService();

  String _handleDioException(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return 'Connection timeout. Please check your internet connection.';
      case DioExceptionType.badResponse:
        if (e.response?.statusCode == 400) {
          return e.response?.data['message'] ?? 'Invalid request. Please check your input.';
        } else if (e.response?.statusCode == 401) {
          return 'Unauthorized. Please login again.';
        } else if (e.response?.statusCode == 404) {
          return 'Credit card not found.';
        } else if (e.response?.statusCode == 500) {
          return 'Server error. Please try again later.';
        }
        return 'An error occurred: ${e.response?.statusMessage}';
      case DioExceptionType.cancel:
        return 'Request cancelled.';
      case DioExceptionType.unknown:
        return 'An unexpected error occurred. Please try again.';
      default:
        return 'An error occurred: ${e.message}';
    }
  }

  /// Create a new credit card
  Future<CreditCard> createCreditCard(CreditCard card) async {
    try {
      await _analytics.logEvent(
        name: 'api_call_attempt',
        parameters: {
          'endpoint': 'credit_cards_create',
          'method': 'POST',
          'bank_name': card.bankName,
        },
      );

      final response = await _dio.post(
        ApiEndpoints.creditCardsBase,
        data: card.toJson(),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        await _analytics.logEvent(
          name: 'api_call_success',
          parameters: {
            'endpoint': 'credit_cards_create',
            'status_code': response.statusCode,
          },
        );

        final data = response.data['data'] as Map<String, dynamic>;
        return CreditCard.fromJson(data);
      } else {
        throw Exception('Failed to create credit card: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      await _crashlytics.recordApiError(
        endpoint: ApiEndpoints.creditCardsBase,
        statusCode: e.response?.statusCode ?? 0,
        error: e,
        stackTrace: e.stackTrace,
      );
      throw Exception(_handleDioException(e));
    } catch (e, stackTrace) {
      await _crashlytics.recordError(
        exception: e,
        stackTrace: stackTrace,
        reason: 'Unexpected error in createCreditCard API call',
      );
      throw Exception('An unexpected error occurred: ${e.toString()}');
    }
  }

  /// Get all credit cards
  Future<List<CreditCard>> getCreditCards({
    String? bankName,
    String? cardType,
    String? cardNetwork,
    bool? isActive,
    int? limit,
    int? offset,
    String? sortBy,
    String? sortOrder,
  }) async {
    try {
      await _analytics.logEvent(
        name: 'api_call_attempt',
        parameters: {
          'endpoint': 'credit_cards_list',
          'method': 'GET',
        },
      );

      final response = await _dio.get(
        ApiEndpoints.creditCardsList(
          bankName: bankName,
          cardType: cardType,
          cardNetwork: cardNetwork,
          isActive: isActive,
          limit: limit,
          offset: offset,
          sortBy: sortBy,
          sortOrder: sortOrder,
        ),
      );

      if (response.statusCode == 200) {
        await _analytics.logEvent(
          name: 'api_call_success',
          parameters: {
            'endpoint': 'credit_cards_list',
            'status_code': response.statusCode,
          },
        );

        final data = response.data['data'] as List;
        return data.map((item) => CreditCard.fromJson(item as Map<String, dynamic>)).toList();
      } else {
        throw Exception('Failed to fetch credit cards: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      await _crashlytics.recordApiError(
        endpoint: ApiEndpoints.creditCardsBase,
        statusCode: e.response?.statusCode ?? 0,
        error: e,
        stackTrace: e.stackTrace,
      );
      throw Exception(_handleDioException(e));
    } catch (e, stackTrace) {
      await _crashlytics.recordError(
        exception: e,
        stackTrace: stackTrace,
        reason: 'Unexpected error in getCreditCards API call',
      );
      throw Exception('An unexpected error occurred: ${e.toString()}');
    }
  }

  /// Get credit cards summary
  Future<CreditCardSummary> getCreditCardsSummary() async {
    try {
      await _analytics.logEvent(
        name: 'api_call_attempt',
        parameters: {
          'endpoint': 'credit_cards_summary',
          'method': 'GET',
        },
      );

      final response = await _dio.get(ApiEndpoints.creditCardsSummary);

      if (response.statusCode == 200) {
        await _analytics.logEvent(
          name: 'api_call_success',
          parameters: {
            'endpoint': 'credit_cards_summary',
            'status_code': response.statusCode,
          },
        );

        final data = response.data['data'] as Map<String, dynamic>;
        return CreditCardSummary.fromJson(data);
      } else {
        throw Exception('Failed to fetch credit cards summary: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      await _crashlytics.recordApiError(
        endpoint: ApiEndpoints.creditCardsSummary,
        statusCode: e.response?.statusCode ?? 0,
        error: e,
        stackTrace: e.stackTrace,
      );
      throw Exception(_handleDioException(e));
    } catch (e, stackTrace) {
      await _crashlytics.recordError(
        exception: e,
        stackTrace: stackTrace,
        reason: 'Unexpected error in getCreditCardsSummary API call',
      );
      throw Exception('An unexpected error occurred: ${e.toString()}');
    }
  }

  /// Get a specific credit card by ID
  Future<CreditCard> getCreditCardById(String id) async {
    try {
      await _analytics.logEvent(
        name: 'api_call_attempt',
        parameters: {
          'endpoint': 'credit_cards_get',
          'method': 'GET',
          'id': id,
        },
      );

      final response = await _dio.get(ApiEndpoints.creditCardById(id));

      if (response.statusCode == 200) {
        await _analytics.logEvent(
          name: 'api_call_success',
          parameters: {
            'endpoint': 'credit_cards_get',
            'status_code': response.statusCode,
          },
        );

        final data = response.data['data'] as Map<String, dynamic>;
        return CreditCard.fromJson(data);
      } else {
        throw Exception('Failed to fetch credit card: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      await _crashlytics.recordApiError(
        endpoint: ApiEndpoints.creditCardById(id),
        statusCode: e.response?.statusCode ?? 0,
        error: e,
        stackTrace: e.stackTrace,
      );
      throw Exception(_handleDioException(e));
    } catch (e, stackTrace) {
      await _crashlytics.recordError(
        exception: e,
        stackTrace: stackTrace,
        reason: 'Unexpected error in getCreditCardById API call',
      );
      throw Exception('An unexpected error occurred: ${e.toString()}');
    }
  }

  /// Update a credit card
  Future<CreditCard> updateCreditCard(String id, Map<String, dynamic> updateData) async {
    try {
      await _analytics.logEvent(
        name: 'api_call_attempt',
        parameters: {
          'endpoint': 'credit_cards_update',
          'method': 'PUT',
          'id': id,
        },
      );

      final response = await _dio.put(
        ApiEndpoints.creditCardById(id),
        data: updateData,
      );

      if (response.statusCode == 200) {
        await _analytics.logEvent(
          name: 'api_call_success',
          parameters: {
            'endpoint': 'credit_cards_update',
            'status_code': response.statusCode,
          },
        );

        final data = response.data['data'] as Map<String, dynamic>;
        return CreditCard.fromJson(data);
      } else {
        throw Exception('Failed to update credit card: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      await _crashlytics.recordApiError(
        endpoint: ApiEndpoints.creditCardById(id),
        statusCode: e.response?.statusCode ?? 0,
        error: e,
        stackTrace: e.stackTrace,
      );
      throw Exception(_handleDioException(e));
    } catch (e, stackTrace) {
      await _crashlytics.recordError(
        exception: e,
        stackTrace: stackTrace,
        reason: 'Unexpected error in updateCreditCard API call',
      );
      throw Exception('An unexpected error occurred: ${e.toString()}');
    }
  }

  /// Delete a credit card
  Future<void> deleteCreditCard(String id) async {
    try {
      await _analytics.logEvent(
        name: 'api_call_attempt',
        parameters: {
          'endpoint': 'credit_cards_delete',
          'method': 'DELETE',
          'id': id,
        },
      );

      final response = await _dio.delete(ApiEndpoints.creditCardById(id));

      if (response.statusCode == 200) {
        await _analytics.logEvent(
          name: 'api_call_success',
          parameters: {
            'endpoint': 'credit_cards_delete',
            'status_code': response.statusCode,
          },
        );
      } else {
        throw Exception('Failed to delete credit card: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      await _crashlytics.recordApiError(
        endpoint: ApiEndpoints.creditCardById(id),
        statusCode: e.response?.statusCode ?? 0,
        error: e,
        stackTrace: e.stackTrace,
      );
      throw Exception(_handleDioException(e));
    } catch (e, stackTrace) {
      await _crashlytics.recordError(
        exception: e,
        stackTrace: stackTrace,
        reason: 'Unexpected error in deleteCreditCard API call',
      );
      throw Exception('An unexpected error occurred: ${e.toString()}');
    }
  }
}

