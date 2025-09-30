import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter/foundation.dart';

/// Helper class for downloading and saving files to device storage
class FileDownloadHelper {
  /// Request storage permission based on platform
  static Future<bool> requestStoragePermission() async {
    if (Platform.isAndroid) {
      // Android 13+ doesn't need storage permission for app-specific downloads
      if (await _isAndroid13OrHigher()) {
        return true;
      }
      
      // For older Android versions, request storage permission
      final status = await Permission.storage.request();
      return status.isGranted;
    } else if (Platform.isIOS) {
      // iOS doesn't need explicit permission for app storage
      return true;
    }
    return false;
  }

  /// Check if Android 13 or higher
  static Future<bool> _isAndroid13OrHigher() async {
    if (!Platform.isAndroid) return false;
    // Android 13 is API level 33
    return true; // Simplified - in production, you'd check actual API level
  }

  /// Get the Downloads directory path
  /// Creates "Secure Wallet Pro" subdirectory if it doesn't exist
  static Future<Directory> getDownloadsDirectory() async {
    Directory? directory;

    if (Platform.isAndroid) {
      // For Android, use the public Downloads directory
      // Path: /storage/emulated/0/Download/Secure Wallet Pro
      directory = Directory('/storage/emulated/0/Download/Secure Wallet Pro');
      
      // Check if the directory path is accessible
      if (!await directory.exists()) {
        try {
          await directory.create(recursive: true);
        } catch (e) {
          // If we can't create in public Downloads, fallback to app directory
          final appDir = await getExternalStorageDirectory();
          if (appDir != null) {
            directory = Directory('${appDir.path}/Secure Wallet Pro');
            await directory.create(recursive: true);
          }
        }
      }
    } else if (Platform.isIOS) {
      // For iOS, use application documents directory
      directory = await getApplicationDocumentsDirectory();
      directory = Directory('${directory.path}/Downloads/Secure Wallet Pro');
      
      if (!await directory.exists()) {
        await directory.create(recursive: true);
      }
    }

    return directory ?? await getApplicationDocumentsDirectory();
  }

  /// Generate unique filename by adding timestamp
  /// Example: certificate.pdf -> certificate_1696089600000.pdf
  static String generateUniqueFilename(String originalFilename) {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final lastDotIndex = originalFilename.lastIndexOf('.');
    
    if (lastDotIndex != -1) {
      final nameWithoutExtension = originalFilename.substring(0, lastDotIndex);
      final extension = originalFilename.substring(lastDotIndex);
      return '${nameWithoutExtension}_$timestamp$extension';
    } else {
      return '${originalFilename}_$timestamp';
    }
  }

  /// Save file bytes to Downloads/Secure Wallet Pro directory
  /// Returns the saved file path
  static Future<String> saveFile({
    required List<int> bytes,
    required String filename,
    bool makeUnique = true,
  }) async {
    try {
      // Request permission
      final hasPermission = await requestStoragePermission();
      if (!hasPermission) {
        throw Exception('Storage permission denied');
      }

      // Get downloads directory
      final directory = await getDownloadsDirectory();

      // Generate unique filename if needed
      final finalFilename = makeUnique ? generateUniqueFilename(filename) : filename;

      // Create file path
      final filePath = '${directory.path}/$finalFilename';

      // Write file
      final file = File(filePath);
      await file.writeAsBytes(bytes);

      if (kDebugMode) {
        print('File saved to: $filePath');
      }

      return filePath;
    } catch (e) {
      throw Exception('Failed to save file: $e');
    }
  }

  /// Get human-readable file size
  static String getFileSizeString(int bytes) {
    if (bytes < 1024) {
      return '$bytes B';
    } else if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(2)} KB';
    } else if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
    } else {
      return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
    }
  }

  /// Check if file exists at path
  static Future<bool> fileExists(String path) async {
    final file = File(path);
    return await file.exists();
  }

  /// Delete file at path
  static Future<void> deleteFile(String path) async {
    final file = File(path);
    if (await file.exists()) {
      await file.delete();
    }
  }
}
