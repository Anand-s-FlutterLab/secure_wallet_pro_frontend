import 'package:dio/dio.dart';
import '../../services/device_id_service.dart';

class DeviceIdInterceptor extends Interceptor {
  final DeviceIdService _deviceIdService = DeviceIdService.instance;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    try {
      // Get the device ID
      final String deviceId = await _deviceIdService.getDeviceId();
      
      // Add X-Device-Id header to all requests
      options.headers['X-Device-Id'] = deviceId;
      
      print("📱 Added X-Device-Id header to request: ${options.method} ${options.uri}");
    } catch (e) {
      print("❌ Error getting device ID: $e");
      // Continue with the request even if device ID fails
    }
    
    return handler.next(options);
  }
}

