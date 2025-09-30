# Document Viewer Implementation Guide

## Overview
Complete implementation of document download and viewing functionality for FD certificates and other financial documents in the Secure Wallet app.

## Features Implemented

### 1. **Document Viewer Screen** (`document_viewer_screen.dart`)
A full-featured document viewer with the following capabilities:

#### Image Viewer
- **Full-Screen Display**: Images displayed in immersive full-screen mode with black background
- **Pinch-to-Zoom**: PhotoView integration for smooth zoom and pan gestures
- **High-Quality Display**: Cached network images for optimal performance
- **Loading States**: Progress indicator showing download progress
- **Error Handling**: Retry mechanism for failed image loads

#### PDF Support
- **Browser Integration**: Opens PDFs in external browser using url_launcher
- **User-Friendly UI**: Clear instructions and prominent "Open in Browser" button
- **File Information**: Displays filename and file type

#### URL Management
- **Presigned URL Support**: Handles time-limited presigned URLs from backend
- **Automatic Refresh**: Checks URL validity and refreshes when expired
- **Manual Refresh**: User can manually refresh URL via menu
- **Expiry Checking**: Validates URL expiration before use

#### User Actions
- **Download File**: Save document to device with progress tracking
- **Open in Browser**: Launch document in external browser
- **Refresh URL**: Get fresh presigned URL when expired
- **Close Viewer**: Return to previous screen
- **Menu Options**: Access additional actions via popup menu

#### Download Features
- **Progress Tracking**: Real-time download progress indicator (0-100%)
- **Unique Filenames**: Timestamp-based naming prevents file overwrites
- **Custom Location**: Downloads saved to `Downloads/Secure Wallet Pro/`
- **Permission Handling**: Automatic storage permission requests
- **Error Recovery**: Retry option on download failures
- **Success Feedback**: Shows saved file path in snackbar

### 2. **Document API Service** (`document_api_service.dart`)
Centralized service for all document operations:

#### Methods
```dart
// Download document as bytes with progress tracking
Future<List<int>> downloadDocument(
  String documentId, {
  void Function(double progress)? onProgress,
})

// Get fresh presigned URL with expiration
Future<Map<String, dynamic>> getPresignedUrl(String documentId)

// Check if presigned URL is still valid
bool isUrlValid(DateTime? expiresAt)
```

#### Features
- **Singleton Pattern**: Single instance across app
- **Automatic Authentication**: Uses existing AuthInterceptor
- **Error Handling**: Comprehensive error messages
- **Type Safety**: Strongly typed responses

### 3. **Enhanced FD Document Model**
Extended `FDDocument` class with new fields:

```dart
final String? presignedUrl;           // Pre-signed URL for direct access
final DateTime? urlExpiresAt;         // URL expiration timestamp
final String? downloadEndpoint;       // API endpoint for download
final String? presignedUrlEndpoint;   // API endpoint for URL refresh
final bool? isImage;                  // True if file is an image
final bool? isPdf;                    // True if file is a PDF
final String? fileExtension;          // File extension (jpg, png, pdf)
```

### 4. **Clickable Document Cards**
Updated FD Details Screen with interactive document cards:

- **Tap to View**: Tap any document card to open in full-screen viewer
- **Visual Feedback**: InkWell ripple effect on tap
- **Navigation Indicator**: Chevron icon showing card is tappable
- **Document Metadata**: Displays filename, size, type, and primary badge

### 5. **File Download Helper** (`file_download_helper.dart`)
Utility class for managing file downloads and storage:

#### Methods
```dart
// Request storage permission
static Future<bool> requestStoragePermission()

// Get Downloads/Secure Wallet Pro directory
static Future<Directory> getDownloadsDirectory()

// Generate unique filename with timestamp
static String generateUniqueFilename(String originalFilename)

// Save file to device storage
static Future<String> saveFile({
  required List<int> bytes,
  required String filename,
  bool makeUnique = true,
})

// Utility methods
static String getFileSizeString(int bytes)
static Future<bool> fileExists(String path)
static Future<void> deleteFile(String path)
```

