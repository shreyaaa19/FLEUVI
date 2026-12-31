import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../models/user_profile.dart';

/// Contract for saving and reading the user's private onboarding profile.
abstract class ProfileRepository {
  Future<UserProfile?> loadProfile();
  Future<void> saveProfile(UserProfile profile);
  Future<void> clearProfile();
}

/// Encrypted on-device repository backed by Android Keystore via
/// `flutter_secure_storage`. Data never leaves the user's phone.
class SecureProfileRepository implements ProfileRepository {
  SecureProfileRepository({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  static const String _profileKey = 'fleuvi_user_profile_v1';

  final FlutterSecureStorage _storage;

  @override
  Future<UserProfile?> loadProfile() async {
    try {
      final raw = await _storage.read(key: _profileKey);
      if (raw == null || raw.trim().isEmpty) return null;
      return UserProfile.fromJson(raw);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> saveProfile(UserProfile profile) async {
    await _storage.write(key: _profileKey, value: profile.toJson());
  }

  @override
  Future<void> clearProfile() async {
    await _storage.delete(key: _profileKey);
  }
}

/// Simple in-memory implementation useful for automated widget & unit tests.
class InMemoryProfileRepository implements ProfileRepository {
  InMemoryProfileRepository([this._profile]);

  UserProfile? _profile;

  @override
  Future<UserProfile?> loadProfile() async => _profile;

  @override
  Future<void> saveProfile(UserProfile profile) async {
    _profile = profile;
  }

  @override
  Future<void> clearProfile() async {
    _profile = null;
  }
}
