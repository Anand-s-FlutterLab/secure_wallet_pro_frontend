import 'package:dio/dio.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/services/analytics_service.dart';
import '../../../../core/services/crashlytics_service.dart';
import '../../domain/models/jewelry_valuation_model.dart';

class JewelryApiService {
  final Dio _dio = ApiClient().dio;
  final AnalyticsService _analytics = AnalyticsService();
  final CrashlyticsService _crashlytics = CrashlyticsService();

  /// Get current Gold price
  Future<MetalPriceModel> getGoldPrice({
    String unit = 'gram',
    String currency = 'INR',
  }) async {
    try {
      await _analytics.logEvent(
        name: 'api_call_attempt',
        parameters: {
          'endpoint': 'jewelry_gold_price',
          'method': 'GET',
          'unit': unit,
          'currency': currency,
        },
      );

      final response = await _dio.get(
        ApiEndpoints.jewelryGoldPrice(unit: unit, currency: currency),
      );

      if (response.statusCode == 200) {
        await _analytics.logEvent(
          name: 'api_call_success',
          parameters: {
            'endpoint': 'jewelry_gold_price',
            'status_code': response.statusCode,
          },
        );

        final data = response.data['data'] as Map<String, dynamic>;
        return MetalPriceModel.fromJson(data);
      } else {
        throw Exception('Failed to fetch gold price: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      await _crashlytics.recordApiError(
        endpoint: ApiEndpoints.jewelryGoldPrice(unit: unit, currency: currency),
        statusCode: e.response?.statusCode ?? 0,
        error: e,
        stackTrace: e.stackTrace,
      );
      throw _handleDioException(e);
    } catch (e, stackTrace) {
      await _crashlytics.recordError(
        exception: e,
        stackTrace: stackTrace,
        reason: 'Unexpected error in getGoldPrice API call',
      );
      throw Exception('An unexpected error occurred: ${e.toString()}');
    }
  }

  /// Get current Silver price
  Future<MetalPriceModel> getSilverPrice({
    String unit = 'gram',
    String currency = 'INR',
  }) async {
    try {
      await _analytics.logEvent(
        name: 'api_call_attempt',
        parameters: {
          'endpoint': 'jewelry_silver_price',
          'method': 'GET',
          'unit': unit,
          'currency': currency,
        },
      );

      final response = await _dio.get(
        ApiEndpoints.jewelrySilverPrice(unit: unit, currency: currency),
      );

      if (response.statusCode == 200) {
        await _analytics.logEvent(
          name: 'api_call_success',
          parameters: {
            'endpoint': 'jewelry_silver_price',
            'status_code': response.statusCode,
          },
        );

        final data = response.data['data'] as Map<String, dynamic>;
        return MetalPriceModel.fromJson(data);
      } else {
        throw Exception('Failed to fetch silver price: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      await _crashlytics.recordApiError(
        endpoint: ApiEndpoints.jewelrySilverPrice(unit: unit, currency: currency),
        statusCode: e.response?.statusCode ?? 0,
        error: e,
        stackTrace: e.stackTrace,
      );
      throw _handleDioException(e);
    } catch (e, stackTrace) {
      await _crashlytics.recordError(
        exception: e,
        stackTrace: stackTrace,
        reason: 'Unexpected error in getSilverPrice API call',
      );
      throw Exception('An unexpected error occurred: ${e.toString()}');
    }
  }

  /// Get current prices for both Gold and Silver
  Future<AllPricesModel> getAllPrices({
    String unit = 'gram',
    String currency = 'INR',
  }) async {
    try {
      await _analytics.logEvent(
        name: 'api_call_attempt',
        parameters: {
          'endpoint': 'jewelry_all_prices',
          'method': 'GET',
          'unit': unit,
          'currency': currency,
        },
      );

      final response = await _dio.get(
        ApiEndpoints.jewelryAllPrices(unit: unit, currency: currency),
      );

      if (response.statusCode == 200) {
        await _analytics.logEvent(
          name: 'api_call_success',
          parameters: {
            'endpoint': 'jewelry_all_prices',
            'status_code': response.statusCode,
          },
        );

        final data = response.data['data'] as Map<String, dynamic>;
        return AllPricesModel.fromJson(data);
      } else {
        throw Exception('Failed to fetch metal prices: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      await _crashlytics.recordApiError(
        endpoint: ApiEndpoints.jewelryAllPrices(unit: unit, currency: currency),
        statusCode: e.response?.statusCode ?? 0,
        error: e,
        stackTrace: e.stackTrace,
      );
      throw _handleDioException(e);
    } catch (e, stackTrace) {
      await _crashlytics.recordError(
        exception: e,
        stackTrace: stackTrace,
        reason: 'Unexpected error in getAllPrices API call',
      );
      throw Exception('An unexpected error occurred: ${e.toString()}');
    }
  }

  /// Calculate jewelry valuation
  Future<JewelryValuationModel> calculateValuation(JewelryInput input) async {
    try {
      await _analytics.logEvent(
        name: 'api_call_attempt',
        parameters: {
          'endpoint': 'jewelry_calculate',
          'method': 'POST',
          'metal_type': input.metalType,
          'purity': input.purity,
        },
      );

      final response = await _dio.post(
        ApiEndpoints.jewelryCalculate,
        data: input.toJson(),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        await _analytics.logEvent(
          name: 'api_call_success',
          parameters: {
            'endpoint': 'jewelry_calculate',
            'status_code': response.statusCode,
          },
        );

        final data = response.data['data'] as Map<String, dynamic>;
        return JewelryValuationModel.fromJson(data);
      } else {
        throw Exception('Failed to calculate valuation: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      await _crashlytics.recordApiError(
        endpoint: ApiEndpoints.jewelryCalculate,
        statusCode: e.response?.statusCode ?? 0,
        error: e,
        stackTrace: e.stackTrace,
      );
      throw _handleDioException(e);
    } catch (e, stackTrace) {
      await _crashlytics.recordError(
        exception: e,
        stackTrace: stackTrace,
        reason: 'Unexpected error in calculateValuation API call',
      );
      throw Exception('An unexpected error occurred: ${e.toString()}');
    }
  }

  /// Get available purity options for a metal type
  Future<PurityOptionsResponse> getPurityOptions(String metalType) async {
    try {
      await _analytics.logEvent(
        name: 'api_call_attempt',
        parameters: {
          'endpoint': 'jewelry_purity_options',
          'method': 'GET',
          'metal_type': metalType,
        },
      );

      final response = await _dio.get(
        ApiEndpoints.jewelryPurityOptions(metalType),
      );

      if (response.statusCode == 200) {
        await _analytics.logEvent(
          name: 'api_call_success',
          parameters: {
            'endpoint': 'jewelry_purity_options',
            'status_code': response.statusCode,
          },
        );

        final data = response.data['data'] as Map<String, dynamic>;
        return PurityOptionsResponse.fromJson(data);
      } else {
        throw Exception('Failed to fetch purity options: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      await _crashlytics.recordApiError(
        endpoint: ApiEndpoints.jewelryPurityOptions(metalType),
        statusCode: e.response?.statusCode ?? 0,
        error: e,
        stackTrace: e.stackTrace,
      );
      throw _handleDioException(e);
    } catch (e, stackTrace) {
      await _crashlytics.recordError(
        exception: e,
        stackTrace: stackTrace,
        reason: 'Unexpected error in getPurityOptions API call',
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
            return 'Resource not found.';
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

