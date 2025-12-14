# Secure Wallet Pro

## Overview

Secure Wallet Pro is a personal finance management mobile application for Android and iOS. It enables users to track, manage, and analyze various financial assets and investment instruments including fixed deposits, recurring deposits, national savings certificates, stocks, mutual funds, cryptocurrencies, PPF accounts, jewelry, bank accounts, credit cards, and charitable donations. The application communicates with a backend API and implements security measures including Firebase Authentication with two-factor authentication (2FA) and HMAC request signing.

## Tech Stack

- **Flutter SDK**: ^3.8.1
- **Dart SDK**: ^3.8.1
- **State Management**: Riverpod (flutter_riverpod ^3.0.0)
- **Routing**: GoRouter (go_router ^16.2.1)
- **Networking**: Dio (dio ^5.9.0)
- **Backend Services**: Firebase (Authentication, Analytics, Crashlytics)
- **Local Storage**: SharedPreferences, FlutterSecureStorage

### Major Packages

| Category         | Package                                              | Purpose                                                |
| ---------------- | ---------------------------------------------------- | ------------------------------------------------------ |
| State Management | flutter_riverpod                                     | Application state management                           |
| Networking       | dio, pretty_dio_logger                               | HTTP client with request logging                       |
| Authentication   | firebase_auth                                        | Firebase Authentication integration                    |
| Analytics        | firebase_analytics                                   | User behavior tracking                                 |
| Crash Reporting  | firebase_crashlytics                                 | Error and crash reporting                              |
| Security         | flutter_secure_storage, crypto                       | Secure key storage and HMAC signing                    |
| Navigation       | go_router                                            | Declarative routing                                    |
| UI Components    | pinput, fl_chart, flutter_animate                    | PIN input, charts, animations                          |
| File Handling    | file_picker, flutter_pdfview, photo_view             | Document and image viewing                             |
| Device Info      | device_info_plus, package_info_plus                  | Device identification                                  |
| Utilities        | intl, url_launcher, share_plus, cached_network_image | Date formatting, URL launching, sharing, image caching |

## Project Architecture

The project follows a **Feature-First Clean Architecture** pattern with clear separation of concerns. Each feature module contains three layers:

```
lib/
├── main.dart                 # Application entry point
├── app.dart                  # Root MaterialApp configuration
├── firebase_options.dart     # Firebase configuration (generated)
├── core/                     # Shared infrastructure
│   ├── constants/            # App-wide constants (theme, API endpoints, analytics)
│   ├── network/              # Dio client and interceptors
│   ├── providers/            # Global Riverpod providers
│   ├── services/             # Core services (analytics, crashlytics, security)
│   └── utils/                # Utility functions (validators, formatters)
├── feature/                  # Feature modules
│   ├── auth/                 # Authentication (login, 2FA, forgot password)
│   ├── home/                 # Dashboard and analytics
│   ├── fd/                   # Fixed Deposits management
│   ├── rd/                   # Recurring Deposits management
│   ├── nsc/                  # National Savings Certificates
│   ├── ppf/                  # Public Provident Fund
│   ├── stock/                # Stock portfolio management
│   ├── mutual_fund/          # Mutual Fund investments
│   ├── crypto/               # Cryptocurrency portfolio
│   ├── jewelry/              # Jewelry valuation and inventory
│   ├── bank_account/         # Bank account management
│   ├── credit_card/          # Credit card tracking
│   └── donation/             # Charitable donation tracking
├── route/                    # Route definitions and names
└── shared/                   # Shared UI components and models
    ├── models/               # Common data models
    ├── screens/              # Shared screens
    └── widgets/              # Reusable widgets (forms, charts, buttons)
```

### Feature Module Structure

Each feature module follows a consistent structure:

```
feature/{feature_name}/
├── data/
│   ├── models/               # Data transfer objects
│   ├── repositories/         # Repository implementations
│   └── services/             # API service classes
├── domain/
│   ├── models/               # Domain entities
│   ├── repositories/         # Repository interfaces
│   └── usecases/             # Business logic use cases
└── presentation/
    ├── providers/            # Riverpod state providers
    ├── widgets/              # Feature-specific widgets
    └── {screen}_screen.dart  # Screen implementations
```

