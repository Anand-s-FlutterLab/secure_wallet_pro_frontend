import 'package:dio/dio.dart';
import '../../services/security_manager.dart';
import '../../services/hmac_signature_generator.dart';
import '../../services/device_id_service.dart';
import '../../../feature/auth/data/services/firebase_auth_service.dart';
import '../../services/crashlytics_service.dart';
import 'package:flutter/foundation.dart';

class HMACInterceptor extends Interceptor {
  final SecurityManager _securityManager = SecurityManager.instance;
  final DeviceIdService _deviceIdService = DeviceIdService.instance;
  final FirebaseAuthService _firebaseAuthService = FirebaseAuthService();
  final CrashlyticsService _crashlytics = CrashlyticsService();

  bool _shouldSignRequest(RequestOptions options) {
    final path = options.path.toLowerCase();
    
    if (path.contains('/auth/login') || 
        path.contains('/auth/register') ||
        path.contains('/auth/forgot-password') ||
        path.contains('/auth/verify-2fa') ||
        path.contains('/auth/register-hmac-secret')) {
      return false;
    }
    
    return true;
  }

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    try {
      if (!_shouldSignRequest(options)) {
        return handler.next(options);
      }

      final userId = _firebaseAuthService.getCurrentUser()?.uid;
      
      if (userId == null) {
        return handler.next(options);
      }

      final deviceId = await _deviceIdService.getDeviceId();
      final secretKey = await _securityManager.getSecretKey(userId, deviceId);

      if (secretKey == null) {
        return handler.next(options);
      }

      final timestamp = HMACSignatureGenerator.generateTimestamp();
      final nonce = HMACSignatureGenerator.generateNonce();
      final endpoint = options.uri.path;
      final udid = deviceId;
      
      final signature = HMACSignatureGenerator.generateSignature(
        secretKey: secretKey,
        timestamp: timestamp,
        method: options.method,
        endpoint: endpoint,
        deviceId: deviceId,
        udid: udid,
      );

      options.headers['X-Request-Signature'] = signature;
      options.headers['X-Request-Timestamp'] = timestamp.toString();
      options.headers['X-Request-Nonce'] = nonce;
      options.headers['X-UDID'] = udid;
    } catch (e, stackTrace) {
      _crashlytics.recordAuthError(
        operation: 'hmac_signature_generation',
        error: e,
        stackTrace: stackTrace,
      );
    }

    return handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (err.response?.statusCode == 401) {
      final errorMessage = err.response?.data?['message']?.toString().toLowerCase() ?? '';
      
      if (errorMessage.contains('invalid request signature')) {
        _handleSignatureTampering();
      }
    }
    
    return handler.next(err);
  }

  void _handleSignatureTampering() {
    _crashlytics.recordAuthError(
      operation: 'hmac_signature_tampering',
      error: 'Invalid request signature detected',
    );
  }
}

