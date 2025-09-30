import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/foundation.dart';

/// Service class for Firebase Analytics integration
/// Provides methods for tracking user events, screen views, and user properties
class AnalyticsService {
  static final AnalyticsService _instance = AnalyticsService._internal();
  factory AnalyticsService() => _instance;
  AnalyticsService._internal();

  late final FirebaseAnalytics _analytics;
  late final FirebaseAnalyticsObserver _observer;

  /// Initialize Firebase Analytics
  Future<void> initialize() async {
    _analytics = FirebaseAnalytics.instance;
    _observer = FirebaseAnalyticsObserver(analytics: _analytics);
    
    // Enable analytics collection (disabled by default in debug mode)
    await _analytics.setAnalyticsCollectionEnabled(!kDebugMode);
    
    if (kDebugMode) {
      print('Firebase Analytics initialized');
    }
  }

  /// Get the analytics observer for navigation tracking
  FirebaseAnalyticsObserver get observer => _observer;

  /// Track custom events
  Future<void> logEvent({
    required String name,
    Map<String, Object?>? parameters,
  }) async {
    try {
      await _analytics.logEvent(
        name: name,
        parameters: parameters?.cast<String, Object>(),
      );
      
      if (kDebugMode) {
        print('Analytics Event: $name, Parameters: $parameters');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error logging analytics event: $e');
      }
    }
  }

  /// Track screen views
  Future<void> logScreenView({
    required String screenName,
    String? screenClass,
    Map<String, Object?>? parameters,
  }) async {
    try {
      await _analytics.logScreenView(
        screenName: screenName,
        screenClass: screenClass,
        parameters: parameters?.cast<String, Object>(),
      );
      
      if (kDebugMode) {
        print('Analytics Screen View: $screenName');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error logging screen view: $e');
      }
    }
  }

  /// Set user properties
  Future<void> setUserProperty({
    required String name,
    required String? value,
  }) async {
    try {
      await _analytics.setUserProperty(
        name: name,
        value: value,
      );
      
      if (kDebugMode) {
        print('Analytics User Property: $name = $value');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error setting user property: $e');
      }
    }
  }

  /// Set user ID
  Future<void> setUserId(String? userId) async {
    try {
      await _analytics.setUserId(id: userId);
      
      if (kDebugMode) {
        print('Analytics User ID set: $userId');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error setting user ID: $e');
      }
    }
  }

  /// Reset analytics data (useful for logout)
  Future<void> resetAnalyticsData() async {
    try {
      await _analytics.resetAnalyticsData();
      
      if (kDebugMode) {
        print('Analytics data reset');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error resetting analytics data: $e');
      }
    }
  }

  // Authentication Events
  Future<void> logLogin({String? method}) async {
    await logEvent(
      name: 'login',
      parameters: {
        if (method != null) 'method': method,
      },
    );
  }

  Future<void> logSignUp({String? method}) async {
    await logEvent(
      name: 'sign_up',
      parameters: {
        if (method != null) 'method': method,
      },
    );
  }

  Future<void> logLogout() async {
    await logEvent(name: 'logout');
  }

  // Wallet Events
  Future<void> logWalletCreated() async {
    await logEvent(name: 'wallet_created');
  }

  Future<void> logTransactionInitiated({
    required String transactionType,
    required double amount,
    String? currency,
  }) async {
    await logEvent(
      name: 'transaction_initiated',
      parameters: {
        'transaction_type': transactionType,
        'amount': amount,
        if (currency != null) 'currency': currency,
      },
    );
  }

  Future<void> logTransactionCompleted({
    required String transactionType,
    required double amount,
    String? currency,
  }) async {
    await logEvent(
      name: 'transaction_completed',
      parameters: {
        'transaction_type': transactionType,
        'amount': amount,
        if (currency != null) 'currency': currency,
      },
    );
  }

  // Security Events
  Future<void> log2FAEnabled() async {
    await logEvent(name: 'two_factor_auth_enabled');
  }

  Future<void> log2FAVerified() async {
    await logEvent(name: 'two_factor_auth_verified');
  }

  Future<void> logBiometricEnabled() async {
    await logEvent(name: 'biometric_auth_enabled');
  }

  // Error Events
  Future<void> logError({
    required String errorType,
    String? errorMessage,
    String? screen,
  }) async {
    await logEvent(
      name: 'app_error',
      parameters: {
        'error_type': errorType,
        if (errorMessage != null) 'error_message': errorMessage,
        if (screen != null) 'screen': screen,
      },
    );
  }
}
