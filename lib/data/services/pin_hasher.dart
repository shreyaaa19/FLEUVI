import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

/// Salted SHA-256 hashing helper for FLEUVI's offline PIN and Recovery Code.
/// Plaintext PINs and recovery codes are never stored on disk.
class PinHasher {
  PinHasher._();

  static final Random _secureRandom = Random.secure();
  static const String _codeChars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';

  static String generateSalt() {
    final bytes = List<int>.generate(16, (_) => _secureRandom.nextInt(256));
    return base64UrlEncode(bytes);
  }

  /// Creates an easy-to-write 8-character recovery code formatted as `XXXX-XXXX`.
  static String generateRecoveryCode() {
    final buffer = StringBuffer();
    for (int i = 0; i < 8; i++) {
      if (i == 4) buffer.write('-');
      buffer.write(_codeChars[_secureRandom.nextInt(_codeChars.length)]);
    }
    return buffer.toString();
  }

  static String normalizeRecoveryCode(String raw) {
    return raw.toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), '');
  }

  static String hashSecret(String secret, String salt) {
    final payload = utf8.encode('$salt::$secret::fleuvi_local_lock_v1');
    return sha256.convert(payload).toString();
  }

  static bool verifySecret({
    required String input,
    required String salt,
    required String expectedHash,
  }) {
    final actual = hashSecret(input, salt);
    if (actual.length != expectedHash.length) return false;
    int diff = 0;
    for (int i = 0; i < actual.length; i++) {
      diff |= actual.codeUnitAt(i) ^ expectedHash.codeUnitAt(i);
    }
    return diff == 0;
  }
}
