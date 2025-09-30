import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

/// Service class for Firebase Crashlytics integration
/// Provides methods for crash reporting, error logging, and user tracking
class CrashlyticsService {
  static final CrashlyticsService _instance = CrashlyticsService._internal();
  factory CrashlyticsService() => _instance;
  CrashlyticsService._internal();

  late final FirebaseCrashlytics _crashlytics;

  /// Initialize Firebase Crashlytics
  Future<void> initialize() async {
    _crashlytics = FirebaseCrashlytics.instance;
    
    // Enable crashlytics collection (disabled by default in debug mode)
    await _crashlytics.setCrashlyticsCollectionEnabled(!kDebugMode);
    
    // Pass all uncaught "fatal" errors from the framework to Crashlytics
    FlutterError.onError = (FlutterErrorDetails details) {
      _crashlytics.recordFlutterFatalError(details);
    };
    
    // Pass all uncaught asynchronous errors that aren't handled by the Flutter framework to Crashlytics
    PlatformDispatcher.instance.onError = (error, stack) {
      _crashlytics.recordError(error, stack, fatal: true);
      return true;
    };
    
    if (kDebugMode) {
      print('Firebase Crashlytics initialized');
    }
  }

  /// Record a non-fatal error
  Future<void> recordError({
    required dynamic exception,
    StackTrace? stackTrace,
    String? reason,
    bool fatal = false,
    Iterable<Object> information = const [],
  }) async {
    try {
      await _crashlytics.recordError(
        exception,
        stackTrace,
        reason: reason,
        fatal: fatal,
        information: information,
      );
      
      if (kDebugMode) {
        print('Crashlytics Error Recorded: $exception');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error recording to Crashlytics: $e');
      }
    }
  }

  /// Record a Flutter error
  Future<void> recordFlutterError(FlutterErrorDetails details) async {
    try {
      await _crashlytics.recordFlutterError(details);
      
      if (kDebugMode) {
        print('Crashlytics Flutter Error Recorded: ${details.exception}');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error recording Flutter error to Crashlytics: $e');
      }
    }
  }

  /// Log a message to Crashlytics
  Future<void> log(String message) async {
    try {
      await _crashlytics.log(message);
      
      if (kDebugMode) {
        print('Crashlytics Log: $message');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error logging to Crashlytics: $e');
      }
    }
  }

  /// Set user identifier
  Future<void> setUserIdentifier(String identifier) async {
    try {
      await _crashlytics.setUserIdentifier(identifier);
      
      if (kDebugMode) {
        print('Crashlytics User ID set: $identifier');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error setting user identifier: $e');
      }
    }
  }

  /// Set custom key-value pairs
  Future<void> setCustomKey(String key, Object value) async {
    try {
      await _crashlytics.setCustomKey(key, value);
      
      if (kDebugMode) {
        print('Crashlytics Custom Key set: $key = $value');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error setting custom key: $e');
      }
    }
  }

  /// Check if crashlytics collection is enabled
  bool isCrashlyticsCollectionEnabled() {
    try {
      return _crashlytics.isCrashlyticsCollectionEnabled;
    } catch (e) {
      if (kDebugMode) {
        print('Error checking Crashlytics collection status: $e');
      }
      return false;
    }
  }

  /// Enable or disable crashlytics collection
  Future<void> setCrashlyticsCollectionEnabled(bool enabled) async {
    try {
      await _crashlytics.setCrashlyticsCollectionEnabled(enabled);
      
      if (kDebugMode) {
        print('Crashlytics collection ${enabled ? 'enabled' : 'disabled'}');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error setting Crashlytics collection: $e');
      }
    }
  }

  // Convenience methods for common error types

  /// Record authentication errors
  Future<void> recordAuthError({
    required String operation,
    required dynamic error,
    StackTrace? stackTrace,
    String? userId,
  }) async {
    await setCustomKey('error_type', 'authentication');
    await setCustomKey('auth_operation', operation);
    if (userId != null) {
      await setCustomKey('user_id', userId);
    }
    
    await recordError(
      exception: error,
      stackTrace: stackTrace,
      reason: 'Authentication error during $operation',
      information: ['operation: $operation'],
    );
  }

  /// Record API errors
  Future<void> recordApiError({
    required String endpoint,
    required int statusCode,
    required dynamic error,
    StackTrace? stackTrace,
    String? requestId,
  }) async {
    await setCustomKey('error_type', 'api');
    await setCustomKey('api_endpoint', endpoint);
    await setCustomKey('status_code', statusCode);
    if (requestId != null) {
      await setCustomKey('request_id', requestId);
    }
    
    await recordError(
      exception: error,
      stackTrace: stackTrace,
      reason: 'API error at $endpoint (Status: $statusCode)',
      information: [
        'endpoint: $endpoint',
        'status_code: $statusCode',
        if (requestId != null) 'request_id: $requestId',
      ],
    );
  }

  /// Record wallet operation errors
  Future<void> recordWalletError({
    required String operation,
    required dynamic error,
    StackTrace? stackTrace,
    String? walletId,
    double? amount,
  }) async {
    await setCustomKey('error_type', 'wallet');
    await setCustomKey('wallet_operation', operation);
    if (walletId != null) {
      await setCustomKey('wallet_id', walletId);
    }
    if (amount != null) {
      await setCustomKey('transaction_amount', amount);
    }
    
    await recordError(
      exception: error,
      stackTrace: stackTrace,
      reason: 'Wallet error during $operation',
      information: [
        'operation: $operation',
        if (walletId != null) 'wallet_id: $walletId',
        if (amount != null) 'amount: $amount',
      ],
    );
  }

  /// Record UI errors
  Future<void> recordUIError({
    required String screen,
    required String widget,
    required dynamic error,
    StackTrace? stackTrace,
  }) async {
    await setCustomKey('error_type', 'ui');
    await setCustomKey('screen_name', screen);
    await setCustomKey('widget_name', widget);
    
    await recordError(
      exception: error,
      stackTrace: stackTrace,
      reason: 'UI error in $widget on $screen',
      information: [
        'screen: $screen',
        'widget: $widget',
      ],
    );
  }
}
