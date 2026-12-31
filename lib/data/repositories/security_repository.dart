import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../models/security_settings.dart';

/// Contract for encrypted on-device storage of App Lock & privacy preferences.
abstract class SecurityRepository {
  Future<SecuritySettings?> loadSettings();
  Future<void> saveSettings(SecuritySettings settings);
  Future<void> clearAll();
}

/// Encrypted on-device storage backed by Android Keystore.
class SecureSecurityRepository implements SecurityRepository {
  SecureSecurityRepository({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  static const String _key = 'fleuvi_security_settings_v1';
  final FlutterSecureStorage _storage;

  @override
  Future<SecuritySettings?> loadSettings() async {
    try {
      final raw = await _storage.read(key: _key);
      if (raw == null || raw.trim().isEmpty) return null;
      return SecuritySettings.fromJson(raw);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> saveSettings(SecuritySettings settings) async {
    await _storage.write(key: _key, value: settings.toJson());
  }

  @override
  Future<void> clearAll() async {
    await _storage.delete(key: _key);
  }
}

/// Simple in-memory implementation for automated unit & widget tests.
class InMemorySecurityRepository implements SecurityRepository {
  InMemorySecurityRepository([this._settings]);

  SecuritySettings? _settings;

  @override
  Future<SecuritySettings?> loadSettings() async => _settings;

  @override
  Future<void> saveSettings(SecuritySettings settings) async {
    _settings = settings;
  }

  @override
  Future<void> clearAll() async {
    _settings = null;
  }
}