## Features

### Authentication

- Email/password login with Firebase Authentication
- Two-factor authentication (2FA) using authenticator apps
- Forgot password flow
- Device registration with HMAC secret key generation
- Secure token management with automatic refresh

### Dashboard

- Portfolio overview with total value display
- Money by category pie chart visualization
- Quick actions (Add Money, Transfer, Invest)
- Investment category navigation
- Responsive layout supporting mobile, tablet, and desktop

### Investment Tracking

- **Fixed Deposits (FD)**: Create, view, edit deposits with document attachments
- **Recurring Deposits (RD)**: Track monthly installments and maturity
- **National Savings Certificates (NSC)**: Interest calculation and document management
- **Public Provident Fund (PPF)**: Contribution tracking with fiscal year status
- **Stocks**: Portfolio management with real-time price updates
- **Mutual Funds**: SIP tracking, NAV updates, transaction history
- **Cryptocurrency**: Portfolio tracking with price updates

### Asset Management

- **Jewelry**: Gold and silver inventory with purity-based valuation
- **Bank Accounts**: Account tracking and summary
- **Credit Cards**: Card details and management

### Additional Features

- **Donations**: Charitable contribution tracking with salary settings
- **Document Management**: File upload, PDF viewing, and image gallery
- **Data Export**: PDF and CSV generation for reports

## Project Structure

### Core Directory

| Directory         | Description                                                                             |
| ----------------- | --------------------------------------------------------------------------------------- |
| `core/constants/` | Application constants including theme definitions, API endpoints, analytics event names |
| `core/network/`   | Dio HTTP client with interceptors for auth, HMAC signing, device ID, and logging        |
| `core/services/`  | Analytics, Crashlytics, device ID, document API, HMAC signature, and security services  |
| `core/utils/`     | Currency formatting, file download helpers, form validators                             |
| `core/providers/` | Global Riverpod providers for analytics                                                 |

### Network Interceptors

The application implements a layered interceptor chain:

1. **DeviceIdInterceptor**: Adds unique device identifier to requests
2. **AuthInterceptor**: Attaches Firebase ID token to Authorization header
3. **HMACInterceptor**: Signs requests with HMAC-SHA256 for API security
4. **LoggingInterceptor**: Request/response logging for debugging

### Shared Components

- **Charts**: Pie chart, line chart, and advanced stock chart widgets
- **Common Widgets**: Text form fields, buttons, loading indicators, SVG viewer
- **Document Section**: Reusable document upload and viewing component

## Setup Instructions

### Prerequisites

1. **Flutter SDK**: Install Flutter 3.8.1 or higher
2. **Dart SDK**: Included with Flutter
3. **Android Studio** or **Xcode**: For platform-specific development
4. **Firebase Project**: Required for authentication and analytics

### Installation

1. Clone the repository:

```bash
git clone <repository-url>
cd secure_wallet_pro_frontend
```

2. Create environment configuration file `.env` in the project root:

```
BASE_URL_LOCAL=<local-api-url>
BASE_URL_PROD=<production-api-url>
API_PREFIX=/api/v1
```

3. Install dependencies:

```bash
flutter pub get
```

4. Configure Firebase:
   - The project uses Firebase project `investinsight-69751`
   - Firebase configuration files are already present:
     - Android: `android/app/google-services.json`
     - iOS: `ios/Runner/GoogleService-Info.plist`
   - To use your own Firebase project, run:

```bash
flutterfire configure
```

5. Generate app icons (optional):

```bash
flutter pub run flutter_launcher_icons
```

### Running the Application

**Debug Mode** (uses local API URL):

```bash
flutter run
```

**Release Mode** (uses production API URL):

```bash
flutter run --release
```

### Platform-Specific Setup

#### Android

