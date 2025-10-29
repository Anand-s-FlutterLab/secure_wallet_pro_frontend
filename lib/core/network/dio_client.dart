import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'dart:io';
import './interceptor/logging_Interceptor.dart';
import './interceptor/auth_interceptor.dart';
import './interceptor/device_id_interceptor.dart';
import './interceptor/hmac_interceptor.dart';

class ApiClient {
  static final ApiClient _instance = ApiClient._internal();
  late final Dio dio;

  factory ApiClient() => _instance;

  ApiClient._internal() {
    // Use local URL in debug mode, production URL otherwise
    final baseUrl = kDebugMode
        ? "${dotenv.get('BASE_URL_LOCAL')}${dotenv.get('API_PREFIX')}"
        : "${dotenv.get('BASE_URL_PROD')}${dotenv.get('API_PREFIX')}";

    dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
        responseType: ResponseType.json,
        headers: {"Content-Type": "application/json"},
      ),
    );
(dio.httpClientAdapter as IOHttpClientAdapter).createHttpClient = () {
      final client = HttpClient();
      
      if (kDebugMode) {
        client.badCertificateCallback = (X509Certificate cert, String host, int port) {
          print('🔍 Accepting self-signed certificate for $host:$port (Debug mode)');
          return true;
        };
      }
      
      return client;
    };
     dio.interceptors.addAll([
       DeviceIdInterceptor(),
       AuthInterceptor(),
       HMACInterceptor(),
       LoggingInterceptor(),
     ]);
  }
}
