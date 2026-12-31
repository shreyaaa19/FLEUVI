import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../models/reminder_settings.dart';

/// Contract for persisting reminder preferences and active timers privately.
abstract class ReminderRepository {
  Future<ReminderSettings?> loadSettings();
  Future<void> saveSettings(ReminderSettings settings);
  Future<void> clearAll();
}

/// Encrypted on-device storage backed by Android Keystore.
class SecureReminderRepository implements ReminderRepository {
  SecureReminderRepository({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  static const String _key = 'fleuvi_reminder_settings_v1';
  final FlutterSecureStorage _storage;

  @override
  Future<ReminderSettings?> loadSettings() async {
    try {
      final raw = await _storage.read(key: _key);
      if (raw == null || raw.trim().isEmpty) return null;
      return ReminderSettings.fromJson(raw);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> saveSettings(ReminderSettings settings) async {
    await _storage.write(key: _key, value: settings.toJson());
  }

  @override
  Future<void> clearAll() async {
    await _storage.delete(key: _key);
  }
}

/// Simple in-memory repository for automated tests.
class InMemoryReminderRepository implements ReminderRepository {
  InMemoryReminderRepository([this._settings]);

  ReminderSettings? _settings;

  @override
  Future<ReminderSettings?> loadSettings() async => _settings;

  @override
  Future<void> saveSettings(ReminderSettings settings) async {
    _settings = settings;
  }

  @override
  Future<void> clearAll() async {
    _settings = null;
  }
}
