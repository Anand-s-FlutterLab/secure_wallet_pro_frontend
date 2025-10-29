import 'dart:convert';
import 'dart:typed_data';
import 'dart:math';
import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';

class HMACSignatureGenerator {
  static List<int> _base64UrlDecode(String input) {
    String normalized = input.replaceAll('-', '+').replaceAll('_', '/');
    switch (normalized.length % 4) {
      case 0:
        break;
      case 2:
        normalized += '==';
        break;
      case 3:
        normalized += '=';
        break;
    }
    return base64Decode(normalized);
  }
  static String generateNonce() {
    final random = Random.secure();
    final bytes = Uint8List(16);
    for (int i = 0; i < bytes.length; i++) {
      bytes[i] = random.nextInt(256);
    }
    return base64UrlEncode(bytes);
  }

  static int generateTimestamp() {
    return DateTime.now().millisecondsSinceEpoch;
  }
  static String? generateBodyHash(dynamic body) {
    if (body == null) {
      return null;
    }
    
    String bodyString;
    if (body is Map) {
      final cleanedMap = <String, dynamic>{};
      for (var entry in body.entries) {
        if (entry.value != null) {
          cleanedMap[entry.key.toString()] = entry.value;
        }
      }
      
      final sortedMap = Map.fromEntries(
        cleanedMap.entries.toList()..sort((a, b) => a.key.compareTo(b.key))
      );
      bodyString = jsonEncode(sortedMap);
    } else if (body is List) {
      bodyString = jsonEncode(body);
    } else if (body is String) {
      bodyString = body;
    } else {
      bodyString = body.toString();
    }
    
    final bytes = utf8.encode(bodyString);
    final hash = sha256.convert(bytes);
    final hashResult = base64UrlEncode(hash.bytes).replaceAll('=', '');
    
    return hashResult;
  }

  static String generateSignature({
    required String secretKey,
    required int timestamp,
    required String method,
    required String endpoint,
    required String deviceId,
    required String udid,
  }) {
    final timestampStr = timestamp.toString();
    final methodUpper = method.toUpperCase();
    
    final payloadParts = <String>[
      timestampStr,
      methodUpper,
      endpoint,
      deviceId,
      udid,
    ];
    
    final payload = payloadParts.join(':');
    
    final secretBytes = _base64UrlDecode(secretKey);
    final payloadBytes = utf8.encode(payload);
    
    final hmac = Hmac(sha256, secretBytes);
    final signature = hmac.convert(payloadBytes);
    
    final base64Signature = base64UrlEncode(signature.bytes).replaceAll('=', '');
    
    return base64Signature;
  }
}

