import 'package:dio/dio.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/services/analytics_service.dart';
import '../../../../core/services/crashlytics_service.dart';
import '../../domain/models/rd_model.dart';
import '../../domain/models/rd_summary_model.dart';

class RDApiService {
  final Dio _dio = ApiClient().dio;
  final AnalyticsService _analytics = AnalyticsService();
  final CrashlyticsService _crashlytics = CrashlyticsService();

  Future<RDSummaryModel> getRDSummary() async {
    try {
      await _analytics.logEvent(
        name: 'api_call_attempt',
        parameters: {
          'endpoint': 'rd_summary',
          'method': 'GET',
        },
      );

      final response = await _dio.get(ApiEndpoints.rdSummary);

      if (response.statusCode == 200) {
        await _analytics.logEvent(
          name: 'api_call_success',
          parameters: {
            'endpoint': 'rd_summary',
            'status_code': response.statusCode,
          },
        );
        
        final data = response.data['data'] as Map<String, dynamic>;
        return RDSummaryModel.fromJson(data);
      } else {
        throw Exception('Failed to fetch RD summary: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      await _crashlytics.recordApiError(
        endpoint: ApiEndpoints.rdSummary,
        statusCode: e.response?.statusCode ?? 0,
        error: e,
        stackTrace: e.stackTrace,
      );
      throw _handleDioException(e);
    } catch (e, stackTrace) {
      await _crashlytics.recordError(
        exception: e,
        stackTrace: stackTrace,
        reason: 'Unexpected error in getRDSummary API call',
      );
      throw Exception('An unexpected error occurred: ${e.toString()}');
    }
  }

  Future<RDListResponse> getRDList({
    String? status,
    int limit = 10,
    int offset = 0,
    String sortBy = 'created_at',
    String sortOrder = 'DESC',
    String? bankName,
    int? tenureMonths,
    int? maturityMonth,
  }) async {
    try {
      await _analytics.logEvent(
        name: 'api_call_attempt',
        parameters: {
          'endpoint': 'rd_list',
          'method': 'GET',
          'limit': limit,
          'offset': offset,
        },
      );

      final endpoint = ApiEndpoints.rdList(
        status: status,
        limit: limit,
        offset: offset,
        sortBy: sortBy,
        sortOrder: sortOrder,
        bankName: bankName,
        tenureMonths: tenureMonths,
        maturityMonth: maturityMonth,
      );

      final response = await _dio.get(endpoint);

      if (response.statusCode == 200) {
        await _analytics.logEvent(
          name: 'api_call_success',
          parameters: {
            'endpoint': 'rd_list',
            'status_code': response.statusCode,
            'total_rds': response.data['data']['total'],
          },
        );
        
        final data = response.data['data'] as Map<String, dynamic>;
        return RDListResponse.fromJson(data);
      } else {
        throw Exception('Failed to fetch RD list: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      await _crashlytics.recordApiError(
        endpoint: ApiEndpoints.rdBase,
        statusCode: e.response?.statusCode ?? 0,
        error: e,
        stackTrace: e.stackTrace,
      );
      throw _handleDioException(e);
    } catch (e, stackTrace) {
      await _crashlytics.recordError(
        exception: e,
        stackTrace: stackTrace,
        reason: 'Unexpected error in getRDList API call',
      );
      throw Exception('An unexpected error occurred: ${e.toString()}');
    }
  }

  Future<RDModel> getRDDetails(String id) async {
    try {
      await _analytics.logEvent(
        name: 'api_call_attempt',
        parameters: {
          'endpoint': 'rd_details',
          'method': 'GET',
          'rd_id': id,
        },
      );

      final response = await _dio.get(ApiEndpoints.rdById(id));

      if (response.statusCode == 200) {
        await _analytics.logEvent(
          name: 'api_call_success',
          parameters: {
            'endpoint': 'rd_details',
            'status_code': response.statusCode,
          },
        );
        
        final data = response.data['data'] as Map<String, dynamic>;
        return RDModel.fromJson(data);
      } else {
        throw Exception('Failed to fetch RD details: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      await _crashlytics.recordApiError(
        endpoint: ApiEndpoints.rdById(id),
        statusCode: e.response?.statusCode ?? 0,
        error: e,
        stackTrace: e.stackTrace,
      );
      throw _handleDioException(e);
    } catch (e, stackTrace) {
      await _crashlytics.recordError(
        exception: e,
        stackTrace: stackTrace,
        reason: 'Unexpected error in getRDDetails API call',
      );
      throw Exception('An unexpected error occurred: ${e.toString()}');
    }
  }

  Future<RDModel> createRDWithFiles({
    required String investmentName,
    required String bankName,
    required String branchName,
    required String ifscCode,
    required String rdNumber,
    required String certificateNumber,
    required double installmentAmount,
    required String frequency,
    required int tenureMonths,
    required double interestRate,
    required String compoundingFrequency,
    required String startDate,
    required double maturityAmount,
    required String nomineeName,
    String? nomineeRelationship,
    required bool autoRenewal,
    String? specialInstructions,
    required bool prematureWithdrawalAllowed,
    double? penaltyRate,
    int? minTenureForPremature,
    dynamic files,
  }) async {
    try {
      await _analytics.logEvent(
        name: 'api_call_attempt',
        parameters: {
          'endpoint': 'create_rd_with_files',
          'method': 'POST',
          'has_files': files != null && files.isNotEmpty,
        },
      );

      final formData = FormData.fromMap({
        'investmentName': investmentName,
        'bankName': bankName,
        'branchName': branchName,
        'ifscCode': ifscCode,
        'rdNumber': rdNumber,
        'certificateNumber': certificateNumber,
        'installmentAmount': installmentAmount,
        'frequency': frequency,
        'tenureMonths': tenureMonths,
        'interestRate': interestRate,
        'compoundingFrequency': compoundingFrequency,
        'startDate': startDate,
        'maturityAmount': maturityAmount,
        'nomineeName': nomineeName,
        if (nomineeRelationship != null) 'nomineeRelationship': nomineeRelationship,
        'autoRenewal': autoRenewal,
        'prematureWithdrawalAllowed': prematureWithdrawalAllowed,
        if (penaltyRate != null) 'penaltyRate': penaltyRate,
        if (minTenureForPremature != null) 'minTenureForPremature': minTenureForPremature,
        if (specialInstructions != null) 'specialInstructions': specialInstructions,
        if (files != null && files.isNotEmpty) 'files': files,
      });

      final response = await _dio.post(
        ApiEndpoints.rdWithFiles,
        data: formData,
        options: Options(
          headers: {
            'Content-Type': 'multipart/form-data',
          },
        ),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        await _analytics.logEvent(
          name: 'api_call_success',
          parameters: {
            'endpoint': 'create_rd_with_files',
            'status_code': response.statusCode,
          },
        );
        
        final data = response.data['data'] as Map<String, dynamic>;
        return RDModel.fromJson(data);
      } else {
        throw Exception('Failed to create RD: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      await _crashlytics.recordApiError(
        endpoint: ApiEndpoints.rdWithFiles,
        statusCode: e.response?.statusCode ?? 0,
        error: e,
        stackTrace: e.stackTrace,
      );
      throw _handleDioException(e);
    } catch (e, stackTrace) {
      await _crashlytics.recordError(
        exception: e,
        stackTrace: stackTrace,
        reason: 'Unexpected error in createRDWithFiles API call',
      );
      throw Exception('An unexpected error occurred: ${e.toString()}');
    }
  }

  Future<RDModel> updateRD(String id, Map<String, dynamic> data) async {
    try {
      await _analytics.logEvent(
        name: 'api_call_attempt',
        parameters: {
          'endpoint': 'update_rd',
          'method': 'PUT',
          'rd_id': id,
        },
      );

      final response = await _dio.put(
        ApiEndpoints.rdById(id),
        data: data,
      );

      if (response.statusCode == 200) {
        await _analytics.logEvent(
          name: 'api_call_success',
          parameters: {
            'endpoint': 'update_rd',
            'status_code': response.statusCode,
          },
        );
        
        final responseData = response.data['data'] as Map<String, dynamic>;
        return RDModel.fromJson(responseData);
      } else {
        throw Exception('Failed to update RD: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      await _crashlytics.recordApiError(
        endpoint: ApiEndpoints.rdById(id),
        statusCode: e.response?.statusCode ?? 0,
        error: e,
        stackTrace: e.stackTrace,
      );
      throw _handleDioException(e);
    } catch (e, stackTrace) {
      await _crashlytics.recordError(
        exception: e,
        stackTrace: stackTrace,
        reason: 'Unexpected error in updateRD API call',
      );
      throw Exception('An unexpected error occurred: ${e.toString()}');
    }
  }

  Future<RDModel> updateRDWithFiles({
    required String id,
    String? investmentName,
    String? bankName,
    String? branchName,
    String? ifscCode,
    String? rdNumber,
    String? certificateNumber,
    double? installmentAmount,
    String? frequency,
    int? tenureMonths,
    double? interestRate,
    String? compoundingFrequency,
    String? startDate,
    double? maturityAmount,
    String? nomineeName,
    String? nomineeRelationship,
    bool? autoRenewal,
    bool? prematureWithdrawalAllowed,
    double? penaltyRate,
    int? minTenureForPremature,
    String? specialInstructions,
    List<MultipartFile>? files,
  }) async {
    try {
      await _analytics.logEvent(
        name: 'api_call_attempt',
        parameters: {
          'endpoint': 'update_rd_with_files',
          'method': 'PUT',
          'rd_id': id,
          'has_files': files != null && files.isNotEmpty,
        },
      );

      final formData = FormData.fromMap({
        if (investmentName != null) 'investmentName': investmentName,
        if (bankName != null) 'bankName': bankName,
        if (branchName != null) 'branchName': branchName,
        if (ifscCode != null) 'ifscCode': ifscCode,
        if (rdNumber != null) 'rdNumber': rdNumber,
        if (certificateNumber != null) 'certificateNumber': certificateNumber,
        if (installmentAmount != null) 'installmentAmount': installmentAmount,
        if (frequency != null) 'frequency': frequency,
        if (tenureMonths != null) 'tenureMonths': tenureMonths,
        if (interestRate != null) 'interestRate': interestRate,
        if (compoundingFrequency != null) 'compoundingFrequency': compoundingFrequency,
        if (startDate != null) 'startDate': startDate,
        if (maturityAmount != null) 'maturityAmount': maturityAmount,
        if (nomineeName != null) 'nomineeName': nomineeName,
        if (nomineeRelationship != null) 'nomineeRelationship': nomineeRelationship,
        if (autoRenewal != null) 'autoRenewal': autoRenewal,
        if (prematureWithdrawalAllowed != null) 'prematureWithdrawalAllowed': prematureWithdrawalAllowed,
        if (penaltyRate != null) 'penaltyRate': penaltyRate,
        if (minTenureForPremature != null) 'minTenureForPremature': minTenureForPremature,
        if (specialInstructions != null) 'specialInstructions': specialInstructions,
        if (files != null && files.isNotEmpty) 'files': files,
      });

      final response = await _dio.put(
        ApiEndpoints.rdByIdWithFiles(id),
        data: formData,
        options: Options(
          headers: {
            'Content-Type': 'multipart/form-data',
          },
        ),
      );

      if (response.statusCode == 200) {
        await _analytics.logEvent(
          name: 'api_call_success',
          parameters: {
            'endpoint': 'update_rd_with_files',
            'status_code': response.statusCode,
          },
        );
        
        final data = response.data['data'] as Map<String, dynamic>;
        return RDModel.fromJson(data);
      } else {
        throw Exception('Failed to update RD: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      await _crashlytics.recordApiError(
        endpoint: ApiEndpoints.rdByIdWithFiles(id),
        statusCode: e.response?.statusCode ?? 0,
        error: e,
        stackTrace: e.stackTrace,
      );
      throw _handleDioException(e);
    } catch (e, stackTrace) {
      await _crashlytics.recordError(
        exception: e,
        stackTrace: stackTrace,
        reason: 'Unexpected error in updateRDWithFiles API call',
      );
      throw Exception('An unexpected error occurred: ${e.toString()}');
    }
  }

  Future<void> deleteRD(String id) async {
    try {
      await _analytics.logEvent(
        name: 'api_call_attempt',
        parameters: {
          'endpoint': 'delete_rd',
          'method': 'DELETE',
          'rd_id': id,
        },
      );

      final response = await _dio.delete(ApiEndpoints.rdById(id));

      if (response.statusCode == 200 || response.statusCode == 204) {
        await _analytics.logEvent(
          name: 'api_call_success',
          parameters: {
            'endpoint': 'delete_rd',
            'status_code': response.statusCode,
          },
        );
      } else {
        throw Exception('Failed to delete RD: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      await _crashlytics.recordApiError(
        endpoint: ApiEndpoints.rdById(id),
        statusCode: e.response?.statusCode ?? 0,
        error: e,
        stackTrace: e.stackTrace,
      );
      throw _handleDioException(e);
    } catch (e, stackTrace) {
      await _crashlytics.recordError(
        exception: e,
        stackTrace: stackTrace,
        reason: 'Unexpected error in deleteRD API call',
      );
      throw Exception('An unexpected error occurred: ${e.toString()}');
    }
  }

  Future<List<Map<String, dynamic>>> getInstallments(
    String rdId, {
    String? status,
    int limit = 50,
    int offset = 0,
  }) async {
    try {
      await _analytics.logEvent(
        name: 'api_call_attempt',
        parameters: {
          'endpoint': 'rd_installments_list',
          'method': 'GET',
          'rd_id': rdId,
        },
      );

      final queryParams = <String, dynamic>{};
      if (status != null) queryParams['status'] = status;
      queryParams['limit'] = limit;
      queryParams['offset'] = offset;

      final endpoint = queryParams.isEmpty
          ? ApiEndpoints.rdInstallments(rdId)
          : '${ApiEndpoints.rdInstallments(rdId)}?${queryParams.entries.map((e) => '${e.key}=${e.value}').join('&')}';

      final response = await _dio.get(endpoint);

      if (response.statusCode == 200) {
        await _analytics.logEvent(
          name: 'api_call_success',
          parameters: {
            'endpoint': 'rd_installments_list',
            'status_code': response.statusCode,
            'installment_count': response.data['data']?['installments']?.length ?? 0,
          },
        );
        
        final data = response.data['data'] as Map<String, dynamic>;
        final installments = data['installments'] as List;
        return installments.map((item) => Map<String, dynamic>.from(item)).toList();
      } else {
        throw Exception('Failed to fetch installments: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      await _crashlytics.recordApiError(
        endpoint: ApiEndpoints.rdInstallments(rdId),
        statusCode: e.response?.statusCode ?? 0,
        error: e,
        stackTrace: e.stackTrace,
      );
      throw _handleDioException(e);
    } catch (e, stackTrace) {
      await _crashlytics.recordError(
        exception: e,
        stackTrace: stackTrace,
        reason: 'Unexpected error in getInstallments API call',
      );
      throw Exception('An unexpected error occurred: ${e.toString()}');
    }
  }

  Future<Map<String, dynamic>> payInstallment(
    String rdId,
    String installmentId, {
    required double paidAmount,
    String? paymentReference,
    String paymentMethod = 'manual',
    String? notes,
  }) async {
    try {
      await _analytics.logEvent(
        name: 'api_call_attempt',
        parameters: {
          'endpoint': 'rd_pay_installment',
          'method': 'POST',
          'rd_id': rdId,
          'installment_id': installmentId,
        },
      );

      final response = await _dio.post(
        ApiEndpoints.rdPayInstallment(rdId, installmentId),
        data: {
          'paidAmount': paidAmount,
          if (paymentReference != null) 'paymentReference': paymentReference,
          'paymentMethod': paymentMethod,
          if (notes != null) 'notes': notes,
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        await _analytics.logEvent(
          name: 'api_call_success',
          parameters: {
            'endpoint': 'rd_pay_installment',
            'status_code': response.statusCode,
          },
        );
        
        return Map<String, dynamic>.from(response.data['data']);
      } else {
        throw Exception('Failed to pay installment: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      await _crashlytics.recordApiError(
        endpoint: ApiEndpoints.rdPayInstallment(rdId, installmentId),
        statusCode: e.response?.statusCode ?? 0,
        error: e,
        stackTrace: e.stackTrace,
      );
      throw _handleDioException(e);
    } catch (e, stackTrace) {
      await _crashlytics.recordError(
        exception: e,
        stackTrace: stackTrace,
        reason: 'Unexpected error in payInstallment API call',
      );
      throw Exception('An unexpected error occurred: ${e.toString()}');
    }
  }

  Future<Map<String, dynamic>> updateInstallment(
    String rdId,
    String installmentId, {
    String? dueDate,
    double? amount,
    String? paidDate,
    double? paidAmount,
    String? paymentReference,
    String? paymentMethod,
    String? status,
    int? daysOverdue,
    double? penaltyAmount,
    bool? penaltyWaived,
    String? notes,
  }) async {
    try {
      await _analytics.logEvent(
        name: 'api_call_attempt',
        parameters: {
          'endpoint': 'rd_update_installment',
          'method': 'PUT',
          'rd_id': rdId,
          'installment_id': installmentId,
        },
      );

      final body = <String, dynamic>{};
      if (dueDate != null) body['dueDate'] = dueDate;
      if (amount != null) body['amount'] = amount;
      if (paidDate != null) body['paidDate'] = paidDate;
      if (paidAmount != null) body['paidAmount'] = paidAmount;
      if (paymentReference != null) body['paymentReference'] = paymentReference;
      if (paymentMethod != null) body['paymentMethod'] = paymentMethod;
      if (status != null) body['status'] = status;
      if (daysOverdue != null) body['daysOverdue'] = daysOverdue;
      if (penaltyAmount != null) body['penaltyAmount'] = penaltyAmount;
      if (penaltyWaived != null) body['penaltyWaived'] = penaltyWaived;
      if (notes != null) body['notes'] = notes;

      final response = await _dio.put(
        ApiEndpoints.rdInstallmentById(rdId, installmentId),
        data: body,
      );

      if (response.statusCode == 200) {
        await _analytics.logEvent(
          name: 'api_call_success',
          parameters: {
            'endpoint': 'rd_update_installment',
            'status_code': response.statusCode,
          },
        );
        
        return Map<String, dynamic>.from(response.data['data']);
      } else {
        throw Exception('Failed to update installment: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      await _crashlytics.recordApiError(
        endpoint: ApiEndpoints.rdInstallmentById(rdId, installmentId),
        statusCode: e.response?.statusCode ?? 0,
        error: e,
        stackTrace: e.stackTrace,
      );
      throw _handleDioException(e);
    } catch (e, stackTrace) {
      await _crashlytics.recordError(
        exception: e,
        stackTrace: stackTrace,
        reason: 'Unexpected error in updateInstallment API call',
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
            return 'RD not found. It may have been deleted.';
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

