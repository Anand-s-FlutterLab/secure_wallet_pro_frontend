# Fixed Deposit (FD) Feature Documentation

## Overview
Comprehensive Fixed Deposit management feature integrated into the Secure Wallet app, following existing architectural patterns and design principles.

## Features Implemented

### 1. **FD Dashboard Screen** (`fd_dashboard_screen.dart`)
- **Summary Cards**: Display total investment, expected returns, active FDs, and average interest rate
- **Status Filtering**: Filter FDs by status (active, matured, closed)
- **Lazy Loading**: Pagination with infinite scroll (10 items per page)
- **Pull-to-Refresh**: Refresh data with swipe gesture
- **Skeleton Loaders**: Beautiful loading states during data fetch
- **Animations**: Staggered fade-in animations for smooth UX
- **Empty/Error States**: User-friendly messages when no data or errors occur

### 2. **FD Details Screen** (`fd_details_screen.dart`)
- **Comprehensive Details**: All FD information organized in sections
  - Bank Details (Bank name, branch, IFSC code)
  - Investment Details (FD number, principal, interest rate, tenure)
  - Maturity Details (Purchase/maturity dates, expected returns)
  - Nominee Details (Name, relationship, share percentage)
  - Premature Withdrawal Info (Penalty rates, minimum tenure)
  - Documents (View uploaded certificates and files)
- **Action Buttons**: Delete FD with confirmation dialog
- **Hero Animations**: Smooth transitions between screens
- **Document Viewer**: Clickable document cards with metadata and navigation to full-screen viewer

### 3. **Create FD Screen** (`create_fd_screen.dart`)
- **Multi-Step Form**: 4-step wizard for easy data entry
  - Step 1: Bank Details
  - Step 2: Investment Details (with auto-calculation of maturity amount)
  - Step 3: Nominee Details
  - Step 4: Document Upload
- **File Upload**: Support for multiple files (JPG, PNG, PDF)
- **Form Validation**: Real-time validation with user-friendly error messages
- **Auto-Calculation**: Automatic maturity amount calculation based on principal, rate, and tenure
- **Progress Indicator**: Visual progress bar showing current step
- **Date Picker**: Calendar widget for selecting purchase date

### 4. **Document Viewer Screen** (`document_viewer_screen.dart`)
- **Full-Screen Image Viewer**: Pinch-to-zoom, pan, and rotate support for images
- **PDF Support**: Open PDFs in external browser
- **Presigned URL Management**: Automatic URL refresh when expired
- **Loading States**: Progress indicators during document fetch
- **Error Handling**: Retry mechanism for failed loads
- **Actions**: Refresh URL, open in browser, download document

### 5. **FD API Service** (`fd_api_service.dart`)
- **API Methods**:
  - `getFDSummary()` - Get summary statistics
  - `getFDList()` - Get paginated list with filters
  - `getFDDetails(id)` - Get detailed FD information
  - `createFDWithFiles()` - Create new FD with file uploads
  - `updateFD(id, data)` - Update existing FD
  - `deleteFD(id)` - Delete FD
- **Error Handling**: Consistent error handling with user-friendly messages
- **Analytics Integration**: Track all API calls and errors
- **Crashlytics Integration**: Report errors for monitoring

### 6. **Document API Service** (`document_api_service.dart`)
- **API Methods**:
  - `downloadDocument(documentId)` - Download document bytes
  - `getPresignedUrl(documentId)` - Get fresh presigned URL
  - `isUrlValid(expiresAt)` - Check URL validity
- **Automatic Authentication**: Uses AuthInterceptor for token handling
- **Error Handling**: Comprehensive error messages

### 7. **Data Models**
- **FDModel** (`fd_model.dart`):
  - Complete FD data structure
  - Helper methods: `getDaysToMaturity()`, `isMatured()`, `getExpectedReturns()`
  - JSON serialization/deserialization
- **FDDocument** (`fd_model.dart`):
  - Document metadata and file information
  - Extended fields: presignedUrl, urlExpiresAt, downloadEndpoint, isImage, isPdf, fileExtension
  - Helper: `getFormattedFileSize()`
