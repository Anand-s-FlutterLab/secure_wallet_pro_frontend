import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/analytics_service.dart';
import '../services/crashlytics_service.dart';

/// Provider for Analytics Service
final analyticsServiceProvider = Provider<AnalyticsService>((ref) {
  return AnalyticsService();
});

/// Provider for Crashlytics Service
final crashlyticsServiceProvider = Provider<CrashlyticsService>((ref) {
  return CrashlyticsService();
});

/// Provider for combined analytics and crashlytics functionality
final analyticsProvider = Provider<AnalyticsManager>((ref) {
  final analytics = ref.watch(analyticsServiceProvider);
  final crashlytics = ref.watch(crashlyticsServiceProvider);
  return AnalyticsManager(analytics, crashlytics);
});

/// Manager class that combines analytics and crashlytics functionality
class AnalyticsManager {
  final AnalyticsService _analytics;
  final CrashlyticsService _crashlytics;

  AnalyticsManager(this._analytics, this._crashlytics);

  AnalyticsService get analytics => _analytics;
  CrashlyticsService get crashlytics => _crashlytics;

  /// Set user information for both analytics and crashlytics
  Future<void> setUserInfo({
    required String userId,
    String? email,
    Map<String, String>? properties,
  }) async {
    // Set user ID for analytics
    await _analytics.setUserId(userId);
    
    // Set user identifier for crashlytics
    await _crashlytics.setUserIdentifier(userId);
    
    // Set user properties for analytics
    if (email != null) {
      await _analytics.setUserProperty(name: 'email', value: email);
    }
    
    // Set custom keys for crashlytics
    if (email != null) {
      await _crashlytics.setCustomKey('user_email', email);
    }
    
    // Set additional properties
    if (properties != null) {
      for (final entry in properties.entries) {
        await _analytics.setUserProperty(name: entry.key, value: entry.value);
        await _crashlytics.setCustomKey(entry.key, entry.value);
      }
    }
  }

  /// Clear user information (useful for logout)
  Future<void> clearUserInfo() async {
    await _analytics.setUserId(null);
    await _analytics.resetAnalyticsData();
    // Note: Crashlytics doesn't have a clear user method, 
    // but setting empty identifier is the closest equivalent
    await _crashlytics.setUserIdentifier('');
  }

  /// Log an event with automatic error reporting if it fails
  Future<void> logEventSafely({
    required String name,
    Map<String, Object?>? parameters,
  }) async {
    try {
      await _analytics.logEvent(name: name, parameters: parameters);
    } catch (e, stackTrace) {
      await _crashlytics.recordError(
        exception: e,
        stackTrace: stackTrace,
        reason: 'Failed to log analytics event: $name',
      );
    }
  }

  /// Log screen view with automatic error reporting
  Future<void> logScreenViewSafely({
    required String screenName,
    String? screenClass,
    Map<String, Object?>? parameters,
  }) async {
    try {
      await _analytics.logScreenView(
        screenName: screenName,
        screenClass: screenClass,
        parameters: parameters,
      );
    } catch (e, stackTrace) {
      await _crashlytics.recordError(
        exception: e,
        stackTrace: stackTrace,
        reason: 'Failed to log screen view: $screenName',
      );
    }
  }
}
