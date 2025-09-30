import 'package:dio/dio.dart';

class LoggingInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    print("➡️ [${options.method}] ${options.uri}");
    print("Headers: ${options.headers}");
    print("Data: ${options.data}");
    return handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    print("✅ Response [${response.statusCode}] ${response.data}");
    return handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    print("❌ Error [${err.response?.statusCode}] ${err.message}");
    return handler.next(err);
  }
}