- **FDSummaryModel** (`fd_summary_model.dart`):
  - Summary statistics
  - Helper: `getReturnPercentage()`
- **FDListResponse** (`fd_summary_model.dart`):
  - Paginated list response wrapper

## Architecture

### File Structure
```
lib/
├── core/
│   ├── constants/
│   │   └── api_endpoints.dart (file download/presigned URL endpoints)
│   └── services/
│       └── document_api_service.dart
└── feature/fd/
    ├── data/
    │   └── services/
    │       └── fd_api_service.dart
    ├── domain/
    │   └── models/
    │       ├── fd_model.dart (includes FDDocument with extended fields)
    │       └── fd_summary_model.dart
    └── presentation/
        ├── fd_dashboard_screen.dart
        ├── fd_details_screen.dart (clickable document cards)
        ├── create_fd_screen.dart
        └── document_viewer_screen.dart (NEW)
```

### Design Patterns Used
1. **Singleton Pattern**: API service instances
2. **Repository Pattern**: Service layer for API calls
3. **Model-View Pattern**: Separation of data and UI
4. **Factory Pattern**: Model creation from JSON

## API Integration

### Base URL Configuration
Uses existing DioClient with automatic token authentication via AuthInterceptor.

### Endpoints Added to `api_endpoints.dart`
```dart
// FD Endpoints
static const String fdBase = '/fd';
static const String fdWithFiles = '/fd/with-files';
static const String fdSummary = '/fd/summary';
static String fdById(String id) => '/fd/$id';
static String fdList({...}) => '/fd?status=...';

// File/Document Endpoints
static const String filesBase = '/files';
static String fileDownload(String documentId) => '/files/download/$documentId';
static String filePresignedUrl(String documentId) => '/files/presigned-url/$documentId';
```

### Authentication
All API calls automatically include Firebase ID token via AuthInterceptor (no manual token handling required).

## UI/UX Features

### Design System Compliance
- **Material 3 Design**: Follows Material 3 color scheme and components
- **Consistent Styling**: Uses theme colors, typography, and spacing
- **Responsive Design**: Adapts to different screen sizes
- **Accessibility**: Proper contrast ratios and touch targets

### Animations
1. **Staggered Animations**: Cards fade in with progressive delays
2. **Hero Animations**: Smooth transitions between screens
3. **Page Transitions**: Smooth wizard navigation
4. **Loading States**: Skeleton loaders and progress indicators

### User Feedback
- **Snackbars**: Success/error messages
- **Loading Indicators**: During API calls
- **Empty States**: Helpful messages when no data
- **Error States**: Retry buttons and error descriptions
- **Confirmation Dialogs**: For destructive actions (delete)

## Performance Optimizations

1. **Lazy Loading**: Load FDs in batches of 10
2. **Pagination**: Efficient data loading with offset/limit
3. **RepaintBoundary**: Optimize animations and scrolling
4. **AutomaticKeepAliveClientMixin**: Preserve state when navigating
5. **Skeleton Loaders**: Perceived performance improvement
6. **Image Caching**: Efficient document thumbnail handling

## Dependencies Added

```yaml
dependencies:
  intl: ^0.19.0                    # Date and number formatting
  file_picker: ^8.0.0              # File upload functionality
  url_launcher: ^6.3.1             # Open URLs in browser
  cached_network_image: ^3.4.1     # Efficient image caching
  photo_view: ^0.15.0              # Image zoom and pan viewer
```

## Navigation Integration

### From Dashboard
Tapping the "Fixed Deposits" card navigates to `FDDashboardScreen`:
```dart
Navigator.push(
  context,
  MaterialPageRoute(
    builder: (context) => const FDDashboardScreen(),
  ),
);
```

### Screen Flow
```
Dashboard → FD Dashboard → FD Details → Document Viewer (Tap on document)
            ↓                  ↓
         Create FD      Delete/Edit FD
      (Multi-step wizard)
```

## Usage Examples

