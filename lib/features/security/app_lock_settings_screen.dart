import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/fleuvi_button.dart';
import '../../core/widgets/fleuvi_card.dart';
import '../../core/widgets/fleuvi_icon_badge.dart';
import 'security_controller.dart';

/// Manage optional PIN protection, biometric unlock, and offline PIN recovery.
class AppLockSettingsScreen extends StatelessWidget {
  const AppLockSettingsScreen({super.key, required this.controller});

  final SecurityController controller;

  Future<String?> _promptForPin(
    BuildContext context, {
    required String title,
    required String message,
    bool verifyCurrent = false,
  }) async {
    final textController = TextEditingController();
    String? errorText;

    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: AppColors.softWhite,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          title: Text(title),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(message, style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: 12),
              TextField(
                controller: textController,
                keyboardType: TextInputType.number,
                obscureText: true,
                maxLength: 4,
                autofocus: true,
                decoration: InputDecoration(
                  labelText: '4-digit PIN',
                  filled: true,
                  fillColor: AppColors.blushMist,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              if (errorText != null)
                Text(
                  errorText!,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.blushRose,
                        fontWeight: FontWeight.w700,
                      ),
                ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(null),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                final pin = textController.text.trim();
                if (!RegExp(r'^\d{4}$').hasMatch(pin)) {
                  setDialogState(() {
                    errorText = 'Please enter exactly 4 digits.';
                  });
                  return;
                }
                if (verifyCurrent && !controller.verifyPin(pin)) {
                  setDialogState(() {
                    errorText = 'Incorrect PIN.';
                  });
                  return;
                }
                Navigator.of(dialogContext).pop(pin);
              },
              child: const Text('Confirm'),
            ),
          ],
        ),
      ),
    );
    textController.dispose();
    return result;
  }

  Future<void> _showRecoveryCodeDialog(
    BuildContext context,
    String code,
  ) async {
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.softWhite,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Save your Recovery Code'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Because FLEUVI keeps everything strictly on your phone, write '
              'down this one-time code to reset your PIN if you ever forget it:',
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.blushMist,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.blushPink),
              ),
              child: SelectableText(
                code,
                style: Theme.of(dialogContext).textTheme.headlineSmall?.copyWith(
                      color: AppColors.blushRose,
                      letterSpacing: 2.0,
                    ),
              ),
            ),
            const SizedBox(height: 10),
            TextButton.icon(
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: code));
                if (dialogContext.mounted) {
                  ScaffoldMessenger.of(dialogContext).showSnackBar(
                    const SnackBar(content: Text('Recovery Code copied.')),
                  );
                }
              },
              icon: const Icon(Icons.copy_rounded, size: 16),
              label: const Text('Copy code'),
            ),
          ],
        ),
        actions: [
          FleuviButton(
            label: 'I saved it safely',
            onPressed: () => Navigator.of(dialogContext).pop(),
          ),
        ],
      ),
    );
  }

  Future<void> _enableOrChangePin(BuildContext context) async {
    if (controller.settings.isLockActive) {
      final verified = await _promptForPin(
        context,
        title: 'Verify current PIN',
        message: 'Enter your current 4-digit PIN before setting a new one.',
        verifyCurrent: true,
      );
      if (verified == null || !context.mounted) return;
    }

    final firstPin = await _promptForPin(
      context,
      title: 'Set 4-digit PIN',
      message: 'Choose a private 4-digit PIN for FLEUVI.',
    );
    if (firstPin == null || !context.mounted) return;

    final confirmPin = await _promptForPin(
      context,
      title: 'Confirm PIN',
      message: 'Re-enter your 4-digit PIN to confirm.',
    );
    if (confirmPin == null || !context.mounted) return;

    if (firstPin != confirmPin) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('PINs did not match. Please try again.')),
      );
      return;
    }

    final code = await controller.setupOrChangePin(firstPin);
    if (!context.mounted) return;
    await _showRecoveryCodeDialog(context, code);
  }

  Future<void> _disablePin(BuildContext context) async {
    final current = await _promptForPin(
      context,
      title: 'Disable App Lock',
      message: 'Enter your current 4-digit PIN to turn off App Lock.',
      verifyCurrent: true,
    );
    if (current == null || !context.mounted) return;
    await controller.disableAppLock(current);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('App Lock turned off.')),
      );
    }
  }

  Future<void> _regenerateCode(BuildContext context) async {
    final current = await _promptForPin(
      context,
      title: 'New Recovery Code',
      message: 'Enter your current 4-digit PIN to create a new Recovery Code.',
      verifyCurrent: true,
    );
    if (current == null || !context.mounted) return;
    final fresh = await controller.regenerateRecoveryCode(current);
    if (fresh != null && context.mounted) {
      await _showRecoveryCodeDialog(context, fresh);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(gradient: AppColors.backgroundGradient),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: ListenableBuilder(
            listenable: controller,
            builder: (context, _) {
              final textTheme = Theme.of(context).textTheme;
              final settings = controller.settings;
              final isEnabled = settings.isLockActive;

              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
                    child: Row(
                      children: [
                        Material(
                          color: AppColors.pureWhite,
                          shape: const CircleBorder(
                            side: BorderSide(color: AppColors.hairline),
                          ),
                          child: InkWell(
                            onTap: () => Navigator.of(context).maybePop(),
                            customBorder: const CircleBorder(),
                            child: const SizedBox(
                              width: 44,
                              height: 44,
                              child: Icon(
                                Icons.arrow_back_rounded,
                                color: AppColors.plumText,
                                size: 20,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'App Lock Settings',
                            style: textTheme.headlineSmall,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 560),
                          child: Column(
                            children: [
                              FleuviCard(
                                gradient: AppColors.heroGradient,
                                padding: const EdgeInsets.all(18),
                                child: Row(
                                  children: [
                                    FleuviIconBadge(
                                      icon: isEnabled
                                          ? Icons.lock_rounded
                                          : Icons.lock_open_rounded,
                                      backgroundColor: AppColors.pureWhite,
                                      iconColor: isEnabled
                                          ? AppColors.sageAccent
                                          : AppColors.blushRose,
                                      size: 48,
                                    ),
                                    const SizedBox(width: 14),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            isEnabled
                                                ? 'App Lock is active'
                                                : 'App Lock is off',
                                            style: textTheme.titleMedium,
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            'PIN and recovery code are stored '
                                            'only as salted SHA-256 hashes.',
                                            style: textTheme.bodySmall,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 16),
                              FleuviCard(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  children: [
                                    Row(
                                      children: [
                                        const FleuviIconBadge(
                                          icon: Icons.pin_outlined,
                                          backgroundColor: AppColors.blushSoft,
                                          iconColor: AppColors.blushRose,
                                          size: 40,
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                'Enable PIN protection',
                                                style: textTheme.titleSmall,
                                              ),
                                              Text(
                                                'Optional 4-digit passcode',
                                                style: textTheme.bodySmall,
                                              ),
                                            ],
                                          ),
                                        ),
                                        Switch(
                                          value: isEnabled,
                                          activeThumbColor: AppColors.pureWhite,
                                          activeTrackColor: AppColors.blushRose,
                                          onChanged: (v) {
                                            if (v) {
                                              _enableOrChangePin(context);
                                            } else {
                                              _disablePin(context);
                                            }
                                          },
                                        ),
                                      ],
                                    ),
                                    if (isEnabled) ...[
                                      const Divider(height: 22),
                                      Row(
                                        children: [
                                          const FleuviIconBadge(
                                            icon: Icons.fingerprint_rounded,
                                            backgroundColor:
                                                AppColors.lavenderSoft,
                                            iconColor: AppColors.lavenderDeep,
                                            size: 40,
                                          ),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  'Biometric unlock',
                                                  style: textTheme.titleSmall,
                                                ),
                                                Text(
                                                  controller.biometricAvailable
                                                      ? 'Use fingerprint or face unlock'
                                                      : 'Not available on this device',
                                                  style: textTheme.bodySmall,
                                                ),
                                              ],
                                            ),
                                          ),
                                          Switch(
                                            value: settings.biometricEnabled &&
                                                controller.biometricAvailable,
                                            activeThumbColor:
                                                AppColors.pureWhite,
                                            activeTrackColor:
                                                AppColors.lavenderDeep,
                                            onChanged:
                                                controller.biometricAvailable
                                                    ? (v) => controller
                                                        .setBiometricEnabled(v)
                                                    : null,
                                          ),
                                        ],
                                      ),
                                      const Divider(height: 22),
                                      ListTile(
                                        contentPadding: EdgeInsets.zero,
                                        leading: const FleuviIconBadge(
                                          icon: Icons.password_rounded,
                                          backgroundColor: AppColors.cream,
                                          iconColor: AppColors.peachAccent,
                                          size: 40,
                                        ),
                                        title: Text(
                                          'Change PIN',
                                          style: textTheme.titleSmall,
                                        ),
                                        subtitle: Text(
                                          'Also issues a fresh Recovery Code',
                                          style: textTheme.bodySmall,
                                        ),
                                        trailing: const Icon(
                                          Icons.chevron_right_rounded,
                                        ),
                                        onTap: () =>
                                            _enableOrChangePin(context),
                                      ),
                                      ListTile(
                                        contentPadding: EdgeInsets.zero,
                                        leading: const FleuviIconBadge(
                                          icon: Icons.key_outlined,
                                          backgroundColor: AppColors.skySoft,
                                          iconColor: AppColors.skyAccent,
                                          size: 40,
                                        ),
                                        title: Text(
                                          'Regenerate Recovery Code',
                                          style: textTheme.titleSmall,
                                        ),
                                        subtitle: Text(
                                          'Replaces your previous backup code',
                                          style: textTheme.bodySmall,
                                        ),
                                        trailing: const Icon(
                                          Icons.chevron_right_rounded,
                                        ),
                                        onTap: () => _regenerateCode(context),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                              const SizedBox(height: 14),
                              FleuviCard(
                                color: AppColors.cream,
                                borderColor: AppColors.creamDeep,
                                showShadow: false,
                                padding: const EdgeInsets.all(14),
                                child: Text(
                                  'Offline recovery notice: Because FLEUVI never '
                                  'uploads your data or PIN to a server, keeping '
                                  'your Recovery Code safe is essential. Without '
                                  'your PIN or Recovery Code, resetting access '
                                  'requires clearing app data.',
                                  style: textTheme.bodySmall,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
