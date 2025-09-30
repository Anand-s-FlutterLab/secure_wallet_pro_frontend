# Firebase Analytics & Crashlytics Integration

This document outlines the comprehensive Firebase Analytics and Crashlytics integration implemented in the Secure Wallet Pro Flutter application.

## Overview

The integration provides:
- **Firebase Analytics**: User behavior tracking, event logging, and screen view analytics
- **Firebase Crashlytics**: Crash reporting, error tracking, and performance monitoring
- **Automatic Error Reporting**: Seamless integration between analytics and crashlytics
- **Centralized Management**: Provider-based architecture for consistent usage

## Architecture

### Core Services

#### 1. AnalyticsService (`lib/core/services/analytics_service.dart`)
- Singleton service for Firebase Analytics
- Provides methods for event tracking, screen views, and user properties
- Includes predefined methods for common wallet and authentication events
- Automatic debug mode handling

#### 2. CrashlyticsService (`lib/core/services/crashlytics_service.dart`)
- Singleton service for Firebase Crashlytics
- Handles crash reporting, error logging, and custom key-value pairs
- Specialized methods for different error types (auth, API, wallet, UI)
- Automatic Flutter error handling setup

#### 3. AnalyticsProvider (`lib/core/providers/analytics_provider.dart`)
- Riverpod providers for dependency injection
- Combined AnalyticsManager for unified functionality
- Safe logging methods with automatic error reporting

### Constants and Configuration

#### Analytics Constants (`lib/core/constants/analytics_constants.dart`)
Centralized constants for:
- Screen names
- Event names (authentication, 2FA, biometric, wallet, transactions, security)
- Parameter names
- User properties
- Transaction types
- Authentication methods
- Error types
- Feature names

### Helper Widgets

#### AnalyticsScreen (`lib/shared/widgets/analytics_screen.dart`)
- Wrapper widget for automatic screen view tracking
- AnalyticsMixin for enhanced functionality in StatefulWidgets
- Convenience methods for common tracking scenarios

## Implementation Details

### Initialization

Firebase Analytics and Crashlytics are initialized in `main.dart`:

```dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Firebase
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  
  // Initialize Firebase services
  await CrashlyticsService().initialize();
  await AnalyticsService().initialize();
  
  // Load environment variables
  await dotenv.load();
  
  runApp(const ProviderScope(child: SecureWalletProApp()));
}
```

### Error Handling Integration

#### Auth Interceptor
The `AuthInterceptor` now includes automatic error reporting:
- Authentication errors during token retrieval
- API errors with status codes and endpoints
- Automatic Crashlytics reporting for all network errors

#### API Services
Enhanced `AuthApiService` with:
- API call attempt tracking
- Success/failure analytics
- Detailed error reporting to Crashlytics
- Endpoint-specific error categorization

### Screen Tracking

#### Verification Screen Example
The `VerificationScreen` demonstrates comprehensive integration:
- Automatic screen view tracking on initialization
- Event tracking for 2FA verification attempts
- Success/failure analytics with detailed parameters
- Error reporting with context information

## Usage Examples

### Basic Event Tracking

```dart
// Using the provider
final analytics = ref.read(analyticsProvider);

// Log a simple event
await analytics.logEventSafely(
  name: 'button_pressed',
  parameters: {'button_name': 'send_transaction'},
);

// Log screen view
await analytics.logScreenViewSafely(
  screenName: 'wallet_screen',
  screenClass: 'WalletScreen',
);
```

### Authentication Events

```dart
// Track login success
await analytics.analytics.logLogin(method: 'email');

// Track 2FA verification
await analytics.logEventSafely(
  name: AnalyticsConstants.event2FAVerified,
  parameters: {
    AnalyticsConstants.paramSuccess: true,
  },
);
```

### Error Reporting

```dart
// Report authentication error
await analytics.crashlytics.recordAuthError(
  operation: 'login',
  error: exception,
  stackTrace: stackTrace,
  userId: currentUserId,
);

// Report API error
await analytics.crashlytics.recordApiError(
  endpoint: '/api/verify-2fa',
  statusCode: 401,
  error: dioException,
  stackTrace: stackTrace,
);
```

### Using AnalyticsMixin

