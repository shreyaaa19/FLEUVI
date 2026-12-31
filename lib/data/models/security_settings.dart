import 'dart:convert';

/// Stores App Lock configuration, privacy toggle, and local free-year start date.
/// Sensitive PIN and recovery codes are stored ONLY as salted SHA-256 hashes.
class SecuritySettings {
  const SecuritySettings({
    this.appLockEnabled = false,
    this.pinHash,
    this.pinSalt,
    this.recoveryCodeHash,
    this.recoveryCodeSalt,
    this.biometricEnabled = false,
    this.hideAppPreview = false,
    this.freePeriodStartDate,
  });

  final bool appLockEnabled;
  final String? pinHash;
  final String? pinSalt;
  final String? recoveryCodeHash;
  final String? recoveryCodeSalt;
  final bool biometricEnabled;
  final bool hideAppPreview;
  final DateTime? freePeriodStartDate;

  bool get hasPin =>
      pinHash != null &&
      pinHash!.isNotEmpty &&
      pinSalt != null &&
      pinSalt!.isNotEmpty;

  bool get hasRecoveryCode =>
      recoveryCodeHash != null &&
      recoveryCodeHash!.isNotEmpty &&
      recoveryCodeSalt != null &&
      recoveryCodeSalt!.isNotEmpty;

  bool get isLockActive => appLockEnabled && hasPin;

  SecuritySettings copyWith({
    bool? appLockEnabled,
    Object? pinHash = _unset,
    Object? pinSalt = _unset,
    Object? recoveryCodeHash = _unset,
    Object? recoveryCodeSalt = _unset,
    bool? biometricEnabled,
    bool? hideAppPreview,
    Object? freePeriodStartDate = _unset,
  }) {
    return SecuritySettings(
      appLockEnabled: appLockEnabled ?? this.appLockEnabled,
      pinHash: identical(pinHash, _unset) ? this.pinHash : pinHash as String?,
      pinSalt: identical(pinSalt, _unset) ? this.pinSalt : pinSalt as String?,
      recoveryCodeHash: identical(recoveryCodeHash, _unset)
          ? this.recoveryCodeHash
          : recoveryCodeHash as String?,
      recoveryCodeSalt: identical(recoveryCodeSalt, _unset)
          ? this.recoveryCodeSalt
          : recoveryCodeSalt as String?,
      biometricEnabled: biometricEnabled ?? this.biometricEnabled,
      hideAppPreview: hideAppPreview ?? this.hideAppPreview,
      freePeriodStartDate: identical(freePeriodStartDate, _unset)
          ? this.freePeriodStartDate
          : freePeriodStartDate as DateTime?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'appLockEnabled': appLockEnabled,
      'pinHash': pinHash,
      'pinSalt': pinSalt,
      'recoveryCodeHash': recoveryCodeHash,
      'recoveryCodeSalt': recoveryCodeSalt,
      'biometricEnabled': biometricEnabled,
      'hideAppPreview': hideAppPreview,
      'freePeriodStartDate': freePeriodStartDate?.toIso8601String(),
    };
  }

  String toJson() => jsonEncode(toMap());

  factory SecuritySettings.fromMap(Map<String, dynamic> map) {
    final rawStart = map['freePeriodStartDate'] as String?;
    return SecuritySettings(
      appLockEnabled: map['appLockEnabled'] as bool? ?? false,
      pinHash: map['pinHash'] as String?,
      pinSalt: map['pinSalt'] as String?,
      recoveryCodeHash: map['recoveryCodeHash'] as String?,
      recoveryCodeSalt: map['recoveryCodeSalt'] as String?,
      biometricEnabled: map['biometricEnabled'] as bool? ?? false,
      hideAppPreview: map['hideAppPreview'] as bool? ?? false,
      freePeriodStartDate: rawStart != null ? DateTime.tryParse(rawStart) : null,
    );
  }

  factory SecuritySettings.fromJson(String source) {
    final decoded = jsonDecode(source);
    if (decoded is Map<String, dynamic>) {
      return SecuritySettings.fromMap(decoded);
    }
    return const SecuritySettings();
  }
}

const Object _unset = Object();
