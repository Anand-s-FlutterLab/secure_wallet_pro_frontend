/// Analytics constants for consistent event tracking across the app
class AnalyticsConstants {
  // Screen Names
  static const String screenLogin = 'login_screen';
  static const String screenRegister = 'register_screen';
  static const String screenVerification = 'verification_screen';
  static const String screenHome = 'home_screen';
  static const String screenWallet = 'wallet_screen';
  static const String screenTransactions = 'transactions_screen';
  static const String screenSettings = 'settings_screen';
  static const String screenProfile = 'profile_screen';
  static const String screenSecurity = 'security_screen';

  // Event Names - Authentication
  static const String eventLogin = 'login';
  static const String eventLoginSuccess = 'login_success';
  static const String eventLoginFailure = 'login_failure';
  static const String eventSignUp = 'sign_up';
  static const String eventSignUpSuccess = 'sign_up_success';
  static const String eventSignUpFailure = 'sign_up_failure';
  static const String eventLogout = 'logout';
  static const String eventPasswordReset = 'password_reset';
  static const String eventPasswordResetSuccess = 'password_reset_success';

  // Event Names - 2FA
  static const String event2FASetup = 'two_factor_auth_setup';
  static const String event2FAEnabled = 'two_factor_auth_enabled';
  static const String event2FADisabled = 'two_factor_auth_disabled';
  static const String event2FAVerified = 'two_factor_auth_verified';
  static const String event2FAVerificationFailed = 'two_factor_auth_verification_failed';

  // Event Names - Biometric
  static const String eventBiometricSetup = 'biometric_auth_setup';
  static const String eventBiometricEnabled = 'biometric_auth_enabled';
  static const String eventBiometricDisabled = 'biometric_auth_disabled';
  static const String eventBiometricVerified = 'biometric_auth_verified';
  static const String eventBiometricFailed = 'biometric_auth_failed';

  // Event Names - Wallet
  static const String eventWalletCreated = 'wallet_created';
  static const String eventWalletViewed = 'wallet_viewed';
  static const String eventWalletBackup = 'wallet_backup';
  static const String eventWalletRestore = 'wallet_restore';
  static const String eventWalletDelete = 'wallet_delete';

  // Event Names - Transactions
  static const String eventTransactionInitiated = 'transaction_initiated';
  static const String eventTransactionCompleted = 'transaction_completed';
  static const String eventTransactionFailed = 'transaction_failed';
  static const String eventTransactionCancelled = 'transaction_cancelled';
  static const String eventTransactionViewed = 'transaction_viewed';
  static const String eventTransactionHistoryViewed = 'transaction_history_viewed';

  // Event Names - Security
  static const String eventSecuritySettingsViewed = 'security_settings_viewed';
  static const String eventPinChanged = 'pin_changed';
  static const String eventPasswordChanged = 'password_changed';
  static const String eventSecurityQuestionSet = 'security_question_set';

  // Event Names - App Usage
  static const String eventAppOpened = 'app_opened';
  static const String eventAppBackgrounded = 'app_backgrounded';
  static const String eventAppForegrounded = 'app_foregrounded';
  static const String eventScreenViewed = 'screen_viewed';
  static const String eventButtonPressed = 'button_pressed';
  static const String eventFeatureUsed = 'feature_used';

  // Event Names - Errors
  static const String eventAppError = 'app_error';
  static const String eventApiError = 'api_error';
  static const String eventAuthError = 'auth_error';
  static const String eventWalletError = 'wallet_error';
  static const String eventUIError = 'ui_error';

  // Parameter Names
  static const String paramMethod = 'method';
  static const String paramScreen = 'screen';
  static const String paramScreenClass = 'screen_class';
  static const String paramUserId = 'user_id';
  static const String paramTransactionType = 'transaction_type';
  static const String paramTransactionId = 'transaction_id';
  static const String paramAmount = 'amount';
  static const String paramCurrency = 'currency';
  static const String paramErrorType = 'error_type';
  static const String paramErrorMessage = 'error_message';
  static const String paramErrorCode = 'error_code';
  static const String paramFeatureName = 'feature_name';
  static const String paramButtonName = 'button_name';
  static const String paramDuration = 'duration';
  static const String paramSuccess = 'success';
  static const String paramAttempts = 'attempts';
  static const String paramSource = 'source';
  static const String paramDestination = 'destination';

  // User Properties
  static const String userPropertyAuthMethod = 'auth_method';
  static const String userProperty2FAEnabled = 'two_factor_enabled';
  static const String userPropertyBiometricEnabled = 'biometric_enabled';
  static const String userPropertyWalletCount = 'wallet_count';
  static const String userPropertyLastLoginDate = 'last_login_date';
  static const String userPropertyAccountAge = 'account_age_days';
  static const String userPropertyAppVersion = 'app_version';
  static const String userPropertyDeviceType = 'device_type';
  static const String userPropertyPlatform = 'platform';

  // Transaction Types
  static const String transactionTypeSend = 'send';
  static const String transactionTypeReceive = 'receive';
  static const String transactionTypeSwap = 'swap';
  static const String transactionTypeStake = 'stake';
  static const String transactionTypeUnstake = 'unstake';

  // Authentication Methods
  static const String authMethodEmail = 'email';
  static const String authMethodPhone = 'phone';
  static const String authMethodGoogle = 'google';
  static const String authMethodApple = 'apple';
  static const String authMethodBiometric = 'biometric';
  static const String authMethod2FA = 'two_factor';

  // Error Types
  static const String errorTypeNetwork = 'network';
  static const String errorTypeAuth = 'authentication';
  static const String errorTypeValidation = 'validation';
  static const String errorTypePermission = 'permission';
  static const String errorTypeTimeout = 'timeout';
  static const String errorTypeUnknown = 'unknown';

  // Feature Names
  static const String featureWalletCreation = 'wallet_creation';
  static const String featureTransactionSend = 'transaction_send';
  static const String featureTransactionReceive = 'transaction_receive';
  static const String featureBiometricAuth = 'biometric_auth';
  static const String feature2FA = 'two_factor_auth';
  static const String featureBackup = 'wallet_backup';
  static const String featureRestore = 'wallet_restore';
}
