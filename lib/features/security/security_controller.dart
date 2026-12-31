import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../../data/models/security_settings.dart';
import '../../data/models/subscription_info.dart';
import '../../data/repositories/security_repository.dart';
import '../../data/services/biometric_auth_client.dart';
import '../../data/services/pin_hasher.dart';

/// Controls optional App Lock (salted PIN hash + recovery code + biometrics),
/// Android FLAG_SECURE screen preview privacy, and local free-year start tracking.
class SecurityController extends ChangeNotifier {
  SecurityController({
    required this._repository,
    required this._biometricClient,
    this.enablePlatformPrivacyChannel = true,
  });

  static const MethodChannel _privacyChannel =
      MethodChannel('com.fleuvi.app/privacy');

  final SecurityRepository _repository;
  final BiometricAuthClient _biometricClient;
  final bool enablePlatformPrivacyChannel;

  SecuritySettings _settings = const SecuritySettings();
  bool _isLoading = true;
  bool _isLocked = false;
  bool _biometricAvailable = false;

  SecuritySettings get settings => _settings;
  bool get isLoading => _isLoading;
  bool get isLocked => _isLocked && _settings.isLockActive;
  bool get biometricAvailable => _biometricAvailable;

  SubscriptionInfo get subscriptionInfo {
    final start = _settings.freePeriodStartDate ?? DateTime.now();
    return SubscriptionInfo.fromStartDate(start);
  }

  Future<void> load() async {
    _isLoading = true;
    notifyListeners();

    final stored = await _repository.loadSettings();
    if (stored != null) {
      _settings = stored;
    }

    // Record local free-year start date once if missing (no server/billing).
    if (_settings.freePeriodStartDate == null) {
      final now = DateTime.now();
      _settings = _settings.copyWith(
        freePeriodStartDate: DateTime(now.year, now.month, now.day),
      );
      await _repository.saveSettings(_settings);
    }

    _biometricAvailable = await _biometricClient.isBiometricAvailable();
    _isLocked = _settings.isLockActive;

    await _applySecureScreenFlag(_settings.hideAppPreview);

    _isLoading = false;
    notifyListeners();
  }

  void lockIfEnabled() {
    if (_settings.isLockActive && !_isLocked) {
      _isLocked = true;
      notifyListeners();
    }
  }

  bool verifyPin(String pin) {
    if (!_settings.hasPin) return false;
    return PinHasher.verifySecret(
      input: pin.trim(),
      salt: _settings.pinSalt!,
      expectedHash: _settings.pinHash!,
    );
  }

  bool unlockWithPin(String pin) {
    if (verifyPin(pin)) {
      _isLocked = false;
      notifyListeners();
      return true;
    }
    return false;
  }

  Future<bool> unlockWithBiometrics() async {
    if (!_settings.biometricEnabled || !_biometricAvailable) return false;
    final ok = await _biometricClient.authenticate(
      reason: 'Unlock your private FLEUVI journal',
    );
    if (ok) {
      _isLocked = false;
      notifyListeners();
    }
    return ok;
  }

  /// Sets or replaces the 4-digit PIN and returns a one-time Recovery Code
  /// (`XXXX-XXXX`) to show once to the user. Only salted hashes are persisted.
  Future<String> setupOrChangePin(
    String newPin, {
    bool? enableBiometrics,
  }) async {
    final pinSalt = PinHasher.generateSalt();
    final pinHash = PinHasher.hashSecret(newPin.trim(), pinSalt);

    final recoveryCode = PinHasher.generateRecoveryCode();
    final recoverySalt = PinHasher.generateSalt();
    final recoveryHash = PinHasher.hashSecret(
      PinHasher.normalizeRecoveryCode(recoveryCode),
      recoverySalt,
    );

    _settings = _settings.copyWith(
      appLockEnabled: true,
      pinHash: pinHash,
      pinSalt: pinSalt,
      recoveryCodeHash: recoveryHash,
      recoveryCodeSalt: recoverySalt,
      biometricEnabled: enableBiometrics ?? _settings.biometricEnabled,
    );
    _isLocked = false;
    await _repository.saveSettings(_settings);
    notifyListeners();
    return recoveryCode;
  }

  bool verifyRecoveryCode(String input) {
    if (!_settings.hasRecoveryCode) return false;
    final normalized = PinHasher.normalizeRecoveryCode(input);
    return PinHasher.verifySecret(
      input: normalized,
      salt: _settings.recoveryCodeSalt!,
      expectedHash: _settings.recoveryCodeHash!,
    );
  }

  /// Resets the PIN using a valid one-time Recovery Code and issues a new code.
  Future<String?> recoverPin({
    required String recoveryCodeInput,
    required String newPin,
  }) async {
    if (!verifyRecoveryCode(recoveryCodeInput)) return null;
    return setupOrChangePin(newPin);
  }

  /// Generates a fresh recovery code after verifying the user's current PIN.
  Future<String?> regenerateRecoveryCode(String currentPin) async {
    if (!verifyPin(currentPin)) return null;
    final recoveryCode = PinHasher.generateRecoveryCode();
    final recoverySalt = PinHasher.generateSalt();
    final recoveryHash = PinHasher.hashSecret(
      PinHasher.normalizeRecoveryCode(recoveryCode),
      recoverySalt,
    );
    _settings = _settings.copyWith(
      recoveryCodeHash: recoveryHash,
      recoveryCodeSalt: recoverySalt,
    );
    await _repository.saveSettings(_settings);
    notifyListeners();
    return recoveryCode;
  }

  Future<bool> disableAppLock(String currentPin) async {
    if (!verifyPin(currentPin)) return false;
    _settings = _settings.copyWith(
      appLockEnabled: false,
      pinHash: null,
      pinSalt: null,
      recoveryCodeHash: null,
      recoveryCodeSalt: null,
      biometricEnabled: false,
    );
    _isLocked = false;
    await _repository.saveSettings(_settings);
    notifyListeners();
    return true;
  }

  Future<bool> setBiometricEnabled(bool enabled) async {
    if (!_settings.isLockActive) return false;
    if (enabled && !_biometricAvailable) return false;
    if (enabled) {
      final verified = await _biometricClient.authenticate(
        reason: 'Confirm biometric unlock for FLEUVI',
      );
      if (!verified) return false;
    }
    _settings = _settings.copyWith(biometricEnabled: enabled);
    await _repository.saveSettings(_settings);
    notifyListeners();
    return true;
  }

  Future<void> setHideAppPreview(bool hide) async {
    _settings = _settings.copyWith(hideAppPreview: hide);
    await _repository.saveSettings(_settings);
    await _applySecureScreenFlag(hide);
    notifyListeners();
  }

  Future<void> resetAllSecurity() async {
    _settings = const SecuritySettings();
    _isLocked = false;
    await _applySecureScreenFlag(false);
    await _repository.clearAll();
    notifyListeners();
  }

  Future<void> _applySecureScreenFlag(bool enabled) async {
    if (!enablePlatformPrivacyChannel ||
        kIsWeb ||
        defaultTargetPlatform != TargetPlatform.android) {
      return;
    }
    try {
      await _privacyChannel.invokeMethod<bool>(
        'setSecureScreen',
        {'enabled': enabled},
      );
    } catch (_) {
      // Ignore safely if channel is unavailable (e.g., unit tests).
    }
  }
}
