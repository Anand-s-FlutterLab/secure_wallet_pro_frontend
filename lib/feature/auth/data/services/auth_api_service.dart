import 'package:dio/dio.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/services/analytics_service.dart';
import '../../../../core/services/crashlytics_service.dart';

class AuthApiService {
  final Dio _dio = ApiClient().dio;
  final AnalyticsService _analytics = AnalyticsService();
  final CrashlyticsService _crashlytics = CrashlyticsService();

  /// Verify 2FA code
  /// The AuthInterceptor will automatically add the Firebase ID token to the request
  Future<Map<String, dynamic>> verify2FA(
    String code,
    String deviceId,
    Map<String, String> deviceInfo,
  ) async {
    try {
      // Log API call attempt
      await _analytics.logEvent(
        name: 'api_call_attempt',
        parameters: {
          'endpoint': 'verify_2fa',
          'method': 'POST',
        },
      );

      final response = await _dio.post(
        ApiEndpoints.verify2FA,
        data: {
          'code': code,
          'deviceId': deviceId,
          'deviceInfo': deviceInfo,
        },
      );

      if (response.statusCode == 200) {
        // Log successful API call
        await _analytics.logEvent(
          name: 'api_call_success',
          parameters: {
            'endpoint': 'verify_2fa',
            'status_code': response.statusCode,
          },
        );
        return response.data as Map<String, dynamic>;
      } else {
        throw Exception('Failed to verify 2FA code: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      // Report API error to Crashlytics
      await _crashlytics.recordApiError(
        endpoint: ApiEndpoints.verify2FA,
        statusCode: e.response?.statusCode ?? 0,
        error: e,
        stackTrace: e.stackTrace,
      );
      throw _handleDioException(e);
    } catch (e, stackTrace) {
      // Report unexpected error to Crashlytics
      await _crashlytics.recordError(
        exception: e,
        stackTrace: stackTrace,
        reason: 'Unexpected error in verify2FA API call',
      );
      throw Exception('An unexpected error occurred: ${e.toString()}');
    }
  }

  /// Login with email and password
  /// The AuthInterceptor will automatically add the Firebase ID token to the request
  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final response = await _dio.post(
        ApiEndpoints.login,
        data: {
          'email': email,
          'password': password,
        },
      );

      if (response.statusCode == 200) {
        return response.data as Map<String, dynamic>;
      } else {
        throw Exception('Failed to login: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      throw _handleDioException(e);
    } catch (e) {
      throw Exception('An unexpected error occurred: ${e.toString()}');
    }
  }

  /// Register new user
  /// The AuthInterceptor will automatically add the Firebase ID token to the request
  Future<Map<String, dynamic>> register(String email, String password) async {
    try {
      final response = await _dio.post(
        ApiEndpoints.register,
        data: {
          'email': email,
          'password': password,
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return response.data as Map<String, dynamic>;
      } else {
        throw Exception('Failed to register: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      throw _handleDioException(e);
    } catch (e) {
      throw Exception('An unexpected error occurred: ${e.toString()}');
    }
  }

  /// Forgot password
  /// The AuthInterceptor will automatically add the Firebase ID token to the request
  Future<Map<String, dynamic>> forgotPassword(String email) async {
    try {
      final response = await _dio.post(
        ApiEndpoints.forgotPassword,
        data: {
          'email': email,
        },
      );

      if (response.statusCode == 200) {
        return response.data as Map<String, dynamic>;
      } else {
        throw Exception('Failed to send forgot password request: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      throw _handleDioException(e);
    } catch (e) {
      throw Exception('An unexpected error occurred: ${e.toString()}');
    }
  }

  /// Verify OTP
  /// The AuthInterceptor will automatically add the Firebase ID token to the request
  Future<Map<String, dynamic>> verifyOtp(String otp) async {
    try {
      final response = await _dio.post(
        ApiEndpoints.verifyOtp,
        data: {
          'otp': otp,
        },
      );

      if (response.statusCode == 200) {
        return response.data as Map<String, dynamic>;
      } else {
        throw Exception('Failed to verify OTP: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      throw _handleDioException(e);
    } catch (e) {
      throw Exception('An unexpected error occurred: ${e.toString()}');
    }
  }

  /// Register HMAC secret with backend
  /// Server generates the HMAC secret and returns it (single source of truth)
  /// Client NEVER generates keys - always receives from server
  Future<Map<String, dynamic>> registerHmacSecret({
    required String userId,
    required String deviceId,
    required Map<String, String> deviceInfo,
  }) async {
    try {
      // Log API call attempt
      await _analytics.logEvent(
        name: 'api_call_attempt',
        parameters: {
          'endpoint': 'register_hmac_secret',
          'method': 'POST',
        },
      );

      final response = await _dio.post(
        ApiEndpoints.registerHmacSecret,
        data: {
          'userId': userId,
          'deviceId': deviceId,
          'deviceInfo': deviceInfo,  // Added deviceInfo, removed encryptedSecret
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        // Log successful API call
        await _analytics.logEvent(
          name: 'api_call_success',
          parameters: {
            'endpoint': 'register_hmac_secret',
            'status_code': response.statusCode,
          },
        );
        return response.data as Map<String, dynamic>;
      } else {
        throw Exception('Failed to register HMAC secret: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      // Report API error to Crashlytics
      await _crashlytics.recordApiError(
        endpoint: ApiEndpoints.registerHmacSecret,
        statusCode: e.response?.statusCode ?? 0,
        error: e,
        stackTrace: e.stackTrace,
      );
      throw _handleDioException(e);
    } catch (e, stackTrace) {
      // Report unexpected error to Crashlytics
      await _crashlytics.recordError(
        exception: e,
        stackTrace: stackTrace,
        reason: 'Unexpected error in registerHmacSecret API call',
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
            return 'Service not found. Please try again later.';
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
