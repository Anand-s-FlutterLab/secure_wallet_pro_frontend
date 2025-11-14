import 'package:dio/dio.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/services/analytics_service.dart';
import '../../../../core/services/crashlytics_service.dart';
import '../../domain/models/stock_model.dart';
import '../../domain/models/stock_summary_model.dart';
import '../../domain/models/stock_price_history_model.dart';

class StockApiService {
  final Dio _dio = ApiClient().dio;
  final AnalyticsService _analytics = AnalyticsService();
  final CrashlyticsService _crashlytics = CrashlyticsService();

  Future<StockSummaryModel> getStockSummary() async {
    try {
      await _analytics.logEvent(
        name: 'api_call_attempt',
        parameters: {
          'endpoint': 'stock_summary',
          'method': 'GET',
        },
      );

      final response = await _dio.get(ApiEndpoints.stockSummary);

      if (response.statusCode == 200) {
        await _analytics.logEvent(
          name: 'api_call_success',
          parameters: {
            'endpoint': 'stock_summary',
            'status_code': response.statusCode,
          },
        );
        
        final data = response.data['data'] as Map<String, dynamic>;
        return StockSummaryModel.fromJson(data);
      } else {
        throw Exception('Failed to fetch stock summary: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      await _crashlytics.recordApiError(
        endpoint: ApiEndpoints.stockSummary,
        statusCode: e.response?.statusCode ?? 0,
        error: e,
        stackTrace: e.stackTrace,
      );
      throw _handleDioException(e);
    } catch (e, stackTrace) {
      await _crashlytics.recordError(
        exception: e,
        stackTrace: stackTrace,
        reason: 'Unexpected error in getStockSummary API call',
      );
      throw Exception('An unexpected error occurred: ${e.toString()}');
    }
  }

  Future<StockListResponse> getStockList({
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
          'endpoint': 'stock_list',
          'method': 'GET',
          'limit': limit,
          'offset': offset,
        },
      );

      final endpoint = ApiEndpoints.stockList(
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
            'endpoint': 'stock_list',
            'status_code': response.statusCode,
            'total_stocks': response.data['data']['total'],
          },
        );
        