```dart
class MyScreen extends ConsumerStatefulWidget {
  // ... widget implementation
}

class _MyScreenState extends ConsumerState<MyScreen> with AnalyticsMixin {
  @override
  void initState() {
    super.initState();
    // Track screen view
    trackScreenView(screenName: 'my_screen');
  }

  void _onButtonPressed() {
    // Track button press
    trackButtonPress(
      buttonName: 'submit',
      screen: 'my_screen',
    );
  }

  void _handleError(dynamic error, StackTrace stackTrace) {
    // Track and report error
    trackError(
      errorType: 'validation',
      error: error,
      stackTrace: stackTrace,
      screen: 'my_screen',
    );
  }
}
```

## Event Categories

### Authentication Events
- `login`, `login_success`, `login_failure`
- `sign_up`, `sign_up_success`, `sign_up_failure`
- `logout`, `password_reset`

### 2FA Events
- `two_factor_auth_setup`, `two_factor_auth_enabled`
- `two_factor_auth_verified`, `two_factor_auth_verification_failed`

### Wallet Events
- `wallet_created`, `wallet_viewed`, `wallet_backup`
- `transaction_initiated`, `transaction_completed`, `transaction_failed`

### Security Events
- `biometric_auth_enabled`, `biometric_auth_verified`
- `pin_changed`, `password_changed`

### Error Events
- `app_error`, `api_error`, `auth_error`, `wallet_error`, `ui_error`

## User Properties

The system tracks important user properties:
- Authentication method
- 2FA enabled status
- Biometric enabled status
- Wallet count
- Last login date
- Account age
- App version
- Device type and platform

## Best Practices

### 1. Use Constants
Always use predefined constants from `AnalyticsConstants` for consistency:

```dart
// Good
analytics.logEventSafely(name: AnalyticsConstants.eventLogin);

// Avoid
analytics.logEventSafely(name: 'login');
```

### 2. Safe Logging
Use the "Safe" methods that include automatic error handling:

```dart
// Preferred
analytics.logEventSafely(name: eventName, parameters: params);

// Instead of
analytics.analytics.logEvent(name: eventName, parameters: params);
```

### 3. Contextual Information
Include relevant context in event parameters:

```dart
analytics.logEventSafely(
  name: AnalyticsConstants.eventTransactionInitiated,
  parameters: {
    AnalyticsConstants.paramTransactionType: 'send',
    AnalyticsConstants.paramAmount: 100.0,
    AnalyticsConstants.paramCurrency: 'USD',
  },
);
```

### 4. Error Reporting
Always include stack traces and context when reporting errors:

```dart
analytics.crashlytics.recordError(
  exception: error,
  stackTrace: stackTrace,
  reason: 'Detailed description of what was happening',
  information: ['additional', 'context', 'information'],
);
```

## Privacy and Compliance

- Analytics collection is disabled in debug mode by default
- Crashlytics collection can be controlled via user preferences
- No personally identifiable information (PII) is logged in events
- User IDs are anonymized for analytics purposes

## Monitoring and Debugging

### Debug Mode
In debug mode:
- All analytics events are printed to console
- Crashlytics collection is disabled by default
- Additional logging provides visibility into the tracking system

### Production Mode
In production:
- Analytics events are sent to Firebase
- Crashlytics automatically reports crashes and errors
- Performance monitoring provides insights into app behavior

## Future Enhancements

Potential improvements to consider:
1. A/B testing integration with Firebase Remote Config
2. Performance monitoring integration
3. Custom audience segmentation
4. Advanced funnel analysis
5. Real-time analytics dashboard integration

## Troubleshooting

### Common Issues

1. **Events not appearing in Firebase Console**
   - Check if analytics collection is enabled
   - Verify Firebase configuration
   - Ensure app is in production mode for real-time data

2. **Crashes not being reported**
   - Verify Crashlytics initialization
   - Check if collection is enabled
   - Ensure proper Firebase setup

3. **Missing user properties**
   - Verify user authentication state
   - Check if properties are set after login
   - Ensure proper timing of property setting

### Debug Commands

```dart
// Check if analytics is enabled
final isEnabled = await AnalyticsService().isAnalyticsCollectionEnabled();

// Check if crashlytics is enabled
final isCrashlyticsEnabled = CrashlyticsService().isCrashlyticsCollectionEnabled();

// Force a test crash (debug only)
FirebaseCrashlytics.instance.crash();
```

This comprehensive integration provides robust analytics and error reporting capabilities while maintaining clean architecture and ease of use throughout the application.
