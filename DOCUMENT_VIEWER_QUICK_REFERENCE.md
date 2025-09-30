# Document Viewer - Quick Reference

## Quick Start

### View a Document
```dart
Navigator.push(
  context,
  MaterialPageRoute(
    builder: (context) => DocumentViewerScreen(
      document: fdDocument, // FDDocument instance
    ),
  ),
);
```

### API Endpoints Used
```dart
// Download document
GET /api/v1/files/download/:documentId

// Get fresh presigned URL
GET /api/v1/files/presigned-url/:documentId
```

## FDDocument Fields

```dart
class FDDocument {
  // Original fields
  final String documentId;
  final String originalFilename;
  final String fileSize;
  final String mimeType;
  final String documentType;
  final bool isPrimary;
  
  // NEW fields for document viewing
  final String? presignedUrl;
  final DateTime? urlExpiresAt;
  final String? downloadEndpoint;
  final String? presignedUrlEndpoint;
  final bool? isImage;
  final bool? isPdf;
  final String? fileExtension;
}
```

## DocumentApiService Methods

```dart
// Download document bytes with progress
Future<List<int>> downloadDocument(
  String documentId, {
  void Function(double progress)? onProgress,
})

// Get fresh presigned URL
Future<Map<String, dynamic>> getPresignedUrl(String documentId)

// Check URL validity
bool isUrlValid(DateTime? expiresAt)
```

## FileDownloadHelper Methods

```dart
// Request storage permission
static Future<bool> requestStoragePermission()

// Get Downloads/Secure Wallet Pro directory
static Future<Directory> getDownloadsDirectory()

// Generate unique filename (adds timestamp)
static String generateUniqueFilename(String originalFilename)

// Save file to device storage
static Future<String> saveFile({
  required List<int> bytes,
  required String filename,
  bool makeUnique = true,
})

// Get human-readable file size
static String getFileSizeString(int bytes)
```

## Usage Examples

### Check URL Before Use
```dart
final documentService = DocumentApiService();
if (!documentService.isUrlValid(document.urlExpiresAt)) {
  // URL expired, refresh it
  final urlData = await documentService.getPresignedUrl(document.documentId);
}
```

### Download Document with Progress
```dart
try {
  final bytes = await DocumentApiService().downloadDocument(
    documentId,
    onProgress: (progress) {
      print('${(progress * 100).toInt()}%');
    },
  );
  
  // Save to device
  final path = await FileDownloadHelper.saveFile(
    bytes: bytes,
    filename: 'document.pdf',
    makeUnique: true,
  );
  print('Saved to: $path');
} catch (e) {
  print('Download failed: $e');
}
```

### Open PDF in Browser
```dart
final uri = Uri.parse(presignedUrl);
if (await canLaunchUrl(uri)) {
  await launchUrl(uri, mode: LaunchMode.externalApplication);
}
```

## Supported File Types

✅ **Images**: JPG, JPEG, PNG, GIF, BMP, WEBP  
✅ **PDFs**: Opens in external browser  
❌ **Other formats**: Shows unsupported message

## User Actions in Viewer

- **Download**: Save file to device with progress indicator
- **Pinch/Zoom**: Zoom in/out on images
- **Pan**: Drag to pan around zoomed images
- **Close**: Tap X to return
- **Open in Browser**: Opens in default browser
- **Refresh URL**: Gets fresh presigned URL
- **Menu**: Access to all actions

## Error Messages

| Error | Meaning | Action |
|-------|---------|--------|
| "Failed to load image" | Image couldn't be loaded | Tap Retry |
| "URL expired" | Presigned URL expired | Auto-refreshes |
| "Network error" | No internet connection | Check connection |
| "Could not open document" | Browser launch failed | Try again |

## Dependencies Required

```yaml
url_launcher: ^6.3.1
cached_network_image: ^3.4.1
photo_view: ^0.15.0
path_provider: ^2.1.5
permission_handler: ^11.3.1
```

## Files Modified/Created

### Created
- ✅ `lib/core/services/document_api_service.dart`
- ✅ `lib/core/utils/file_download_helper.dart`
- ✅ `lib/feature/fd/presentation/document_viewer_screen.dart`
- ✅ `DOCUMENT_VIEWER_IMPLEMENTATION.md`
- ✅ `DOCUMENT_VIEWER_QUICK_REFERENCE.md`

### Modified
- ✅ `lib/core/constants/api_endpoints.dart` (added file endpoints)
- ✅ `lib/feature/fd/domain/models/fd_model.dart` (extended FDDocument)
- ✅ `lib/feature/fd/presentation/fd_details_screen.dart` (clickable cards)
- ✅ `pubspec.yaml` (added dependencies)
- ✅ `android/app/src/main/AndroidManifest.xml` (storage permissions)
- ✅ `ios/Runner/Info.plist` (photo library permissions)
- ✅ `FD_FEATURE_DOCUMENTATION.md` (updated documentation)

## Testing Checklist

- [ ] Tap document card in FD Details
- [ ] View image document with zoom/pan
- [ ] View PDF document (opens browser)
- [ ] **Download file with progress indicator**
- [ ] **Verify file saved to Downloads/Secure Wallet Pro**
- [ ] **Check unique filename with timestamp**
- [ ] **Test storage permissions**
- [ ] Test URL refresh when expired
- [ ] Test error handling (offline mode)
- [ ] Test loading states
- [ ] Test on different screen sizes
- [ ] Verify presigned URL expiry check

---

**Quick Tips**: 
- Documents are clickable in FD Details screen. Just tap to view!
- Downloads are saved to: `Downloads/Secure Wallet Pro/filename_timestamp.ext`
- Tap the download icon in viewer to save files locally