### Navigate to FD Dashboard
```dart
Navigator.push(
  context,
  MaterialPageRoute(
    builder: (context) => const FDDashboardScreen(),
  ),
);
```

### Create New FD
```dart
final result = await Navigator.push(
  context,
  MaterialPageRoute(
    builder: (context) => const CreateFDScreen(),
  ),
);
if (result == true) {
  // Refresh FD list
}
```

### View FD Details
```dart
Navigator.push(
  context,
  MaterialPageRoute(
    builder: (context) => FDDetailsScreen(fdId: fdId),
  ),
);
```

### View Document
```dart
Navigator.push(
  context,
  MaterialPageRoute(
    builder: (context) => DocumentViewerScreen(document: fdDocument),
  ),
);
```

## API Request/Response Examples

### Create FD with Files
```dart
await fdApiService.createFDWithFiles(
  investmentName: 'HDFC Bank FD',
  bankName: 'HDFC Bank',
  branchName: 'Main Branch',
  ifscCode: 'HDFC0000001',
  fdNumber: 'FD123456789',
  certificateNumber: 'CERT789',
  principalAmount: 100000,
  interestRate: 7.5,
  tenureMonths: 12,
  fdType: 'regular',
  purchaseDate: '2024-01-01',
  maturityAmount: 107500,
  nomineeName: 'John Doe',
  nomineeRelationship: 'Spouse',
  autoRenewal: false,
  specialInstructions: 'Auto-renewal not required',
  files: [multipartFile1, multipartFile2],
);
```

### Get FD List
```dart
final response = await fdApiService.getFDList(
  status: 'active',
  limit: 10,
  offset: 0,
  sortBy: 'created_at',
  sortOrder: 'DESC',
);
```

## Error Handling

All errors are handled consistently:
1. **DioException**: Network and HTTP errors
2. **Validation Errors**: Form validation feedback
3. **User-Friendly Messages**: Clear error descriptions
4. **Retry Options**: Allow users to retry failed operations
5. **Crashlytics Reporting**: Automatic error reporting for monitoring

## Testing Recommendations

### Unit Tests
- Test FDModel serialization/deserialization
- Test FDSummaryModel calculations
- Test API endpoint URL generation

### Widget Tests
- Test form validation in CreateFDScreen
- Test navigation flows
- Test empty/error state displays

### Integration Tests
- Test complete create FD flow
- Test pagination and lazy loading
- Test file upload functionality

## Future Enhancements

1. **FD Calculator**: Standalone calculator for maturity amount
2. **Renewal Management**: Handle FD renewals
3. **Interest Payment Tracking**: Track interest payouts
4. **Nomination Changes**: Edit nominee details
5. **Premature Closure**: Handle early withdrawal
6. **FD Comparison**: Compare different FD options
7. **Export Reports**: PDF/Excel export of FD details
8. **Reminders**: Maturity date notifications
9. **Charts**: Visualize FD portfolio distribution
10. **Search/Sort**: Advanced filtering options

## Best Practices Followed

1. ✅ **Existing Patterns**: Followed AuthApiService pattern
2. ✅ **Design Consistency**: Matches dashboard UI design
3. ✅ **Error Handling**: Comprehensive error management
4. ✅ **Analytics Integration**: Track all user actions
5. ✅ **Performance**: Lazy loading and optimizations
6. ✅ **Accessibility**: Material 3 compliance
7. ✅ **Code Quality**: Clean, documented, and maintainable
8. ✅ **User Experience**: Smooth animations and feedback

## Troubleshooting

### Missing Dependencies
Run: `flutter pub get`

### API Errors
- Check `.env` file for correct BASE_URL
- Verify Firebase authentication is working
- Check network connectivity

### File Upload Issues
- Ensure file size is under 10MB
- Check file format (JPG, PNG, PDF only)
- Verify storage permissions

## Support

For issues or questions:
1. Check existing API documentation
2. Review Firebase Analytics for error patterns
3. Check Crashlytics for error reports
4. Review this documentation

---

**Version**: 1.0.0  
**Last Updated**: September 30, 2025  
**Author**: Secure Wallet Development Team
