import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/fleuvi_card.dart';
import '../../core/widgets/fleuvi_icon_badge.dart';
import '../reminders/reminders_controller.dart';
import 'security_controller.dart';

/// Dedicated Privacy & Security settings screen explaining local encryption
/// and letting users control discreet alerts, recent-apps blur, App Lock & data.
class PrivacySecurityScreen extends StatelessWidget {
  const PrivacySecurityScreen({
    super.key,
    required this.securityController,
    required this.remindersController,
    required this.onOpenAppLock,
    required this.onOpenDataManagement,
  });

  final SecurityController securityController;
  final RemindersController remindersController;
  final VoidCallback onOpenAppLock;
  final VoidCallback onOpenDataManagement;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(gradient: AppColors.backgroundGradient),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: ListenableBuilder(
            listenable: Listenable.merge([
              securityController,
              remindersController,
            ]),
            builder: (context, _) {
              final textTheme = Theme.of(context).textTheme;
              final discreet = remindersController.settings.discreetMode;
              final hidePreview = securityController.settings.hideAppPreview;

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
                            'Privacy & Security',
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
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              FleuviCard(
                                gradient: AppColors.heroGradient,
                                padding: const EdgeInsets.all(18),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        const FleuviIconBadge(
                                          icon: Icons.shield_outlined,
                                          backgroundColor: AppColors.pureWhite,
                                          iconColor: AppColors.lavenderDeep,
                                          size: 46,
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Text(
                                            'How FLEUVI protects you',
                                            style: textTheme.titleLarge,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                      kIsWeb
                                          ? '• Browser demo: data stays locally inside this browser (localStorage + Web Crypto).\n'
                                              '• No cloud uploads, no ads, and no third-party trackers.\n'
                                              '• Avoid entering sensitive personal health info on shared computers.\n'
                                              '• You can export or permanently delete all demo data anytime.'
                                          : '• Stored locally in encrypted Android Keystore storage.\n'
                                              '• No cloud uploads, no ads, and no third-party trackers.\n'
                                              '• Never shared or sold to anyone.\n'
                                              '• You can export or permanently delete all data anytime.',
                                      style: textTheme.bodySmall?.copyWith(
                                        color: AppColors.plumText,
                                        height: 1.55,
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
                                    ListTile(
                                      contentPadding: EdgeInsets.zero,
                                      leading: const FleuviIconBadge(
                                        icon: Icons.lock_outline_rounded,
                                        backgroundColor: AppColors.blushSoft,
                                        iconColor: AppColors.blushRose,
                                        size: 42,
                                      ),
                                      title: Text(
                                        'App Lock (PIN & Biometrics)',
                                        style: textTheme.titleSmall,
                                      ),
                                      subtitle: Text(
                                        securityController.settings.isLockActive
                                            ? 'Enabled'
                                            : 'Optional • currently off',
                                        style: textTheme.bodySmall,
                                      ),
                                      trailing: const Icon(
                                        Icons.chevron_right_rounded,
                                      ),
                                      onTap: onOpenAppLock,
                                    ),
                                    const Divider(height: 16),
                                    Row(
                                      children: [
                                        const FleuviIconBadge(
                                          icon: Icons.visibility_off_outlined,
                                          backgroundColor:
                                              AppColors.lavenderSoft,
                                          iconColor: AppColors.lavenderDeep,
                                          size: 42,
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                'Discreet notifications',
                                                style: textTheme.titleSmall,
                                              ),
                                              Text(
                                                'Never expose period words on your lock screen',
                                                style: textTheme.bodySmall,
                                              ),
                                            ],
                                          ),
                                        ),
                                        Switch(
                                          value: discreet,
                                          activeThumbColor: AppColors.pureWhite,
                                          activeTrackColor:
                                              AppColors.lavenderDeep,
                                          onChanged: (v) =>
                                              remindersController.applySettings(
                                            remindersController.settings
                                                .copyWith(discreetMode: v),
                                            requestPermissionIfEnabling: false,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const Divider(height: 16),
                                    Row(
                                      children: [
                                        const FleuviIconBadge(
                                          icon: Icons.screenshot_outlined,
                                          backgroundColor: AppColors.skySoft,
                                          iconColor: AppColors.skyAccent,
                                          size: 42,
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                'Hide preview in Recent Apps',
                                                style: textTheme.titleSmall,
                                              ),
                                              Text(
                                                kIsWeb
                                                    ? 'Available in the Android app only'
                                                    : 'Blocks screenshots & task-switcher previews on Android',
                                                style: textTheme.bodySmall,
                                              ),
                                            ],
                                          ),
                                        ),
                                        Switch(
                                          value: hidePreview,
                                          activeThumbColor: AppColors.pureWhite,
                                          activeTrackColor: AppColors.skyAccent,
                                          onChanged: securityController
                                              .setHideAppPreview,
                                        ),
                                      ],
                                    ),
                                    const Divider(height: 16),
                                    ListTile(
                                      contentPadding: EdgeInsets.zero,
                                      leading: const FleuviIconBadge(
                                        icon: Icons.folder_outlined,
                                        backgroundColor: AppColors.cream,
                                        iconColor: AppColors.peachAccent,
                                        size: 42,
                                      ),
                                      title: Text(
                                        'Data Management',
                                        style: textTheme.titleSmall,
                                      ),
                                      subtitle: Text(
                                        'Export records or delete personal data',
                                        style: textTheme.bodySmall,
                                      ),
                                      trailing: const Icon(
                                        Icons.chevron_right_rounded,
                                      ),
                                      onTap: onOpenDataManagement,
                                    ),
                                  ],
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
