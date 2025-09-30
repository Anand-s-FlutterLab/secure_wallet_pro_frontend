import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/providers/analytics_provider.dart';

/// A wrapper widget that automatically tracks screen views for analytics
/// Use this as a base for screens that need analytics tracking
class AnalyticsScreen extends ConsumerStatefulWidget {
  final String screenName;
  final String? screenClass;
  final Map<String, Object?>? parameters;
  final Widget child;

  const AnalyticsScreen({
    super.key,
    required this.screenName,
    required this.child,
    this.screenClass,
    this.parameters,
  });

  @override
  ConsumerState<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends ConsumerState<AnalyticsScreen> {
  @override
  void initState() {
    super.initState();
    // Track screen view after the widget is built
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final analytics = ref.read(analyticsProvider);
      analytics.logScreenViewSafely(
        screenName: widget.screenName,
        screenClass: widget.screenClass ?? widget.screenName,
        parameters: widget.parameters,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}

/// A mixin that provides analytics functionality to StatefulWidgets
/// Use this for screens that need more control over analytics tracking
mixin AnalyticsMixin<T extends ConsumerStatefulWidget> on ConsumerState<T> {
  /// Track a screen view
  void trackScreenView({
    required String screenName,
    String? screenClass,
    Map<String, Object?>? parameters,
  }) {
    final analytics = ref.read(analyticsProvider);
    analytics.logScreenViewSafely(
      screenName: screenName,
      screenClass: screenClass ?? screenName,
      parameters: parameters,
    );
  }

  /// Track an event
  void trackEvent({
    required String eventName,
    Map<String, Object?>? parameters,
  }) {
    final analytics = ref.read(analyticsProvider);
    analytics.logEventSafely(
      name: eventName,
      parameters: parameters,
    );
  }

  /// Track a button press
  void trackButtonPress({
    required String buttonName,
    String? screen,
    Map<String, Object?>? additionalParameters,
  }) {
    final parameters = <String, Object?>{
      'button_name': buttonName,
      if (screen != null) 'screen': screen,
      ...?additionalParameters,
    };
    
    trackEvent(
      eventName: 'button_pressed',
      parameters: parameters,
    );
  }

  /// Track an error with automatic Crashlytics reporting
  void trackError({
    required String errorType,
    required dynamic error,
    StackTrace? stackTrace,
    String? screen,
    Map<String, Object?>? additionalParameters,
  }) {
    final analytics = ref.read(analyticsProvider);
    
    // Log analytics event
    analytics.logEventSafely(
      name: 'app_error',
      parameters: {
        'error_type': errorType,
        'error_message': error.toString(),
        if (screen != null) 'screen': screen,
        ...?additionalParameters,
      },
    );
    
    // Report to Crashlytics
    analytics.crashlytics.recordError(
      exception: error,
      stackTrace: stackTrace,
      reason: 'Error in $errorType${screen != null ? ' on $screen' : ''}',
    );
  }

  /// Track user authentication events
  void trackAuthEvent({
    required String authEvent,
    String? method,
    bool? success,
    String? errorMessage,
  }) {
    trackEvent(
      eventName: authEvent,
      parameters: {
        if (method != null) 'method': method,
        if (success != null) 'success': success,
        if (errorMessage != null) 'error_message': errorMessage,
      },
    );
  }

  /// Track wallet-related events
  void trackWalletEvent({
    required String walletEvent,
    String? walletId,
    double? amount,
    String? currency,
    String? transactionType,
  }) {
    trackEvent(
      eventName: walletEvent,
      parameters: {
        if (walletId != null) 'wallet_id': walletId,
        if (amount != null) 'amount': amount,
        if (currency != null) 'currency': currency,
        if (transactionType != null) 'transaction_type': transactionType,
      },
    );
  }
}
