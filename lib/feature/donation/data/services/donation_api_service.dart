import 'package:dio/dio.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/services/analytics_service.dart';
import '../../../../core/services/crashlytics_service.dart';
import '../../domain/models/donation_model.dart';
import '../../domain/models/salary_settings_model.dart';
import '../../domain/models/monthly_contribution_model.dart';
import '../../domain/models/donation_summary_model.dart';

class DonationApiService {
  final Dio _dio = ApiClient().dio;
  final AnalyticsService _analytics = AnalyticsService();
  final CrashlyticsService _crashlytics = CrashlyticsService();

  Future<DonationSummaryModel> getDonationSummary() async {
    try {
      await _analytics.logEvent(
        name: 'api_call_attempt',
        parameters: {
          'endpoint': 'donation_summary',
          'method': 'GET',
        },
      );

      final response = await _dio.get(ApiEndpoints.donationSummary);

      if (response.statusCode == 200) {
        await _analytics.logEvent(
          name: 'api_call_success',
          parameters: {
            'endpoint': 'donation_summary',
            'status_code': response.statusCode,
          },
        );
        
        final data = response.data['data'] as Map<String, dynamic>;
        return DonationSummaryModel.fromJson(data);
      } else {
        throw Exception('Failed to fetch donation summary: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      await _crashlytics.recordApiError(
        endpoint: ApiEndpoints.donationSummary,
        statusCode: e.response?.statusCode ?? 0,
        error: e,
        stackTrace: e.stackTrace,
      );
      throw _handleDioException(e);
    } catch (e, stackTrace) {
      await _crashlytics.recordError(
        exception: e,
        stackTrace: stackTrace,
        reason: 'Unexpected error in getDonationSummary API call',
      );
      throw Exception('An unexpected error occurred: ${e.toString()}');
    }
  }

  Future<List<DonationModel>> getDonations({
    int? limit,
    int? offset,
    String? startDate,
    String? endDate,
    String? donationType,
  }) async {
    try {
      await _analytics.logEvent(
        name: 'api_call_attempt',
        parameters: {
          'endpoint': 'donation_list',
          'method': 'GET',
        },
      );

      final endpoint = ApiEndpoints.donationList(
        limit: limit,
        offset: offset,
        startDate: startDate,
        endDate: endDate,
        donationType: donationType,
      );

      final response = await _dio.get(endpoint);

      if (response.statusCode == 200) {
        await _analytics.logEvent(
          name: 'api_call_success',
          parameters: {
            'endpoint': 'donation_list',
            'status_code': response.statusCode,
          },
        );
        
        final data = response.data['data'] as Map<String, dynamic>;
        final donations = data['donations'] as List;
        return donations
            .map((donation) => DonationModel.fromJson(donation as Map<String, dynamic>))
            .toList();
      } else {
        throw Exception('Failed to fetch donations: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      await _crashlytics.recordApiError(
        endpoint: ApiEndpoints.donationBase,
        statusCode: e.response?.statusCode ?? 0,
        error: e,
        stackTrace: e.stackTrace,
      );
      throw _handleDioException(e);
    } catch (e, stackTrace) {
      await _crashlytics.recordError(
        exception: e,
        stackTrace: stackTrace,
        reason: 'Unexpected error in getDonations API call',
      );
      throw Exception('An unexpected error occurred: ${e.toString()}');
    }
  }

  Future<DonationModel> getDonationById(String id) async {
    try {
      await _analytics.logEvent(
        name: 'api_call_attempt',
        parameters: {
          'endpoint': 'donation_details',
          'method': 'GET',
          'donation_id': id,
        },
      );

      final response = await _dio.get(ApiEndpoints.donationById(id));

      if (response.statusCode == 200) {
        await _analytics.logEvent(
          name: 'api_call_success',
          parameters: {
            'endpoint': 'donation_details',
            'status_code': response.statusCode,
          },
        );
        
        final data = response.data['data'] as Map<String, dynamic>;
        return DonationModel.fromJson(data);
      } else {
        throw Exception('Failed to fetch donation: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      await _crashlytics.recordApiError(
        endpoint: ApiEndpoints.donationById(id),
        statusCode: e.response?.statusCode ?? 0,
        error: e,
        stackTrace: e.stackTrace,
      );
      throw _handleDioException(e);
    } catch (e, stackTrace) {
      await _crashlytics.recordError(
        exception: e,
        stackTrace: stackTrace,
        reason: 'Unexpected error in getDonationById API call',
      );
      throw Exception('An unexpected error occurred: ${e.toString()}');
    }
  }

  Future<DonationModel> createDonation(DonationModel donation) async {
    try {
      await _analytics.logEvent(
        name: 'api_call_attempt',
        parameters: {
          'endpoint': 'donation_create',
          'method': 'POST',
        },
      );

      final response = await _dio.post(
        ApiEndpoints.donationBase,
        data: donation.toJson(),
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        await _analytics.logEvent(
          name: 'api_call_success',
          parameters: {
            'endpoint': 'donation_create',
            'status_code': response.statusCode,
          },
        );
        
        final data = response.data['data'] as Map<String, dynamic>;
        return DonationModel.fromJson(data);
      } else {
        throw Exception('Failed to create donation: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      await _crashlytics.recordApiError(
        endpoint: ApiEndpoints.donationBase,
        statusCode: e.response?.statusCode ?? 0,
        error: e,
        stackTrace: e.stackTrace,
      );
      throw _handleDioException(e);
    } catch (e, stackTrace) {
      await _crashlytics.recordError(
        exception: e,
        stackTrace: stackTrace,
        reason: 'Unexpected error in createDonation API call',
      );
      throw Exception('An unexpected error occurred: ${e.toString()}');
    }
  }

  Future<DonationModel> updateDonation(String id, Map<String, dynamic> updateData) async {
    try {
      await _analytics.logEvent(
        name: 'api_call_attempt',
        parameters: {
          'endpoint': 'donation_update',
          'method': 'PUT',
          'donation_id': id,
        },
      );

      final response = await _dio.put(
        ApiEndpoints.donationById(id),
        data: updateData,
      );

      if (response.statusCode == 200) {
        await _analytics.logEvent(
          name: 'api_call_success',
          parameters: {
            'endpoint': 'donation_update',
            'status_code': response.statusCode,
          },
        );
        
        final data = response.data['data'] as Map<String, dynamic>;
        return DonationModel.fromJson(data);
      } else {
        throw Exception('Failed to update donation: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      await _crashlytics.recordApiError(
        endpoint: ApiEndpoints.donationById(id),
        statusCode: e.response?.statusCode ?? 0,
        error: e,
        stackTrace: e.stackTrace,
      );
      throw _handleDioException(e);
    } catch (e, stackTrace) {
      await _crashlytics.recordError(
        exception: e,
        stackTrace: stackTrace,
        reason: 'Unexpected error in updateDonation API call',
      );
      throw Exception('An unexpected error occurred: ${e.toString()}');
    }
  }

  Future<void> deleteDonation(String id) async {
    try {
      await _analytics.logEvent(
        name: 'api_call_attempt',
        parameters: {
          'endpoint': 'donation_delete',
          'method': 'DELETE',
          'donation_id': id,
        },
      );

      final response = await _dio.delete(ApiEndpoints.donationById(id));

      if (response.statusCode == 200) {
        await _analytics.logEvent(
          name: 'api_call_success',
          parameters: {
            'endpoint': 'donation_delete',
            'status_code': response.statusCode,
          },
        );
      } else {
        throw Exception('Failed to delete donation: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      await _crashlytics.recordApiError(
        endpoint: ApiEndpoints.donationById(id),
        statusCode: e.response?.statusCode ?? 0,
        error: e,
        stackTrace: e.stackTrace,
      );
      throw _handleDioException(e);
    } catch (e, stackTrace) {
      await _crashlytics.recordError(
        exception: e,
        stackTrace: stackTrace,
        reason: 'Unexpected error in deleteDonation API call',
      );
      throw Exception('An unexpected error occurred: ${e.toString()}');
    }
  }

  Future<SalarySettingsModel> setSalarySettings(SalarySettingsModel settings) async {
    try {
      await _analytics.logEvent(
        name: 'api_call_attempt',
        parameters: {
          'endpoint': 'salary_settings',
          'method': 'POST',
        },
      );

      final response = await _dio.post(
        ApiEndpoints.donationSalarySettings,
        data: settings.toJson(),
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        await _analytics.logEvent(
          name: 'api_call_success',
          parameters: {
            'endpoint': 'salary_settings',
            'status_code': response.statusCode,
          },
        );
        
        final data = response.data['data'] as Map<String, dynamic>;
        return SalarySettingsModel.fromJson(data);
      } else {
        throw Exception('Failed to save salary settings: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      await _crashlytics.recordApiError(
        endpoint: ApiEndpoints.donationSalarySettings,
        statusCode: e.response?.statusCode ?? 0,
        error: e,
        stackTrace: e.stackTrace,
      );
      throw _handleDioException(e);
    } catch (e, stackTrace) {
      await _crashlytics.recordError(
        exception: e,
        stackTrace: stackTrace,
        reason: 'Unexpected error in setSalarySettings API call',
      );
      throw Exception('An unexpected error occurred: ${e.toString()}');
    }
  }

  Future<SalarySettingsModel?> getSalarySettings() async {
    try {
      await _analytics.logEvent(
        name: 'api_call_attempt',
        parameters: {
          'endpoint': 'salary_settings_get',
          'method': 'GET',
        },
      );

      final response = await _dio.get(ApiEndpoints.donationSalarySettings);

      if (response.statusCode == 200) {
        await _analytics.logEvent(
          name: 'api_call_success',
          parameters: {
            'endpoint': 'salary_settings_get',
            'status_code': response.statusCode,
          },
        );
        
        final data = response.data['data'] as Map<String, dynamic>?;
        if (data == null) return null;
        return SalarySettingsModel.fromJson(data);
      } else {
        throw Exception('Failed to fetch salary settings: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      await _crashlytics.recordApiError(
        endpoint: ApiEndpoints.donationSalarySettings,
        statusCode: e.response?.statusCode ?? 0,
        error: e,
        stackTrace: e.stackTrace,
      );
      throw _handleDioException(e);
    } catch (e, stackTrace) {
      await _crashlytics.recordError(
        exception: e,
        stackTrace: stackTrace,
        reason: 'Unexpected error in getSalarySettings API call',
      );
      throw Exception('An unexpected error occurred: ${e.toString()}');
    }
  }

  Future<List<MonthlyContributionModel>> getMonthlyContributions({
    String? startDate,
    String? endDate,
    bool? includeContributed,
  }) async {
    try {
      await _analytics.logEvent(
        name: 'api_call_attempt',
        parameters: {
          'endpoint': 'monthly_contributions',
          'method': 'GET',
        },
      );

      final endpoint = ApiEndpoints.monthlyContributionsList(
        startDate: startDate,
        endDate: endDate,
        includeContributed: includeContributed,
      );

      final response = await _dio.get(endpoint);

      if (response.statusCode == 200) {
        await _analytics.logEvent(
          name: 'api_call_success',
          parameters: {
            'endpoint': 'monthly_contributions',
            'status_code': response.statusCode,
          },
        );
        
        final data = response.data['data'] as Map<String, dynamic>;
        final contributions = data['contributions'] as List;
        return contributions
            .map((contribution) => MonthlyContributionModel.fromJson(contribution as Map<String, dynamic>))
            .toList();
      } else {
        throw Exception('Failed to fetch monthly contributions: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      await _crashlytics.recordApiError(
        endpoint: ApiEndpoints.donationMonthlyContributions,
        statusCode: e.response?.statusCode ?? 0,
        error: e,
        stackTrace: e.stackTrace,
      );
      throw _handleDioException(e);
    } catch (e, stackTrace) {
      await _crashlytics.recordError(
        exception: e,
        stackTrace: stackTrace,
        reason: 'Unexpected error in getMonthlyContributions API call',
      );
      throw Exception('An unexpected error occurred: ${e.toString()}');
    }
  }

  Future<int> generateMonthlyContributions({
    String? startDate,
    String? endDate,
  }) async {
    try {
      await _analytics.logEvent(
        name: 'api_call_attempt',
        parameters: {
          'endpoint': 'generate_contributions',
          'method': 'POST',
        },
      );

      final response = await _dio.post(
        ApiEndpoints.donationGenerateContributions,
        data: {
          'startDate': startDate,
          'endDate': endDate,
        },
      );

      if (response.statusCode == 200) {
        await _analytics.logEvent(
          name: 'api_call_success',
          parameters: {
            'endpoint': 'generate_contributions',
            'status_code': response.statusCode,
          },
        );
        
        final data = response.data['data'] as Map<String, dynamic>;
        return data['count'] as int? ?? 0;
      } else {
        throw Exception('Failed to generate monthly contributions: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      await _crashlytics.recordApiError(
        endpoint: ApiEndpoints.donationGenerateContributions,
        statusCode: e.response?.statusCode ?? 0,
        error: e,
        stackTrace: e.stackTrace,
      );
      throw _handleDioException(e);
    } catch (e, stackTrace) {
      await _crashlytics.recordError(
        exception: e,
        stackTrace: stackTrace,
        reason: 'Unexpected error in generateMonthlyContributions API call',
      );
      throw Exception('An unexpected error occurred: ${e.toString()}');
    }
  }

  DioException _handleDioException(DioException e) {
    if (e.response != null) {
      final statusCode = e.response!.statusCode;
      final message = e.response!.data?['message'] ?? e.message ?? 'Unknown error';
      
      switch (statusCode) {
        case 400:
          return DioException(
            requestOptions: e.requestOptions,
            response: e.response,
            type: DioExceptionType.badResponse,
            error: 'Bad Request: $message',
          );
        case 401:
          return DioException(
            requestOptions: e.requestOptions,
            response: e.response,
            type: DioExceptionType.badResponse,
            error: 'Unauthorized: $message',
          );
        case 404:
          return DioException(
            requestOptions: e.requestOptions,
            response: e.response,
            type: DioExceptionType.badResponse,
            error: 'Not Found: $message',
          );
        case 500:
          return DioException(
            requestOptions: e.requestOptions,
            response: e.response,
            type: DioExceptionType.badResponse,
            error: 'Server Error: $message',
          );
        default:
          return DioException(
            requestOptions: e.requestOptions,
            response: e.response,
            type: DioExceptionType.badResponse,
            error: 'Error $statusCode: $message',
          );
      }
    }
    return e;
  }
}

