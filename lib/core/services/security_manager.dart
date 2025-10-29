import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecurityManager {
  static SecurityManager? _instance;
  static SecurityManager get instance => _instance ??= SecurityManager._();
  
  SecurityManager._();

  final _secureStorage = const FlutterSecureStorage();
  static const String _hmacSecretPrefix = 'hmac_secret_';

  String _getStorageKey(String userId, String deviceId) {
    return '$_hmacSecretPrefix${userId}_$deviceId';
  }

  Future<String> generateSecretKey() async {
    final random = Random.secure();
    final bytes = Uint8List(32);
    for (int i = 0; i < bytes.length; i++) {
      bytes[i] = random.nextInt(256);
    }
    
    final base64Key = base64UrlEncode(bytes);
    return base64Key;
  }

  Future<void> storeSecretKey(String userId, String deviceId, String secretKey) async {
    try {
      final storageKey = _getStorageKey(userId, deviceId);
      await _secureStorage.write(key: storageKey, value: secretKey);
    } catch (e) {
      rethrow;
    }
  }

  Future<String?> getSecretKey(String userId, String deviceId) async {
    try {
      final storageKey = _getStorageKey(userId, deviceId);
      final secretKey = await _secureStorage.read(key: storageKey);
      return secretKey;
    } catch (e) {
      return null;
    }
  }

  Future<void> clearSecretKey(String userId, String deviceId) async {
    try {
      final storageKey = _getStorageKey(userId, deviceId);
      await _secureStorage.delete(key: storageKey);
    } catch (e) {
    }
  }

  Future<void> clearAllSecrets() async {
    try {
      await _secureStorage.deleteAll();
    } catch (e) {
    }
  }
}