#### Features
- **Smart Permissions**: Handles Android 13+ without storage permissions
- **Custom Directory**: Creates `Downloads/Secure Wallet Pro` folder
- **Unique Naming**: Adds timestamp to prevent file overwrites
- **Cross-Platform**: Works on both Android and iOS
- **Error Handling**: Comprehensive error messages

### 6. **API Endpoints**
Added new endpoints to `api_endpoints.dart`:

```dart
// File/Document endpoints
static const String filesBase = '/files';
static String fileDownload(String documentId) => '/files/download/$documentId';
static String filePresignedUrl(String documentId) => '/files/presigned-url/$documentId';
```

## Dependencies Added

```yaml
url_launcher: ^6.3.1             # Open URLs in external browser
cached_network_image: ^3.4.1     # Efficient image loading and caching
photo_view: ^0.15.0              # Image viewer with zoom and pan
path_provider: ^2.1.5            # Access to device directories
permission_handler: ^11.3.1      # Handle storage permissions
```

## Architecture

### Flow Diagram
```
User taps document in FD Details
         ↓
Check if presignedUrl exists and is valid
         ↓
    ┌────┴────┐
    │ Valid?  │
    └────┬────┘
         │
    ┌────┴────┐
   YES       NO
    │         │
    │    Call getPresignedUrl()
    │         │
    └────┬────┘
         ↓
  Open Document Viewer
         ↓
    ┌────┴────┐
    │  Image? │
    └────┬────┘
         │
    ┌────┴────┐
   YES       NO (PDF)
    │         │
PhotoView   Browser
```

### Component Structure
```
DocumentViewerScreen (StatefulWidget)
├── AppBar
│   ├── Close button
│   ├── Document filename
│   └── Actions menu
│       ├── Open in browser
│       └── Refresh URL
└── Body (based on state)
    ├── Loading State
    ├── Error State
    ├── Image Viewer (PhotoView)
    └── PDF Placeholder
```

## Usage Examples

### 1. View Document from FD Details
```dart
// In fd_details_screen.dart
InkWell(
  onTap: () {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DocumentViewerScreen(document: doc),
      ),
    );
  },
  child: DocumentCard(...),
)
```

### 2. Download Document with Progress
```dart
final documentService = DocumentApiService();
final bytes = await documentService.downloadDocument(
  documentId,
  onProgress: (progress) {
    print('Download progress: ${(progress * 100).toStringAsFixed(0)}%');
  },
);

// Save to device storage with unique filename
final filePath = await FileDownloadHelper.saveFile(
  bytes: bytes,
  filename: 'certificate.pdf',
  makeUnique: true, // Adds timestamp to prevent overwrites
);
print('Saved to: $filePath');
```

### 3. Refresh Presigned URL
```dart
final documentService = DocumentApiService();
final urlData = await documentService.getPresignedUrl(documentId);
final newUrl = urlData['presignedUrl'];
final expiresAt = DateTime.parse(urlData['urlExpiresAt']);
```

### 4. Check URL Validity
```dart
final documentService = DocumentApiService();
final isValid = documentService.isUrlValid(document.urlExpiresAt);
if (!isValid) {
  // Refresh URL
}
```

### 5. Generate Unique Filename
```dart
final originalName = 'certificate.pdf';
final uniqueName = FileDownloadHelper.generateUniqueFilename(originalName);
// Result: certificate_1696089600000.pdf
```

### 6. Request Storage Permission
```dart
final hasPermission = await FileDownloadHelper.requestStoragePermission();
if (hasPermission) {
  // Proceed with download
} else {
  // Show permission denied message
}
```

## API Integration

### Expected API Response Format

#### FD Details with Documents
```json
{
  "success": true,
  "data": {
    "documents": [
      {
        "documentId": "e823656f-029d-4564-8786-f239d4f53ed4",
        "originalFilename": "certificate.jpg",
        "fileSize": "216066",
        "mimeType": "image/jpeg",
        "documentType": "certificate",
        "isPrimary": true,
        "presignedUrl": "https://...",
        "urlExpiresAt": "2025-09-30T11:26:53.812Z",
        "downloadEndpoint": "/api/v1/files/download/e823656f-029d-4564-8786-f239d4f53ed4",
        "presignedUrlEndpoint": "/api/v1/files/presigned-url/e823656f-029d-4564-8786-f239d4f53ed4",
        "isImage": true,
        "isPdf": false,
        "fileExtension": "jpg"
      }
    ]
  }
}
```

