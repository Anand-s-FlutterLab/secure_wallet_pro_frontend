import 'package:dio/dio.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/services/analytics_service.dart';
import '../../../../core/services/crashlytics_service.dart';
import '../../domain/models/bank_account_model.dart';

class BankAccountApiService {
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
          return 'Bank account not found.';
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

  /// Create a new bank account
  Future<BankAccount> createBankAccount(BankAccount account) async {
    try {
      await _analytics.logEvent(
        name: 'api_call_attempt',
        parameters: {
          'endpoint': 'bank_accounts_create',
          'method': 'POST',
          'bank_name': account.bankName,
        },
      );

      final response = await _dio.post(
        ApiEndpoints.bankAccountsBase,
        data: account.toJson(),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        await _analytics.logEvent(
          name: 'api_call_success',
          parameters: {
            'endpoint': 'bank_accounts_create',
            'status_code': response.statusCode,
          },
        );

        final data = response.data['data'] as Map<String, dynamic>;
        return BankAccount.fromJson(data);
      } else {
        throw Exception('Failed to create bank account: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      await _crashlytics.recordApiError(
        endpoint: ApiEndpoints.bankAccountsBase,
        statusCode: e.response?.statusCode ?? 0,
        error: e,
        stackTrace: e.stackTrace,
      );
      throw Exception(_handleDioException(e));
    } catch (e, stackTrace) {
      await _crashlytics.recordError(
        exception: e,
        stackTrace: stackTrace,
        reason: 'Unexpected error in createBankAccount API call',
      );
      throw Exception('An unexpected error occurred: ${e.toString()}');
    }
  }

  /// Get all bank accounts
  Future<List<BankAccount>> getBankAccounts({
    String? bankName,
    String? accountType,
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
          'endpoint': 'bank_accounts_list',
          'method': 'GET',
        },
      );

      final response = await _dio.get(
        ApiEndpoints.bankAccountsList(
          bankName: bankName,
          accountType: accountType,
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
            'endpoint': 'bank_accounts_list',
            'status_code': response.statusCode,
          },
        );

        final data = response.data['data'] as List;
        return data.map((item) => BankAccount.fromJson(item as Map<String, dynamic>)).toList();
      } else {
        throw Exception('Failed to fetch bank accounts: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      await _crashlytics.recordApiError(
        endpoint: ApiEndpoints.bankAccountsBase,
        statusCode: e.response?.statusCode ?? 0,
        error: e,
        stackTrace: e.stackTrace,
      );
      throw Exception(_handleDioException(e));
    } catch (e, stackTrace) {
      await _crashlytics.recordError(
        exception: e,
        stackTrace: stackTrace,
        reason: 'Unexpected error in getBankAccounts API call',
      );
      throw Exception('An unexpected error occurred: ${e.toString()}');
    }
  }

  /// Get bank accounts summary
  Future<BankAccountSummary> getBankAccountsSummary() async {
    try {
      await _analytics.logEvent(
        name: 'api_call_attempt',
        parameters: {
          'endpoint': 'bank_accounts_summary',
          'method': 'GET',
        },
      );

      final response = await _dio.get(ApiEndpoints.bankAccountsSummary);

      if (response.statusCode == 200) {
        await _analytics.logEvent(
          name: 'api_call_success',
          parameters: {
            'endpoint': 'bank_accounts_summary',
            'status_code': response.statusCode,
          },
        );

        final data = response.data['data'] as Map<String, dynamic>;
        return BankAccountSummary.fromJson(data);
      } else {
        throw Exception('Failed to fetch bank accounts summary: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      await _crashlytics.recordApiError(
        endpoint: ApiEndpoints.bankAccountsSummary,
        statusCode: e.response?.statusCode ?? 0,
        error: e,
        stackTrace: e.stackTrace,
      );
      throw Exception(_handleDioException(e));
    } catch (e, stackTrace) {
      await _crashlytics.recordError(
        exception: e,
        stackTrace: stackTrace,
        reason: 'Unexpected error in getBankAccountsSummary API call',
      );
      throw Exception('An unexpected error occurred: ${e.toString()}');
    }
  }

  /// Get a specific bank account by ID
  Future<BankAccount> getBankAccountById(String id) async {
    try {
      await _analytics.logEvent(
        name: 'api_call_attempt',
        parameters: {
          'endpoint': 'bank_accounts_get',
          'method': 'GET',
          'id': id,
        },
      );

      final response = await _dio.get(ApiEndpoints.bankAccountById(id));

      if (response.statusCode == 200) {
        await _analytics.logEvent(
          name: 'api_call_success',
          parameters: {
            'endpoint': 'bank_accounts_get',
            'status_code': response.statusCode,
          },
        );

        final data = response.data['data'] as Map<String, dynamic>;
        return BankAccount.fromJson(data);
      } else {
        throw Exception('Failed to fetch bank account: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      await _crashlytics.recordApiError(
        endpoint: ApiEndpoints.bankAccountById(id),
        statusCode: e.response?.statusCode ?? 0,
        error: e,
        stackTrace: e.stackTrace,
      );
      throw Exception(_handleDioException(e));
    } catch (e, stackTrace) {
      await _crashlytics.recordError(
        exception: e,
        stackTrace: stackTrace,
        reason: 'Unexpected error in getBankAccountById API call',
      );
      throw Exception('An unexpected error occurred: ${e.toString()}');
    }
  }

  /// Update a bank account
  Future<BankAccount> updateBankAccount(String id, Map<String, dynamic> updateData) async {
    try {
      await _analytics.logEvent(
        name: 'api_call_attempt',
        parameters: {
          'endpoint': 'bank_accounts_update',
          'method': 'PUT',
          'id': id,
        },
      );

      final response = await _dio.put(
        ApiEndpoints.bankAccountById(id),
        data: updateData,
      );

      if (response.statusCode == 200) {
        await _analytics.logEvent(
          name: 'api_call_success',
          parameters: {
            'endpoint': 'bank_accounts_update',
            'status_code': response.statusCode,
          },
        );

        final data = response.data['data'] as Map<String, dynamic>;
        return BankAccount.fromJson(data);
      } else {
        throw Exception('Failed to update bank account: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      await _crashlytics.recordApiError(
        endpoint: ApiEndpoints.bankAccountById(id),
        statusCode: e.response?.statusCode ?? 0,
        error: e,
        stackTrace: e.stackTrace,
      );
      throw Exception(_handleDioException(e));
    } catch (e, stackTrace) {
      await _crashlytics.recordError(
        exception: e,
        stackTrace: stackTrace,
        reason: 'Unexpected error in updateBankAccount API call',
      );
      throw Exception('An unexpected error occurred: ${e.toString()}');
    }
  }

  /// Delete a bank account
  Future<void> deleteBankAccount(String id) async {
    try {
      await _analytics.logEvent(
        name: 'api_call_attempt',
        parameters: {
          'endpoint': 'bank_accounts_delete',
          'method': 'DELETE',
          'id': id,
        },
      );

      final response = await _dio.delete(ApiEndpoints.bankAccountById(id));

      if (response.statusCode == 200) {
        await _analytics.logEvent(
          name: 'api_call_success',
          parameters: {
            'endpoint': 'bank_accounts_delete',
            'status_code': response.statusCode,
          },
        );
      } else {
        throw Exception('Failed to delete bank account: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      await _crashlytics.recordApiError(
        endpoint: ApiEndpoints.bankAccountById(id),
        statusCode: e.response?.statusCode ?? 0,
        error: e,
        stackTrace: e.stackTrace,
      );
      throw Exception(_handleDioException(e));
    } catch (e, stackTrace) {
      await _crashlytics.recordError(
        exception: e,
        stackTrace: stackTrace,
        reason: 'Unexpected error in deleteBankAccount API call',
      );
      throw Exception('An unexpected error occurred: ${e.toString()}');
    }
  }
}

