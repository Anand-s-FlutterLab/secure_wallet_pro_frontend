import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pinput/pinput.dart';

import '../../../core/constants/analytics_constants.dart';
import '../../../core/constants/app_theme.dart';
import '../../../core/providers/analytics_provider.dart';
import '../../../core/services/security_manager.dart';
import '../../../core/services/device_id_service.dart';
import '../../../feature/auth/data/services/firebase_auth_service.dart';
import '../../../route/route_names.dart';
import '../../../shared/widgets/custom_buttons.dart';
import '../data/services/auth_api_service.dart';

class VerificationScreen extends ConsumerStatefulWidget {
  const VerificationScreen({super.key});

  @override
  ConsumerState<VerificationScreen> createState() => _VerificationScreenState();
}

class _VerificationScreenState extends ConsumerState<VerificationScreen> {
  final TextEditingController _pinController = TextEditingController();
  final AuthApiService _authApiService = AuthApiService();
  final SecurityManager _securityManager = SecurityManager.instance;
  final DeviceIdService _deviceIdService = DeviceIdService.instance;
  final FirebaseAuthService _firebaseAuthService = FirebaseAuthService();
  bool _isLoading = false;
  String? _errorMessage;
  String _enteredPin = '';

  @override
  void initState() {
    super.initState();
    // Track screen view
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final analytics = ref.read(analyticsProvider);
      analytics.logScreenViewSafely(
        screenName: AnalyticsConstants.screenVerification,
        screenClass: 'VerificationScreen',
      );
    });
  }

  @override
  void dispose() {
    _pinController.dispose();
    super.dispose();
  }

  Future<void> _verify2FA() async {
    final analytics = ref.read(analyticsProvider);
    
    if (_enteredPin.length != 6) {
      setState(() {
        _errorMessage = 'Please enter a valid 6-digit code';
      });
      
      // Track validation error
      analytics.logEventSafely(
        name: AnalyticsConstants.event2FAVerificationFailed,
        parameters: {
          AnalyticsConstants.paramErrorType: AnalyticsConstants.errorTypeValidation,
          AnalyticsConstants.paramErrorMessage: 'Invalid PIN length',
        },
      );
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final deviceId = await _deviceIdService.getDeviceId();
      final deviceInfo = await _deviceIdService.getDeviceInfo();
      
      final response = await _authApiService.verify2FA(_enteredPin, deviceId, deviceInfo);
      
      final userId = _firebaseAuthService.getCurrentUser()?.uid;
      if (userId == null) {
        throw Exception('No user ID found after 2FA verification');
      }
      
      // Check if server returned HMAC secret (first device auto-registration)
      final data = response['data'] as Map<String, dynamic>?;
      if (data != null && data.containsKey('hmacSecret') && data['hmacSecret'] != null) {
        // Server generated and returned HMAC secret (first device)
        final secretKey = data['hmacSecret'] as String;
        await _securityManager.storeSecretKey(userId, deviceId, secretKey);
      } else {
        // Not first device - check if we already have a secret stored locally
        final existingSecret = await _securityManager.getSecretKey(userId, deviceId);
        
        if (existingSecret == null) {
          // No local secret - need to request from server
          // This can happen if:
          // 1. Device was registered on another device first
          // 2. Local storage was cleared
          // Request HMAC secret from server
          try {
            final hmacResponse = await _authApiService.registerHmacSecret(
              userId: userId,
              deviceId: deviceId,
              deviceInfo: deviceInfo,
            );
            
            final hmacData = hmacResponse['data'] as Map<String, dynamic>?;
            if (hmacData != null && hmacData.containsKey('hmacSecret')) {
              final serverSecret = hmacData['hmacSecret'] as String;
              await _securityManager.storeSecretKey(userId, deviceId, serverSecret);
            } else {
              throw Exception('Server did not return HMAC secret');
            }
          } catch (e) {
            // Log error but don't block login - user can re-register later
            debugPrint('Failed to register HMAC secret: $e');
            // Track error
            analytics.logEventSafely(
              name: 'hmac_registration_failed',
              parameters: {
                AnalyticsConstants.paramErrorMessage: e.toString(),
              },
            );
          }
        }
        // If existingSecret exists, we're good - user has already registered this device
      }
      
      // Track successful 2FA verification
      analytics.logEventSafely(
        name: AnalyticsConstants.event2FAVerified,
        parameters: {
          AnalyticsConstants.paramSuccess: true,
        },
      );
      
      // Handle successful verification
      if (mounted) {
        // Show success message
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('2FA verification successful!'),
            backgroundColor: Colors.green,
          ),
        );
        
        // Navigate to dashboard
        context.goNamed(RouteNames.dashboard);
      }
    } catch (e) {
      // Track 2FA verification failure
      analytics.logEventSafely(
        name: AnalyticsConstants.event2FAVerificationFailed,
        parameters: {
          AnalyticsConstants.paramErrorType: AnalyticsConstants.errorTypeAuth,
          AnalyticsConstants.paramErrorMessage: e.toString(),
          AnalyticsConstants.paramSuccess: false,
        },
      );
      
      // Report error to Crashlytics
      analytics.crashlytics.recordAuthError(
        operation: '2fa_verification',
        error: e,
      );
      
      if (mounted) {
        setState(() {
          _errorMessage = e.toString().replaceFirst('Exception: ', '');
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            spacing: 15,
            children: [
              Text("Verification", style: theme.textTheme.displayMedium),
              Text(
                "Enter the 6-digit code from your authenticator app.",
                style: theme.textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 10),
              Center(
                child: ThemedPinput(
                  length: 6,
                  controller: _pinController,
                  onCompleted: (pin) {
                    setState(() => _enteredPin = pin);
                    print('Completed: $pin');
                  },
                  onChanged: (pin) {
                    setState(() {
                      _enteredPin = pin;
                      _errorMessage = null; // Clear error when user starts typing
                    });
                    print('Changed: $pin');
                  },
                ),
              ),
              // Error message display
              if (_errorMessage != null)
                Container(
                  padding: const EdgeInsets.all(12),
                  margin: const EdgeInsets.only(top: 10),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.red.shade200),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.error_outline, color: Colors.red.shade600, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _errorMessage!,
                          style: TextStyle(color: Colors.red.shade600, fontSize: 14),
                        ),
                      ),
                    ],
                  ),
                ),
              SizedBox(height: 10),
              CommonAppButton(
                type: CommonButtonType.primary,
                text: _isLoading ? 'Verifying...' : 'Verify',
                onPressed: _isLoading ? null : _verify2FA,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ThemedPinput extends StatelessWidget {
  final int length;
  final Function(String)? onCompleted;
  final Function(String)? onChanged;
  final String? Function(String?)? validator;
  final TextEditingController? controller;
  final bool obscureText;
  final bool showCursor;
  final bool autofocus;
  final PinputAutovalidateMode autovalidateMode;

  const ThemedPinput({
    super.key,
    this.length = 6,
    this.onCompleted,
    this.onChanged,
    this.validator,
    this.controller,
    this.obscureText = false,
    this.showCursor = true,
    this.autofocus = false,
    this.autovalidateMode = PinputAutovalidateMode.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Pinput(
      length: length,
      controller: controller,
      onCompleted: onCompleted,
      onChanged: onChanged,
      validator: validator,
      obscureText: obscureText,
      showCursor: showCursor,
      autofocus: autofocus,
      pinputAutovalidateMode: autovalidateMode,
      defaultPinTheme: MaterialTheme.pinputDefaultTheme(colorScheme),
      focusedPinTheme: MaterialTheme.pinputFocusedTheme(colorScheme),
      submittedPinTheme: MaterialTheme.pinputSubmittedTheme(colorScheme),
      followingPinTheme: MaterialTheme.pinputFollowingTheme(colorScheme),
      errorPinTheme: MaterialTheme.pinputErrorTheme(colorScheme),
      disabledPinTheme: MaterialTheme.pinputDisabledTheme(colorScheme),
      cursor: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Container(
            margin: const EdgeInsets.only(bottom: 9),
            width: 22,
            height: 1,
            color: colorScheme.primary,
          ),
        ],
      ),
      hapticFeedbackType: HapticFeedbackType.lightImpact,
      closeKeyboardWhenCompleted: true,
    );
  }
}