- Minimum SDK: 23
- Target SDK: Latest (set by Flutter)
- NDK Version: 27.0.12077973
- Namespace: `com.securewallet.pro.secure_wallet_pro_frontend`

#### iOS

- Bundle ID: `com.securewallet.pro.secureWalletProFrontend`
- Requires valid signing configuration for device testing

## Configuration

### Environment Variables

The application uses `flutter_dotenv` for environment configuration. Variables are loaded from `.env`:

| Variable         | Description                          |
| ---------------- | ------------------------------------ |
| `BASE_URL_LOCAL` | API base URL for debug builds        |
| `BASE_URL_PROD`  | API base URL for release builds      |
| `API_PREFIX`     | API version prefix (e.g., `/api/v1`) |

### Firebase Services

| Service              | Purpose                      | Collection Enabled  |
| -------------------- | ---------------------------- | ------------------- |
| Firebase Auth        | User authentication with 2FA | Always              |
| Firebase Analytics   | Usage tracking               | Release builds only |
| Firebase Crashlytics | Crash reporting              | Release builds only |

### API Security

The application implements HMAC-SHA256 request signing:

1. Device registers and receives an HMAC secret key from the server
2. Secret key is stored in Flutter Secure Storage
3. Each request includes:
   - `X-Device-Id`: Unique device identifier
   - `X-Timestamp`: Request timestamp
   - `X-Signature`: HMAC-SHA256 signature of request payload

### Theme Configuration

The application supports:

- Light and dark theme modes
- System theme detection
- Material 3 design system
- Custom color schemes with primary color `#1a6585`
- Lato font family via Google Fonts

## Testing

### Existing Tests

The project contains a single widget test file:

**Location**: `test/widget_test.dart`

**Status**: Contains boilerplate counter test from Flutter project template. This test does not reflect actual application behavior.

### Running Tests

```bash
flutter test
```

### Test Coverage

Comprehensive test coverage is not implemented. The existing test file is a template placeholder.

## Build and Release

### Android

**Debug APK**:

```bash
flutter build apk --debug
```

**Release APK**:

```bash
flutter build apk --release
```

**App Bundle (Play Store)**:

```bash
flutter build appbundle --release
```

Note: Release builds require proper signing configuration in `android/app/build.gradle.kts`.

### iOS

**Debug Build**:

```bash
flutter build ios --debug
```

**Release Build**:

```bash
flutter build ios --release
```

Note: Requires valid Apple Developer signing certificates and provisioning profiles.

## Known Limitations

1. **Web Platform**: Firebase configuration is not set up for web; attempting to run on web will throw an `UnsupportedError`.

2. **Desktop Platforms**: Firebase is not configured for macOS, Windows, or Linux.

3. **Test Coverage**: The project lacks unit tests, widget tests, and integration tests. The existing test file is a non-functional template.

4. **Release Signing**: Android release builds use debug signing keys; production deployment requires proper keystore configuration.

5. **Hardcoded User Name**: The dashboard displays a hardcoded user name ("Anand Patel") instead of fetching from user profile.

6. **Debug Credentials**: Login screen pre-fills email and password in debug mode for development convenience.

## Future Improvements

1. **Test Implementation**: Develop comprehensive unit, widget, and integration tests for all features.

2. **Web Support**: Configure Firebase and implement responsive UI for web platform deployment.

3. **Offline Support**: Implement local caching and offline-first architecture using SQLite or Hive.

4. **Biometric Authentication**: The analytics service references biometric events but implementation is not present.

5. **Push Notifications**: Firebase Messaging integration for transaction alerts and reminders.

6. **CI/CD Pipeline**: Implement GitHub Actions or similar for automated testing and deployment.

7. **Flavor Configuration**: Set up build flavors for development, staging, and production environments.

8. **User Profile**: Implement user profile management to replace hardcoded dashboard greeting.

9. **Expense Tracking**: The dashboard references expense tracking but feature implementation is not present.

10. **AI Insights**: The dashboard references AI insights but feature implementation is not present.
