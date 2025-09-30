import 'package:dio/dio.dart';
import '../../../feature/auth/data/services/firebase_auth_service.dart';
import '../../services/crashlytics_service.dart';

class AuthInterceptor extends Interceptor {
  final FirebaseAuthService _authService = FirebaseAuthService();
  final CrashlyticsService _crashlytics = CrashlyticsService();

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    try {
      // Get the current user's ID token
      final String? idToken = await _authService.getCurrentUserIdToken();
      
      if (idToken != null) {
        // Add the token to the Authorization header
        options.headers['Authorization'] = 'Bearer $idToken';
        print("🔐 Added Authorization token to request: ${options.method} ${options.uri}");
      } else {
        print("⚠️ No ID token available for request: ${options.method} ${options.uri}");
      }
    } catch (e, stackTrace) {
      print("❌ Error getting ID token: $e");
      // Report authentication errors to Crashlytics
      _crashlytics.recordAuthError(
        operation: 'get_id_token',
        error: e,
        stackTrace: stackTrace,
      );
    }
    
    return handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    // Handle token-related errors
    if (err.response?.statusCode == 401) {
      print("🔒 Unauthorized request - token may be expired or invalid");
      // Report API authentication errors to Crashlytics
      _crashlytics.recordApiError(
        endpoint: err.requestOptions.uri.toString(),
        statusCode: 401,
        error: err,
        stackTrace: err.stackTrace,
      );
      // You could implement token refresh logic here if needed
    } else {
      // Report other API errors
      _crashlytics.recordApiError(
        endpoint: err.requestOptions.uri.toString(),
        statusCode: err.response?.statusCode ?? 0,
        error: err,
        stackTrace: err.stackTrace,
      );
    }
    
    return handler.next(err);
  }
}
