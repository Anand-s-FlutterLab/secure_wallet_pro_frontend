import 'package:dio/dio.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/services/analytics_service.dart';
import '../../../../core/services/crashlytics_service.dart';
import '../../domain/models/jewelry_valuation_model.dart';
import '../../domain/models/jewelry_item_model.dart';
import 'package:http_parser/http_parser.dart';
import 'dart:io';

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

  // =============================================================================
  // JEWELRY ITEMS CRUD OPERATIONS
  // =============================================================================

  /// Create a new jewelry item
  Future<JewelryItem> createJewelryItem(JewelryItem item) async {
    try {
      await _analytics.logEvent(
        name: 'api_call_attempt',
        parameters: {
          'endpoint': 'jewelry_items_create',
          'method': 'POST',
          'metal_type': item.metalType,
        },
      );

      final response = await _dio.post(
        ApiEndpoints.jewelryItems,
        data: item.toJson(),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        await _analytics.logEvent(
          name: 'api_call_success',
          parameters: {
            'endpoint': 'jewelry_items_create',
            'status_code': response.statusCode,
          },
        );

        final data = response.data['data'] as Map<String, dynamic>;
        return JewelryItem.fromJson(data);
      } else {
        throw Exception('Failed to create jewelry item: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      await _crashlytics.recordApiError(
        endpoint: ApiEndpoints.jewelryItems,
        statusCode: e.response?.statusCode ?? 0,
        error: e,
        stackTrace: e.stackTrace,
      );
      throw Exception(_handleDioException(e));
    } catch (e, stackTrace) {
      await _crashlytics.recordError(
        exception: e,
        stackTrace: stackTrace,
        reason: 'Unexpected error in createJewelryItem API call',
      );
      throw Exception('An unexpected error occurred: ${e.toString()}');
    }
  }

  /// Get all jewelry items
  Future<List<JewelryItem>> getJewelryItems({
    String? metalType,
    String? jewelryType,
    int? limit,
    int? offset,
    String? sortBy,
    String? sortOrder,
  }) async {
    try {
      await _analytics.logEvent(
        name: 'api_call_attempt',
        parameters: {
          'endpoint': 'jewelry_items_list',
          'method': 'GET',
        },
      );

      final queryParams = <String, dynamic>{};
      if (metalType != null) queryParams['metalType'] = metalType;
      if (jewelryType != null) queryParams['jewelryType'] = jewelryType;
      if (limit != null) queryParams['limit'] = limit;
      if (offset != null) queryParams['offset'] = offset;
      if (sortBy != null) queryParams['sortBy'] = sortBy;
      if (sortOrder != null) queryParams['sortOrder'] = sortOrder;

      final response = await _dio.get(
        ApiEndpoints.jewelryItems,
        queryParameters: queryParams,
      );

      if (response.statusCode == 200) {
        await _analytics.logEvent(
          name: 'api_call_success',
          parameters: {
            'endpoint': 'jewelry_items_list',
            'status_code': response.statusCode,
          },
        );

        final data = response.data['data'] as Map<String, dynamic>;
        final items = data['jewelryItems'] as List<dynamic>;
        return items.map((item) => JewelryItem.fromJson(item as Map<String, dynamic>)).toList();
      } else {
        throw Exception('Failed to fetch jewelry items: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      await _crashlytics.recordApiError(
        endpoint: ApiEndpoints.jewelryItems,
        statusCode: e.response?.statusCode ?? 0,
        error: e,
        stackTrace: e.stackTrace,
      );
      throw Exception(_handleDioException(e));
    } catch (e, stackTrace) {
      await _crashlytics.recordError(
        exception: e,
        stackTrace: stackTrace,
        reason: 'Unexpected error in getJewelryItems API call',
      );
      throw Exception('An unexpected error occurred: ${e.toString()}');
    }
  }

  /// Get a specific jewelry item by ID
  Future<JewelryItem> getJewelryItemById(String id) async {
    try {
      await _analytics.logEvent(
        name: 'api_call_attempt',
        parameters: {
          'endpoint': 'jewelry_items_get',
          'method': 'GET',
          'item_id': id,
        },
      );

      final response = await _dio.get(
        ApiEndpoints.jewelryItemById(id),
      );

      if (response.statusCode == 200) {
        await _analytics.logEvent(
          name: 'api_call_success',
          parameters: {
            'endpoint': 'jewelry_items_get',
            'status_code': response.statusCode,
          },
        );

        final data = response.data['data'] as Map<String, dynamic>;
        return JewelryItem.fromJson(data);
      } else {
        throw Exception('Failed to fetch jewelry item: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      await _crashlytics.recordApiError(
        endpoint: ApiEndpoints.jewelryItemById(id),
        statusCode: e.response?.statusCode ?? 0,
        error: e,
        stackTrace: e.stackTrace,
      );
      throw Exception(_handleDioException(e));
    } catch (e, stackTrace) {
      await _crashlytics.recordError(
        exception: e,
        stackTrace: stackTrace,
        reason: 'Unexpected error in getJewelryItemById API call',
      );
      throw Exception('An unexpected error occurred: ${e.toString()}');
    }
  }

  /// Update a jewelry item
  Future<JewelryItem> updateJewelryItem(String id, Map<String, dynamic> updateData) async {
    try {
      await _analytics.logEvent(
        name: 'api_call_attempt',
        parameters: {
          'endpoint': 'jewelry_items_update',
          'method': 'PUT',
          'item_id': id,
        },
      );

      final response = await _dio.put(
        ApiEndpoints.jewelryItemById(id),
        data: updateData,
      );

      if (response.statusCode == 200) {
        await _analytics.logEvent(
          name: 'api_call_success',
          parameters: {
            'endpoint': 'jewelry_items_update',
            'status_code': response.statusCode,
          },
        );

        final data = response.data['data'] as Map<String, dynamic>;
        return JewelryItem.fromJson(data);
      } else {
        throw Exception('Failed to update jewelry item: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      await _crashlytics.recordApiError(
        endpoint: ApiEndpoints.jewelryItemById(id),
        statusCode: e.response?.statusCode ?? 0,
        error: e,
        stackTrace: e.stackTrace,
      );
      throw Exception(_handleDioException(e));
    } catch (e, stackTrace) {
      await _crashlytics.recordError(
        exception: e,
        stackTrace: stackTrace,
        reason: 'Unexpected error in updateJewelryItem API call',
      );
      throw Exception('An unexpected error occurred: ${e.toString()}');
    }
  }

  /// Delete a jewelry item
  Future<void> deleteJewelryItem(String id) async {
    try {
      await _analytics.logEvent(
        name: 'api_call_attempt',
        parameters: {
          'endpoint': 'jewelry_items_delete',
          'method': 'DELETE',
          'item_id': id,
        },
      );

      final response = await _dio.delete(
        ApiEndpoints.jewelryItemById(id),
      );

      if (response.statusCode == 200) {
        await _analytics.logEvent(
          name: 'api_call_success',
          parameters: {
            'endpoint': 'jewelry_items_delete',
            'status_code': response.statusCode,
          },
        );
      } else {
        throw Exception('Failed to delete jewelry item: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      await _crashlytics.recordApiError(
        endpoint: ApiEndpoints.jewelryItemById(id),
        statusCode: e.response?.statusCode ?? 0,
        error: e,
        stackTrace: e.stackTrace,
      );
      throw Exception(_handleDioException(e));
    } catch (e, stackTrace) {
      await _crashlytics.recordError(
        exception: e,
        stackTrace: stackTrace,
        reason: 'Unexpected error in deleteJewelryItem API call',
      );
      throw Exception('An unexpected error occurred: ${e.toString()}');
    }
  }

  /// Update valuation for a jewelry item
  Future<JewelryItem> updateJewelryValuation(String id) async {
    try {
      await _analytics.logEvent(
        name: 'api_call_attempt',
        parameters: {
          'endpoint': 'jewelry_items_update_valuation',
          'method': 'POST',
          'item_id': id,
        },
      );

      final response = await _dio.post(
        ApiEndpoints.jewelryItemValuation(id),
      );

      if (response.statusCode == 200) {
        await _analytics.logEvent(
          name: 'api_call_success',
          parameters: {
            'endpoint': 'jewelry_items_update_valuation',
            'status_code': response.statusCode,
          },
        );

        final data = response.data['data'] as Map<String, dynamic>;
        return JewelryItem.fromJson(data);
      } else {
        throw Exception('Failed to update jewelry valuation: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      await _crashlytics.recordApiError(
        endpoint: ApiEndpoints.jewelryItemValuation(id),
        statusCode: e.response?.statusCode ?? 0,
        error: e,
        stackTrace: e.stackTrace,
      );
      throw Exception(_handleDioException(e));
    } catch (e, stackTrace) {
      await _crashlytics.recordError(
        exception: e,
        stackTrace: stackTrace,
        reason: 'Unexpected error in updateJewelryValuation API call',
      );
      throw Exception('An unexpected error occurred: ${e.toString()}');
    }
  }

  /// Get documents for a jewelry item
  Future<List<JewelryDocument>> getJewelryDocuments(String id) async {
    try {
      await _analytics.logEvent(
        name: 'api_call_attempt',
        parameters: {
          'endpoint': 'jewelry_items_documents',
          'method': 'GET',
          'item_id': id,
        },
      );

      final response = await _dio.get(
        ApiEndpoints.jewelryItemDocuments(id),
      );

      if (response.statusCode == 200) {
        await _analytics.logEvent(
          name: 'api_call_success',
          parameters: {
            'endpoint': 'jewelry_items_documents',
            'status_code': response.statusCode,
          },
        );

        final data = response.data['data'] as Map<String, dynamic>;
        final documents = data['documents'] as List<dynamic>;
        return documents.map((doc) => JewelryDocument.fromJson(doc as Map<String, dynamic>)).toList();
      } else {
        throw Exception('Failed to fetch jewelry documents: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      await _crashlytics.recordApiError(
        endpoint: ApiEndpoints.jewelryItemDocuments(id),
        statusCode: e.response?.statusCode ?? 0,
        error: e,
        stackTrace: e.stackTrace,
      );
      throw Exception(_handleDioException(e));
    } catch (e, stackTrace) {
      await _crashlytics.recordError(
        exception: e,
        stackTrace: stackTrace,
        reason: 'Unexpected error in getJewelryDocuments API call',
      );
      throw Exception('An unexpected error occurred: ${e.toString()}');
    }
  }

  /// Upload documents for a jewelry item
  Future<List<JewelryDocument>> uploadJewelryDocuments(
    String id,
    List<File> files, {
    String? documentType,
    String? description,
    bool isPrimary = false,
  }) async {
    try {
      await _analytics.logEvent(
        name: 'api_call_attempt',
        parameters: {
          'endpoint': 'jewelry_items_upload_documents',
          'method': 'POST',
          'item_id': id,
          'files_count': files.length,
        },
      );

      final formData = FormData();
      
      // Add files
      for (var file in files) {
        final fileName = file.path.split('/').last;
        formData.files.add(
          MapEntry(
            'files',
            await MultipartFile.fromFile(
              file.path,
              filename: fileName,
              contentType: MediaType.parse('application/octet-stream'),
            ),
          ),
        );
      }

      // Add other fields
      if (documentType != null) {
        formData.fields.add(MapEntry('documentType', documentType));
      }
      if (description != null) {
        formData.fields.add(MapEntry('description', description));
      }
      formData.fields.add(MapEntry('isPrimary', isPrimary.toString()));

      final response = await _dio.post(
        ApiEndpoints.jewelryItemDocuments(id),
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
            'endpoint': 'jewelry_items_upload_documents',
            'status_code': response.statusCode,
          },
        );

        final data = response.data['data'] as Map<String, dynamic>;
        final linkedDocuments = data['linkedDocuments'] as List<dynamic>;
        // Note: The response might not include full document details, 
        // so we may need to fetch them separately
        return linkedDocuments.map((doc) {
          // Create a basic document object from the link data
          return JewelryDocument.fromJson(doc as Map<String, dynamic>);
        }).toList();
      } else {
        throw Exception('Failed to upload jewelry documents: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      await _crashlytics.recordApiError(
        endpoint: ApiEndpoints.jewelryItemDocuments(id),
        statusCode: e.response?.statusCode ?? 0,
        error: e,
        stackTrace: e.stackTrace,
      );
      throw Exception(_handleDioException(e));
    } catch (e, stackTrace) {
      await _crashlytics.recordError(
        exception: e,
        stackTrace: stackTrace,
        reason: 'Unexpected error in uploadJewelryDocuments API call',
      );
      throw Exception('An unexpected error occurred: ${e.toString()}');
    }
  }

  /// Get jewelry summary
  Future<JewelrySummary> getJewelrySummary() async {
    try {
      await _analytics.logEvent(
        name: 'api_call_attempt',
        parameters: {
          'endpoint': 'jewelry_items_summary',
          'method': 'GET',
        },
      );

      final response = await _dio.get(
        ApiEndpoints.jewelryItemsSummary,
      );

      if (response.statusCode == 200) {
        await _analytics.logEvent(
          name: 'api_call_success',
          parameters: {
            'endpoint': 'jewelry_items_summary',
            'status_code': response.statusCode,
          },
        );

        final data = response.data['data'] as Map<String, dynamic>;
        return JewelrySummary.fromJson(data);
      } else {
        throw Exception('Failed to fetch jewelry summary: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      await _crashlytics.recordApiError(
        endpoint: ApiEndpoints.jewelryItemsSummary,
        statusCode: e.response?.statusCode ?? 0,
        error: e,
        stackTrace: e.stackTrace,
      );
      throw Exception(_handleDioException(e));
    } catch (e, stackTrace) {
      await _crashlytics.recordError(
        exception: e,
        stackTrace: stackTrace,
        reason: 'Unexpected error in getJewelrySummary API call',
      );
      throw Exception('An unexpected error occurred: ${e.toString()}');
    }
  }
}