        final data = response.data['data'] as Map<String, dynamic>;
        return StockListResponse.fromJson(data);
      } else {
        throw Exception('Failed to fetch stock list: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      await _crashlytics.recordApiError(
        endpoint: ApiEndpoints.stockBase,
        statusCode: e.response?.statusCode ?? 0,
        error: e,
        stackTrace: e.stackTrace,
      );
      throw _handleDioException(e);
    } catch (e, stackTrace) {
      await _crashlytics.recordError(
        exception: e,
        stackTrace: stackTrace,
        reason: 'Unexpected error in getStockList API call',
      );
      throw Exception('An unexpected error occurred: ${e.toString()}');
    }
  }

  Future<StockModel> getStockDetails(String id) async {
    try {
      await _analytics.logEvent(
        name: 'api_call_attempt',
        parameters: {
          'endpoint': 'stock_details',
          'method': 'GET',
          'stock_id': id,
        },
      );

      final response = await _dio.get(ApiEndpoints.stockById(id));

      if (response.statusCode == 200) {
        await _analytics.logEvent(
          name: 'api_call_success',
          parameters: {
            'endpoint': 'stock_details',
            'status_code': response.statusCode,
          },
        );
        
        final data = response.data['data'] as Map<String, dynamic>;
        return StockModel.fromJson(data);
      } else {
        throw Exception('Failed to fetch stock details: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      await _crashlytics.recordApiError(
        endpoint: ApiEndpoints.stockById(id),
        statusCode: e.response?.statusCode ?? 0,
        error: e,
        stackTrace: e.stackTrace,
      );
      throw _handleDioException(e);
    } catch (e, stackTrace) {
      await _crashlytics.recordError(
        exception: e,
        stackTrace: stackTrace,
        reason: 'Unexpected error in getStockDetails API call',
      );
      throw Exception('An unexpected error occurred: ${e.toString()}');
    }
  }

  Future<StockModel> createStock(Map<String, dynamic> data) async {
    try {
      await _analytics.logEvent(
        name: 'api_call_attempt',
        parameters: {
          'endpoint': 'create_stock',
          'method': 'POST',
        },
      );

      final response = await _dio.post(
        ApiEndpoints.stockBase,
        data: data,
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        await _analytics.logEvent(
          name: 'api_call_success',
          parameters: {
            'endpoint': 'create_stock',
            'status_code': response.statusCode,
          },
        );
        
        final responseData = response.data['data'] as Map<String, dynamic>;
        return StockModel.fromJson(responseData);
      } else {
        throw Exception('Failed to create stock: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      await _crashlytics.recordApiError(
        endpoint: ApiEndpoints.stockBase,
        statusCode: e.response?.statusCode ?? 0,
        error: e,
        stackTrace: e.stackTrace,
      );
      throw _handleDioException(e);
    } catch (e, stackTrace) {
      await _crashlytics.recordError(
        exception: e,
        stackTrace: stackTrace,
        reason: 'Unexpected error in createStock API call',
      );
      throw Exception('An unexpected error occurred: ${e.toString()}');
    }
  }

  Future<StockModel> updateStock(String id, Map<String, dynamic> data) async {
    try {
      await _analytics.logEvent(
        name: 'api_call_attempt',
        parameters: {
          'endpoint': 'update_stock',
          'method': 'PUT',
          'stock_id': id,
        },
      );

      final response = await _dio.put(
        ApiEndpoints.stockById(id),
        data: data,
      );

      if (response.statusCode == 200) {
        await _analytics.logEvent(
          name: 'api_call_success',
          parameters: {
            'endpoint': 'update_stock',
            'status_code': response.statusCode,
          },
        );
        
        final responseData = response.data['data'] as Map<String, dynamic>;
        return StockModel.fromJson(responseData);
      } else {
        throw Exception('Failed to update stock: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      await _crashlytics.recordApiError(
        endpoint: ApiEndpoints.stockById(id),
        statusCode: e.response?.statusCode ?? 0,
        error: e,
        stackTrace: e.stackTrace,
      );
      throw _handleDioException(e);
    } catch (e, stackTrace) {
      await _crashlytics.recordError(
        exception: e,
        stackTrace: stackTrace,
        reason: 'Unexpected error in updateStock API call',
      );
      throw Exception('An unexpected error occurred: ${e.toString()}');
    }
  }

  Future<void> deleteStock(String id) async {
    try {
      await _analytics.logEvent(
        name: 'api_call_attempt',
        parameters: {
          'endpoint': 'delete_stock',
          'method': 'DELETE',
          'stock_id': id,
        },
      );

      final response = await _dio.delete(ApiEndpoints.stockById(id));

      if (response.statusCode == 200 || response.statusCode == 204) {
        await _analytics.logEvent(
          name: 'api_call_success',
          parameters: {
            'endpoint': 'delete_stock',
            'status_code': response.statusCode,
          },
        );
      } else {
        throw Exception('Failed to delete stock: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      await _crashlytics.recordApiError(
        endpoint: ApiEndpoints.stockById(id),
        statusCode: e.response?.statusCode ?? 0,
        error: e,
        stackTrace: e.stackTrace,
      );
      throw _handleDioException(e);
    } catch (e, stackTrace) {
      await _crashlytics.recordError(
        exception: e,
        stackTrace: stackTrace,
        reason: 'Unexpected error in deleteStock API call',
      );
      throw Exception('An unexpected error occurred: ${e.toString()}');
    }
  }

  Future<Map<String, dynamic>> updateStockPrices({String? stockId}) async {
    try {
      await _analytics.logEvent(
        name: 'api_call_attempt',
        parameters: {
          'endpoint': 'update_stock_prices',
          'method': 'POST',
          'stock_id': stockId ?? 'all',
        },
      );

      final endpoint = stockId != null
          ? ApiEndpoints.stockUpdatePricesById(stockId)
          : ApiEndpoints.stockUpdatePrices;

      final response = await _dio.post(endpoint);

      if (response.statusCode == 200) {
        await _analytics.logEvent(
          name: 'api_call_success',
          parameters: {
            'endpoint': 'update_stock_prices',
            'status_code': response.statusCode,
          },
        );
        
        return response.data['data'] as Map<String, dynamic>;
      } else {
        throw Exception('Failed to update stock prices: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      await _crashlytics.recordApiError(
        endpoint: stockId != null
            ? ApiEndpoints.stockUpdatePricesById(stockId)
            : ApiEndpoints.stockUpdatePrices,
        statusCode: e.response?.statusCode ?? 0,
        error: e,
        stackTrace: e.stackTrace,
      );
      throw _handleDioException(e);
    } catch (e, stackTrace) {
      await _crashlytics.recordError(
        exception: e,
        stackTrace: stackTrace,
        reason: 'Unexpected error in updateStockPrices API call',
      );
      throw Exception('An unexpected error occurred: ${e.toString()}');
    }
  }

  Future<List<SymbolSearchResult>> searchSymbol(String query) async {
    try {
      await _analytics.logEvent(
        name: 'api_call_attempt',
        parameters: {
          'endpoint': 'search_symbol',
          'method': 'GET',
          'query': query,
        },
      );

      final response = await _dio.get(
        ApiEndpoints.stockSearch,
        queryParameters: {'query': query},
      );

      if (response.statusCode == 200) {
        await _analytics.logEvent(
          name: 'api_call_success',
          parameters: {
            'endpoint': 'search_symbol',
            'status_code': response.statusCode,
          },
        );
        
        final data = response.data['data'] as Map<String, dynamic>;
        final results = data['results'] as List<dynamic>? ?? [];
        return results
            .map((item) => SymbolSearchResult.fromJson(item as Map<String, dynamic>))
            .toList();
      } else {
        throw Exception('Failed to search symbols: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      await _crashlytics.recordApiError(
        endpoint: ApiEndpoints.stockSearch,
        statusCode: e.response?.statusCode ?? 0,
        error: e,
        stackTrace: e.stackTrace,
      );
      throw _handleDioException(e);
    } catch (e, stackTrace) {
      await _crashlytics.recordError(
        exception: e,
        stackTrace: stackTrace,
        reason: 'Unexpected error in searchSymbol API call',
      );
      throw Exception('An unexpected error occurred: ${e.toString()}');
    }
  }

  Future<bool> validateSymbol(String symbol) async {
    try {
      await _analytics.logEvent(
        name: 'api_call_attempt',
        parameters: {
          'endpoint': 'validate_symbol',
          'method': 'GET',
          'symbol': symbol,
        },
      );

      final response = await _dio.get(
        ApiEndpoints.stockValidate,
        queryParameters: {'symbol': symbol},
      );

      if (response.statusCode == 200) {
        await _analytics.logEvent(
          name: 'api_call_success',
          parameters: {
            'endpoint': 'validate_symbol',
            'status_code': response.statusCode,
          },
        );
        
        final data = response.data['data'] as Map<String, dynamic>;
        return data['valid'] == true;
      } else {
        throw Exception('Failed to validate symbol: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      await _crashlytics.recordApiError(
        endpoint: ApiEndpoints.stockValidate,
        statusCode: e.response?.statusCode ?? 0,
        error: e,
        stackTrace: e.stackTrace,
      );
      throw _handleDioException(e);
    } catch (e, stackTrace) {
      await _crashlytics.recordError(
        exception: e,
        stackTrace: stackTrace,
        reason: 'Unexpected error in validateSymbol API call',
      );
      throw Exception('An unexpected error occurred: ${e.toString()}');
    }
  }

  Future<void> uploadStockDocuments({
    required String stockId,
    required List<String> documentIds,
    String documentType = 'contract_note',
    String? description,
    bool isPrimary = false,
  }) async {
    try {
      await _analytics.logEvent(
        name: 'api_call_attempt',
        parameters: {
          'endpoint': 'upload_stock_documents',
          'method': 'POST',
          'stock_id': stockId,
        },
      );

      final response = await _dio.post(
        ApiEndpoints.stockDocuments(stockId),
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
            'endpoint': 'upload_stock_documents',
            'status_code': response.statusCode,
          },
        );
      } else {
        throw Exception('Failed to upload documents: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      await _crashlytics.recordApiError(
        endpoint: ApiEndpoints.stockDocuments(stockId),
        statusCode: e.response?.statusCode ?? 0,
        error: e,
        stackTrace: e.stackTrace,
      );
      throw _handleDioException(e);
    } catch (e, stackTrace) {
      await _crashlytics.recordError(
        exception: e,
        stackTrace: stackTrace,
        reason: 'Unexpected error in uploadStockDocuments API call',
      );
      throw Exception('An unexpected error occurred: ${e.toString()}');
    }
  }

  Future<List<StockDocument>> getStockDocuments(String stockId) async {
    try {
      await _analytics.logEvent(
        name: 'api_call_attempt',
        parameters: {
          'endpoint': 'get_stock_documents',
          'method': 'GET',
          'stock_id': stockId,
        },
      );

      final response = await _dio.get(ApiEndpoints.stockDocuments(stockId));

      if (response.statusCode == 200) {
        await _analytics.logEvent(
          name: 'api_call_success',
          parameters: {
            'endpoint': 'get_stock_documents',
            'status_code': response.statusCode,
          },
        );
        
        final data = response.data['data'] as Map<String, dynamic>;
        final documents = data['documents'] as List<dynamic>? ?? [];
        return documents
            .map((doc) => StockDocument.fromJson(doc as Map<String, dynamic>))
            .toList();
      } else {
        throw Exception('Failed to fetch documents: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      await _crashlytics.recordApiError(
        endpoint: ApiEndpoints.stockDocuments(stockId),
        statusCode: e.response?.statusCode ?? 0,
        error: e,
        stackTrace: e.stackTrace,
      );
      throw _handleDioException(e);
    } catch (e, stackTrace) {
      await _crashlytics.recordError(
        exception: e,
        stackTrace: stackTrace,
        reason: 'Unexpected error in getStockDocuments API call',
      );
      throw Exception('An unexpected error occurred: ${e.toString()}');
    }
  }

  Future<StockPriceHistoryModel> getStockPriceHistory(String id) async {
    try {
      await _analytics.logEvent(
        name: 'api_call_attempt',
        parameters: {
          'endpoint': 'stock_price_history',
          'method': 'GET',
          'stock_id': id,
        },
      );

      final response = await _dio.get(ApiEndpoints.stockPriceHistory(id));

      if (response.statusCode == 200) {
        await _analytics.logEvent(
          name: 'api_call_success',
          parameters: {
            'endpoint': 'stock_price_history',
            'status_code': response.statusCode,
          },
        );
        
        final data = response.data['data'] as Map<String, dynamic>;
        return StockPriceHistoryModel.fromJson(data);
      } else {
        throw Exception('Failed to fetch stock price history: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      await _crashlytics.recordApiError(
        endpoint: ApiEndpoints.stockPriceHistory(id),
        statusCode: e.response?.statusCode ?? 0,
        error: e,
        stackTrace: e.stackTrace,
      );
      throw _handleDioException(e);
    } catch (e, stackTrace) {
      await _crashlytics.recordError(
        exception: e,
        stackTrace: stackTrace,
        reason: 'Unexpected error in getStockPriceHistory API call',
      );
      throw Exception('An unexpected error occurred: ${e.toString()}');
    }
  }

  Future<List<StockModel>> getPortfolio() async {
    try {
      await _analytics.logEvent(
        name: 'api_call_attempt',
        parameters: {
          'endpoint': 'stock_portfolio',
          'method': 'GET',
        },
      );

      final response = await _dio.get(ApiEndpoints.stockPortfolio);

      if (response.statusCode == 200) {
        await _analytics.logEvent(
          name: 'api_call_success',
          parameters: {
            'endpoint': 'stock_portfolio',
            'status_code': response.statusCode,
          },
        );
        
        final data = response.data['data'] as Map<String, dynamic>;
        final stocks = data['stocks'] as List<dynamic>? ?? [];
        return stocks
            .map((stock) => StockModel.fromJson(stock as Map<String, dynamic>))
            .toList();
      } else {
        throw Exception('Failed to fetch portfolio: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      await _crashlytics.recordApiError(
        endpoint: ApiEndpoints.stockPortfolio,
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

  Future<void> addToWatchlist(String symbol, {String? stockName, String? exchange}) async {
    try {
      await _analytics.logEvent(
        name: 'api_call_attempt',
        parameters: {
          'endpoint': 'add_to_watchlist',
          'method': 'POST',
          'symbol': symbol,
        },
      );

      final response = await _dio.post(
        ApiEndpoints.stockWatchlist,
        data: {
          'symbol': symbol,
          if (stockName != null) 'stockName': stockName,
          if (exchange != null) 'exchange': exchange,
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        await _analytics.logEvent(
          name: 'api_call_success',
          parameters: {
            'endpoint': 'add_to_watchlist',
            'status_code': response.statusCode,
          },
        );
      } else {
        throw Exception('Failed to add to watchlist: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      await _crashlytics.recordApiError(
        endpoint: ApiEndpoints.stockWatchlist,
        statusCode: e.response?.statusCode ?? 0,
        error: e,
        stackTrace: e.stackTrace,
      );
      throw _handleDioException(e);
    } catch (e, stackTrace) {
      await _crashlytics.recordError(
        exception: e,
        stackTrace: stackTrace,
        reason: 'Unexpected error in addToWatchlist API call',
      );
      throw Exception('An unexpected error occurred: ${e.toString()}');
    }
  }

  Future<void> removeFromWatchlist(String symbol) async {
    try {
      await _analytics.logEvent(
        name: 'api_call_attempt',
        parameters: {
          'endpoint': 'remove_from_watchlist',
          'method': 'DELETE',
          'symbol': symbol,
        },
      );

      final response = await _dio.delete(
        ApiEndpoints.stockWatchlist,
        data: {'symbol': symbol},
      );

      if (response.statusCode == 200 || response.statusCode == 204) {
        await _analytics.logEvent(
          name: 'api_call_success',
          parameters: {
            'endpoint': 'remove_from_watchlist',
            'status_code': response.statusCode,
          },
        );
      } else {
        throw Exception('Failed to remove from watchlist: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      await _crashlytics.recordApiError(
        endpoint: ApiEndpoints.stockWatchlist,
        statusCode: e.response?.statusCode ?? 0,
        error: e,
        stackTrace: e.stackTrace,
      );
      throw _handleDioException(e);
    } catch (e, stackTrace) {
      await _crashlytics.recordError(
        exception: e,
        stackTrace: stackTrace,
        reason: 'Unexpected error in removeFromWatchlist API call',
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
            return 'Stock not found. It may have been deleted.';
          case 409:
            return message ?? 'Stock already exists.';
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

