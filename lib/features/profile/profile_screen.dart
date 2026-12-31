import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/fleuvi_brand_mark.dart';
import '../../core/widgets/fleuvi_card.dart';
import '../../core/widgets/fleuvi_coming_soon_sheet.dart';
import '../../core/widgets/fleuvi_icon_badge.dart';
import '../../core/widgets/fleuvi_section_header.dart';
import '../../core/widgets/fleuvi_tag_pill.dart';
import '../../data/models/subscription_info.dart';
import '../../data/models/user_profile.dart';

/// Complete Phase 7 Profile tab connecting preferences, cycle settings,
/// notifications, privacy, App Lock, data control, subscription info & About.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    required this.profile,
    required this.entryCount,
    required this.activeReminderCount,
    required this.isAppLockEnabled,
    required this.subscriptionInfo,
    required this.onEditPreferences,
    required this.onEditCycleInfo,
    required this.onReplayWelcome,
    required this.onOpenDiary,
    required this.onOpenReminders,
    required this.onOpenPrivacy,
    required this.onOpenAppLock,
    required this.onOpenDataManagement,
    required this.onOpenSubscription,
  });

  final UserProfile profile;
  final int entryCount;
  final int activeReminderCount;
  final bool isAppLockEnabled;
  final SubscriptionInfo subscriptionInfo;
  final VoidCallback onEditPreferences;
  final VoidCallback onEditCycleInfo;
  final VoidCallback onReplayWelcome;
  final VoidCallback onOpenDiary;
  final VoidCallback onOpenReminders;
  final VoidCallback onOpenPrivacy;
  final VoidCallback onOpenAppLock;
  final VoidCallback onOpenDataManagement;
  final VoidCallback onOpenSubscription;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Profile', style: textTheme.displaySmall),
              const SizedBox(height: 16),

              // Branded Profile Summary Card
              FleuviCard(
                gradient: AppColors.heroGradient,
                borderRadius: 28,
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    const FleuviBrandMark(size: 58),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            profile.hasPreferredName
                                ? profile.preferredName!.trim()
                                : AppConstants.appName,
                            style: textTheme.headlineSmall?.copyWith(
                              letterSpacing:
                                  profile.hasPreferredName ? 0.2 : 1.2,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            AppConstants.tagline,
                            style: textTheme.bodyMedium?.copyWith(
                              color: AppColors.blushRose,
                            ),
                          ),
                          const SizedBox(height: 8),
                          FleuviTagPill(
                            label: isAppLockEnabled
                                ? 'Locked & private'
                                : 'Private on this device',
                            icon: Icons.lock_outline_rounded,
                            backgroundColor: AppColors.pureWhite,
                            textColor: AppColors.lavenderDeep,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // First 12 Months Free interactive card (no payments yet)
              FleuviCard(
                onTap: onOpenSubscription,
                color: AppColors.lavenderSoft,
                borderColor: AppColors.lavender.withValues(alpha: 0.6),
                showShadow: false,
                padding: const EdgeInsets.all(18),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const FleuviIconBadge(
                      icon: Icons.card_giftcard_rounded,
                      backgroundColor: AppColors.pureWhite,
                      iconColor: AppColors.lavenderDeep,
                      size: 46,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'First 12 Months Free',
                            style: textTheme.titleMedium,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            subscriptionInfo.isFreePeriodActive
                                ? '${subscriptionInfo.daysRemaining} days left • No payments enabled.'
                                : 'Free period info • No charges enabled.',
                            style: textTheme.bodySmall?.copyWith(
                              color: AppColors.plumText,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right_rounded,
                      color: AppColors.lavenderDeep,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              const FleuviSectionHeader(
                title: 'Settings & privacy',
                subtitle: 'Full control over your personal space',
              ),
              const SizedBox(height: 12),

              FleuviCard(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Column(
                  children: [
                    _SettingsRow(
                      icon: Icons.tune_rounded,
                      iconBg: AppColors.blushSoft,
                      iconColor: AppColors.blushRose,
                      title: 'Edit personal preferences',
                      subtitle: profile.goals.isEmpty
                          ? 'Preferred name & goals'
                          : '${profile.goals.length} goals saved on device',
                      trailingLabel: 'Edit',
                      onTap: onEditPreferences,
                    ),
                    const Divider(indent: 70, endIndent: 16),
                    _SettingsRow(
                      icon: Icons.calendar_month_outlined,
                      iconBg: AppColors.lavenderSoft,
                      iconColor: AppColors.lavenderDeep,
                      title: 'Edit cycle information',
                      subtitle: 'Last period, cycle & duration defaults',
                      trailingLabel: 'Edit',
                      onTap: onEditCycleInfo,
                    ),
                    const Divider(indent: 70, endIndent: 16),
                    _SettingsRow(
                      icon: Icons.notifications_none_rounded,
                      iconBg: AppColors.blushSoft,
                      iconColor: AppColors.blushRose,
                      title: 'Manage notifications',
                      subtitle: activeReminderCount > 0
                          ? '$activeReminderCount ${activeReminderCount == 1 ? "reminder" : "reminders"} scheduled'
                          : 'Period, pad timer, water & daily care',
                      trailingLabel: 'Open',
                      onTap: onOpenReminders,
                    ),
                    const Divider(indent: 70, endIndent: 16),
                    _SettingsRow(
                      icon: Icons.edit_note_rounded,
                      iconBg: AppColors.peachSoft,
                      iconColor: AppColors.peachAccent,
                      title: 'Personal Health Diary',
                      subtitle: entryCount == 0
                          ? 'Write your first private diary entry'
                          : '$entryCount ${entryCount == 1 ? "entry" : "entries"} saved on phone',
                      trailingLabel: 'Open',
                      onTap: onOpenDiary,
                    ),
                    const Divider(indent: 70, endIndent: 16),
                    _SettingsRow(
                      icon: Icons.shield_outlined,
                      iconBg: AppColors.sageSoft,
                      iconColor: AppColors.sageAccent,
                      title: 'Privacy settings',
                      subtitle: 'Local encryption, discreet alerts & preview',
                      trailingLabel: 'Open',
                      onTap: onOpenPrivacy,
                    ),
                    const Divider(indent: 70, endIndent: 16),
                    _SettingsRow(
                      icon: Icons.lock_outline_rounded,
                      iconBg: AppColors.lavenderSoft,
                      iconColor: AppColors.lavenderDeep,
                      title: 'App lock settings',
                      subtitle: isAppLockEnabled
                          ? 'PIN protection is active'
                          : 'Optional PIN & biometrics',
                      trailingLabel: isAppLockEnabled ? 'On' : 'Off',
                      onTap: onOpenAppLock,
                    ),
                    const Divider(indent: 70, endIndent: 16),
                    _SettingsRow(
                      icon: Icons.download_outlined,
                      iconBg: AppColors.skySoft,
                      iconColor: AppColors.skyAccent,
                      title: 'Data management',
                      subtitle: 'Export or delete personal app data',
                      trailingLabel: 'Open',
                      onTap: onOpenDataManagement,
                    ),
                    const Divider(indent: 70, endIndent: 16),
                    _SettingsRow(
                      icon: Icons.card_giftcard_rounded,
                      iconBg: AppColors.lavenderSoft,
                      iconColor: AppColors.lavenderDeep,
                      title: 'Subscription information',
                      subtitle: 'First 12 months free • no billing yet',
                      trailingLabel: 'View',
                      onTap: onOpenSubscription,
                    ),
                    const Divider(indent: 70, endIndent: 16),
                    _SettingsRow(
                      icon: Icons.auto_awesome_outlined,
                      iconBg: AppColors.cream,
                      iconColor: AppColors.peachAccent,
                      title: 'Welcome Experience',
                      subtitle: 'Replay FLEUVI onboarding anytime',
                      trailingLabel: 'View',
                      onTap: onReplayWelcome,
                    ),
                    const Divider(indent: 70, endIndent: 16),
                    _SettingsRow(
                      icon: Icons.info_outline_rounded,
                      iconBg: AppColors.cream,
                      iconColor: AppColors.plumText,
                      title: 'About FLEUVI',
                      subtitle: 'Version, privacy promise & disclaimer',
                      trailingLabel: 'View',
                      onTap: () => showFleuviComingSoonSheet(
                        context,
                        title: 'About FLEUVI',
                        description:
                            '${AppConstants.tagline}\n\n'
                            '${AppConstants.privacyNotice}\n\n'
                            '${AppConstants.wellnessDisclaimer}\n\n'
                            '${AppConstants.freeTrialNote}',
                        phaseLabel: 'v1.0.0 • Private Edition',
                        icon: Icons.spa_outlined,
                        badgeColor: AppColors.blushSoft,
                        iconColor: AppColors.blushRose,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 18),
              Center(
                child: Text(
                  'FLEUVI • Your flow, your glow. (v1.0.0)',
                  style: textTheme.bodySmall?.copyWith(
                    color: AppColors.plumLight,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SettingsRow extends StatelessWidget {
  const _SettingsRow({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.trailingLabel,
    required this.onTap,
  });

  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String title;
  final String subtitle;
  final String trailingLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            FleuviIconBadge(
              icon: icon,
              backgroundColor: iconBg,
              iconColor: iconColor,
              size: 40,
              iconSize: 20,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: textTheme.titleSmall),
                  const SizedBox(height: 1),
                  Text(subtitle, style: textTheme.bodySmall),
                ],
              ),
            ),
            const SizedBox(width: 8),
            FleuviTagPill(
              label: trailingLabel,
              backgroundColor: AppColors.blushMist,
              textColor: AppColors.plumMuted,
            ),
          ],
        ),
      ),
    );
  }
}