#### Get Presigned URL Response
```json
{
  "success": true,
  "data": {
    "presignedUrl": "https://storage.example.com/...",
    "urlExpiresAt": "2025-09-30T12:00:00.000Z"
  }
}
```

## Error Handling

### Document Viewer Errors
1. **URL Expired**: Automatically attempts to refresh
2. **Network Error**: Shows retry button
3. **Invalid Document ID**: Error message with navigation back
4. **Image Load Failed**: Retry option in viewer
5. **Browser Launch Failed**: Fallback error message

### API Service Errors
```dart
try {
  final bytes = await documentService.downloadDocument(documentId);
} on DioException catch (e) {
  // Network/HTTP errors
} catch (e) {
  // Other errors
}
```

## UI/UX Features

### Design Principles
- **Immersive Experience**: Full-screen black background for document focus
- **Material Design**: Follows Material 3 guidelines
- **Gesture Support**: Intuitive pinch-to-zoom and pan
- **Loading Feedback**: Clear progress indicators
- **Error Recovery**: User-friendly error messages with retry

### Accessibility
- **High Contrast**: White controls on black background
- **Clear Labels**: Descriptive button text
- **Tooltips**: Helpful tooltips on action buttons
- **Error Messages**: Clear, actionable error descriptions

## Performance Optimizations

1. **Image Caching**: CachedNetworkImage for efficient memory usage
2. **Lazy Loading**: Documents loaded only when viewed
3. **URL Validation**: Prevents unnecessary API calls for valid URLs
4. **Efficient Navigation**: MaterialPageRoute for smooth transitions
5. **Memory Management**: PhotoView handles large images efficiently

## Testing Recommendations

### Unit Tests
- Test URL expiry validation logic
- Test document type detection (isImage, isPdf)
- Test API service error handling

### Widget Tests
- Test document card tap interaction
- Test viewer state transitions
- Test error state display and retry

### Integration Tests
- Test full document viewing flow
- Test URL refresh mechanism
- Test browser launch for PDFs
- Test image zoom and pan gestures

## Future Enhancements

1. **Download to Device**: Save documents to local storage
2. **Share Document**: Share via system share sheet
3. **Print Support**: Print documents directly from app
4. **Multiple Document Viewer**: Swipe between documents
5. **Annotation Support**: Add notes and highlights
6. **Offline Support**: Cache documents for offline viewing
7. **Document Search**: Search within PDFs
8. **Thumbnail Preview**: Show thumbnail before opening

## Troubleshooting

### Common Issues

1. **"Failed to load image"**
   - Check network connectivity
   - Verify presigned URL is valid
   - Try refreshing URL via menu

2. **"Could not open document in browser"**
   - Ensure url_launcher is configured
   - Check device has a browser installed
   - Verify URL is valid

3. **"URL expired" error**
   - Normal behavior for time-limited URLs
   - Tap retry to get fresh URL
   - Check system time is correct

4. **Documents not clickable**
   - Verify documents array is not empty
   - Check FD has associated documents
   - Ensure InkWell is properly configured

## Best Practices

1. ✅ **Always validate URL expiry** before using presigned URLs
2. ✅ **Handle all error states** gracefully with user feedback
3. ✅ **Provide retry mechanisms** for failed operations
4. ✅ **Cache images** for better performance
5. ✅ **Use loading indicators** for async operations
6. ✅ **Support both images and PDFs** with appropriate viewers
7. ✅ **Follow Material Design** guidelines for consistency
8. ✅ **Test on multiple devices** and screen sizes

## Security Considerations

1. **Presigned URLs**: Time-limited for security
2. **Authentication**: All API calls use Firebase ID token
3. **HTTPS Only**: All document URLs use HTTPS
4. **No Storage**: Documents not permanently stored on device
5. **Access Control**: Backend validates user permissions

---

**Version**: 1.0.0  
**Last Updated**: September 30, 2025  
**Dependencies**: url_launcher ^6.3.1, cached_network_image ^3.4.1, photo_view ^0.15.0
