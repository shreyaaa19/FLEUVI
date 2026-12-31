import 'package:flutter/foundation.dart';
import 'package:local_auth/local_auth.dart';

/// Abstraction over device biometrics so lock logic is cleanly testable.
abstract class BiometricAuthClient {
  Future<bool> isBiometricAvailable();
  Future<bool> authenticate({required String reason});
}

/// Real Android biometric authentication powered by `local_auth` v3.
class LocalAuthBiometricClient implements BiometricAuthClient {
  LocalAuthBiometricClient({LocalAuthentication? auth})
      : _auth = auth ?? LocalAuthentication();

  final LocalAuthentication _auth;

  @override
  Future<bool> isBiometricAvailable() async {
    if (kIsWeb) return false;
    try {
      final supported = await _auth.isDeviceSupported();
      final canCheck = await _auth.canCheckBiometrics;
      if (!supported || !canCheck) return false;
      final available = await _auth.getAvailableBiometrics();
      return available.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<bool> authenticate({required String reason}) async {
    if (kIsWeb) return false;
    try {
      return await _auth.authenticate(
        localizedReason: reason,
        biometricOnly: true,
        persistAcrossBackgrounding: true,
      );
    } catch (_) {
      return false;
    }
  }
}

/// Safe fake implementation for automated unit & widget tests.
class FakeBiometricAuthClient implements BiometricAuthClient {
  FakeBiometricAuthClient({
    this.available = true,
    this.succeeds = true,
  });

  bool available;
  bool succeeds;

  @override
  Future<bool> isBiometricAvailable() async => available;

  @override
  Future<bool> authenticate({required String reason}) async =>
      available && succeeds;
}
