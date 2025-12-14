import 'package:dio/dio.dart';

import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/services/analytics_service.dart';
import '../../../../core/services/crashlytics_service.dart';
import '../../domain/models/dashboard_analytics_model.dart';

class DashboardApiService {
  final Dio _dio = ApiClient().dio;
  final AnalyticsService _analytics = AnalyticsService();
  final CrashlyticsService _crashlytics = CrashlyticsService();

  Future<DashboardAnalyticsModel> getDashboardAnalytics() async {
    try {
      await _analytics.logEvent(
        name: 'api_call_attempt',
        parameters: {
          'endpoint': 'dashboard_analytics',
          'method': 'GET',
        },
      );

      final response = await _dio.get(ApiEndpoints.dashboardAnalytics);

      if (response.statusCode == 200) {
        await _analytics.logEvent(
          name: 'api_call_success',
          parameters: {
            'endpoint': 'dashboard_analytics',
            'status_code': response.statusCode,
          },
        );

        final data = response.data['data'] as Map<String, dynamic>;
        return DashboardAnalyticsModel.fromJson(data);
      } else {
        throw Exception(
            'Failed to fetch dashboard analytics: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      await _crashlytics.recordApiError(
        endpoint: ApiEndpoints.dashboardAnalytics,
        statusCode: e.response?.statusCode ?? 0,
        error: e,
        stackTrace: e.stackTrace,
      );
      throw _handleDioException(e);
    } catch (e, stackTrace) {
      await _crashlytics.recordError(
        exception: e,
        stackTrace: stackTrace,
        reason: 'Unexpected error in getDashboardAnalytics API call',
      );
      throw Exception('An unexpected error occurred: ${e.toString()}');
    }
  }

  Exception _handleDioException(DioException exception) {
    final statusCode = exception.response?.statusCode;
    final message = exception.response?.data?['message']?.toString();
    return Exception(
      'Dashboard analytics request failed (${statusCode ?? 'unknown'}): ${message ?? exception.message}',
    );
  }
}


