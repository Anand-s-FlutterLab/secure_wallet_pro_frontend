import 'dart:io';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DeviceIdService {
  static const String _deviceIdKey = 'device_id';
  static DeviceIdService? _instance;
  static DeviceIdService get instance => _instance ??= DeviceIdService._();
  
  DeviceIdService._();

  /// Get or generate a unique device ID
  /// This will be used as X-Device-Id header in all requests
  Future<String> getDeviceId() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      String? deviceId = prefs.getString(_deviceIdKey);
      
      if (deviceId != null && deviceId.isNotEmpty) {
        return deviceId;
      }
      
      // Generate a new device ID based on device info
      deviceId = await _generateDeviceId();
      
      // Store the device ID for future use
      await prefs.setString(_deviceIdKey, deviceId);
      
      if (kDebugMode) {
        print('🔧 Generated new device ID: $deviceId');
      }
      
      return deviceId;
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error getting device ID: $e');
      }
      // Fallback to a random ID if device info fails
      return _generateFallbackId();
    }
  }

  /// Generate a device ID based on device information
  Future<String> _generateDeviceId() async {
    try {
      final deviceInfo = DeviceInfoPlugin();
      String deviceId = '';
      
      if (Platform.isAndroid) {
        final androidInfo = await deviceInfo.androidInfo;
        deviceId = '${androidInfo.model}_${androidInfo.id}';
      } else if (Platform.isIOS) {
        final iosInfo = await deviceInfo.iosInfo;
        deviceId = '${iosInfo.model}_${iosInfo.identifierForVendor}';
      } else {
        // For other platforms, use a combination of available info
        deviceId = '${Platform.operatingSystem}_${DateTime.now().millisecondsSinceEpoch}';
      }
      
      // Create a hash of the device info for privacy
      return _hashString(deviceId);
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error generating device ID from device info: $e');
      }
      return _generateFallbackId();
    }
  }

  /// Generate a fallback ID when device info is not available
  String _generateFallbackId() {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final random = (timestamp * 1000) % 1000000;
    return 'fallback_${timestamp}_$random';
  }

  /// Create a hash of the input string
  String _hashString(String input) {
    // Simple hash function for device ID generation
    int hash = 0;
    for (int i = 0; i < input.length; i++) {
      int char = input.codeUnitAt(i);
      hash = ((hash << 5) - hash) + char;
      hash = hash & hash; // Convert to 32-bit integer
    }
    return 'device_${hash.abs().toRadixString(16)}';
  }

  /// Clear the stored device ID (useful for testing or user logout)
  Future<void> clearDeviceId() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_deviceIdKey);
      
      if (kDebugMode) {
        print('🗑️ Cleared device ID');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error clearing device ID: $e');
      }
    }
  }

  Future<Map<String, String>> getDeviceInfo() async {
    try {
      final deviceInfo = DeviceInfoPlugin();
      final packageInfo = await PackageInfo.fromPlatform();
      
      String deviceName;
      String osVersion;
      
      if (Platform.isAndroid) {
        final androidInfo = await deviceInfo.androidInfo;
        deviceName = androidInfo.model;
        osVersion = 'Android ${androidInfo.version.release}';
      } else if (Platform.isIOS) {
        final iosInfo = await deviceInfo.iosInfo;
        deviceName = iosInfo.name;
        osVersion = 'iOS ${iosInfo.systemVersion}';
      } else {
        deviceName = 'Unknown Device';
        osVersion = Platform.operatingSystemVersion;
      }
      
      return {
        'name': deviceName,
        'osVersion': osVersion,
        'appVersion': packageInfo.version,
      };
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error getting device info: $e');
      }
      return {
        'name': 'Unknown Device',
        'osVersion': 'Unknown',
        'appVersion': 'Unknown',
      };
    }
  }
}
