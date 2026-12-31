import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/fleuvi_brand_mark.dart';
import '../../core/widgets/fleuvi_button.dart';
import '../../core/widgets/fleuvi_card.dart';
import 'security_controller.dart';

/// Soft pastel full-screen App Lock overlay with 4-digit PIN, optional
/// biometric unlock, and offline Recovery Code reset flow.
class AppLockScreen extends StatefulWidget {
  const AppLockScreen({
    super.key,
    required this.controller,
  });

  final SecurityController controller;

  @override
  State<AppLockScreen> createState() => _AppLockScreenState();
}

class _AppLockScreenState extends State<AppLockScreen> {
  String _pin = '';
  String? _errorText;
  bool _triedAutoBiometric = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_triedAutoBiometric &&
          widget.controller.settings.biometricEnabled &&
          widget.controller.biometricAvailable) {
        _triedAutoBiometric = true;
        widget.controller.unlockWithBiometrics();
      }
    });
  }

  void _pressDigit(String digit) {
    if (_pin.length >= 4) return;
    setState(() {
      _pin += digit;
      _errorText = null;
    });

    if (_pin.length == 4) {
      final ok = widget.controller.unlockWithPin(_pin);
      if (!ok) {
        setState(() {
          _pin = '';
          _errorText = 'Incorrect PIN. Please try again.';
        });
      }
    }
  }

  void _backspace() {
    if (_pin.isEmpty) return;
    setState(() {
      _pin = _pin.substring(0, _pin.length - 1);
      _errorText = null;
    });
  }

  Future<void> _showForgotPinDialog() async {
    final codeController = TextEditingController();
    final newPinController = TextEditingController();
    String? dialogError;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: AppColors.softWhite,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          title: const Text('Recover your PIN'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Enter the 8-character Recovery Code saved when you enabled '
                  'App Lock, then choose a new 4-digit PIN.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: codeController,
                  textCapitalization: TextCapitalization.characters,
                  decoration: InputDecoration(
                    labelText: 'Recovery Code (e.g. ABCD-EFGH)',
                    filled: true,
                    fillColor: AppColors.blushMist,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: newPinController,
                  keyboardType: TextInputType.number,
                  obscureText: true,
                  maxLength: 4,
                  decoration: InputDecoration(
                    labelText: 'New 4-digit PIN',
                    filled: true,
                    fillColor: AppColors.blushMist,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                if (dialogError != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    dialogError!,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.blushRose,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                final newPin = newPinController.text.trim();
                if (!RegExp(r'^\d{4}$').hasMatch(newPin)) {
                  setDialogState(() {
                    dialogError = 'Please enter exactly 4 digits for the new PIN.';
                  });
                  return;
                }
                final freshCode = await widget.controller.recoverPin(
                  recoveryCodeInput: codeController.text,
                  newPin: newPin,
                );
                if (!dialogContext.mounted) return;
                if (freshCode == null) {
                  setDialogState(() {
                    dialogError = 'That Recovery Code did not match.';
                  });
                  return;
                }
                Navigator.of(dialogContext).pop();
                if (!mounted) return;
                await showDialog<void>(
                  context: this.context,
                  barrierDismissible: false,
                  builder: (confirmCtx) => AlertDialog(
                    backgroundColor: AppColors.softWhite,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                    title: const Text('New Recovery Code'),
                    content: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'Your PIN has been reset and FLEUVI is unlocked. Save '
                          'this new Recovery Code somewhere safe:',
                        ),
                        const SizedBox(height: 12),
                        SelectableText(
                          freshCode,
                          style: Theme.of(confirmCtx)
                              .textTheme
                              .headlineSmall
                              ?.copyWith(
                                color: AppColors.blushRose,
                                letterSpacing: 2,
                              ),
                        ),
                      ],
                    ),
                    actions: [
                      FleuviButton(
                        label: 'I saved it',
                        onPressed: () => Navigator.of(confirmCtx).pop(),
                      ),
                    ],
                  ),
                );
              },
              child: const Text('Reset PIN'),
            ),
          ],
        ),
      ),
    );
    codeController.dispose();
    newPinController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final showBiometric = widget.controller.settings.biometricEnabled &&
        widget.controller.biometricAvailable;

    return Container(
      decoration: const BoxDecoration(gradient: AppColors.heroGradient),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 20),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 380),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const FleuviBrandMark(size: 62),
                    const SizedBox(height: 14),
                    Text(
                      AppConstants.appName,
                      style: textTheme.headlineMedium?.copyWith(
                        letterSpacing: 2.2,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Enter your PIN to unlock',
                      style: textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 24),

                    // 4 PIN dots
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(4, (i) {
                        final filled = i < _pin.length;
                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 140),
                          margin: const EdgeInsets.symmetric(horizontal: 10),
                          width: 18,
                          height: 18,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: filled
                                ? AppColors.blushRose
                                : AppColors.pureWhite,
                            border: Border.all(
                              color: filled
                                  ? AppColors.blushRose
                                  : AppColors.blushPink,
                              width: 2,
                            ),
                          ),
                        );
                      }),
                    ),

                    const SizedBox(height: 14),
                    SizedBox(
                      height: 22,
                      child: _errorText != null
                          ? Text(
                              _errorText!,
                              style: textTheme.bodySmall?.copyWith(
                                color: AppColors.blushRose,
                                fontWeight: FontWeight.w700,
                              ),
                            )
                          : null,
                    ),
                    const SizedBox(height: 10),

                    // Rounded Keypad
                    FleuviCard(
                      padding: const EdgeInsets.all(16),
                      color: AppColors.pureWhite.withValues(alpha: 0.88),
                      child: Column(
                        children: [
                          for (final row in const [
                            ['1', '2', '3'],
                            ['4', '5', '6'],
                            ['7', '8', '9'],
                          ])
                            Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceEvenly,
                                children: row
                                    .map(
                                      (d) => _PinKey(
                                        label: d,
                                        onTap: () => _pressDigit(d),
                                      ),
                                    )
                                    .toList(),
                              ),
                            ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              showBiometric
                                  ? _IconPinKey(
                                      icon: Icons.fingerprint_rounded,
                                      tooltip: 'Unlock with biometrics',
                                      onTap: widget
                                          .controller.unlockWithBiometrics,
                                    )
                                  : const SizedBox(width: 68, height: 60),
                              _PinKey(
                                label: '0',
                                onTap: () => _pressDigit('0'),
                              ),
                              _IconPinKey(
                                icon: Icons.backspace_outlined,
                                tooltip: 'Backspace',
                                onTap: _backspace,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 14),
                    TextButton(
                      onPressed: _showForgotPinDialog,
                      child: Text(
                        'Forgot PIN? Use Recovery Code',
                        style: textTheme.titleSmall?.copyWith(
                          color: AppColors.lavenderDeep,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PinKey extends StatelessWidget {
  const _PinKey({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.blushMist,
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 68,
          height: 60,
          child: Center(
            child: Text(
              label,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
          ),
        ),
      ),
    );
  }
}

class _IconPinKey extends StatelessWidget {
  const _IconPinKey({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: AppColors.lavenderSoft,
        shape: const CircleBorder(),
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: SizedBox(
            width: 68,
            height: 60,
            child: Icon(icon, color: AppColors.lavenderDeep, size: 24),
          ),
        ),
      ),
    );
  }
}
