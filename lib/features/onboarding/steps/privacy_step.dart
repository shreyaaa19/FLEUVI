import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/fleuvi_button.dart';
import '../../../core/widgets/fleuvi_card.dart';
import '../../../core/widgets/fleuvi_icon_badge.dart';
import '../widgets/onboarding_illustrations.dart';
import '../widgets/onboarding_scaffold.dart';

/// Step 6: Clear, beginner-friendly privacy promise before entering Home.
class PrivacyStep extends StatelessWidget {
  const PrivacyStep({
    super.key,
    required this.isSaving,
    required this.errorMessage,
    required this.isEditing,
    required this.onFinish,
    required this.onBack,
  });

  final bool isSaving;
  final String? errorMessage;
  final bool isEditing;
  final VoidCallback onFinish;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return OnboardingScaffold(
      stepIndex: 5,
      stepLabel: 'Step 5 of 5 • Privacy promise',
      onBack: onBack,
      footer: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (errorMessage != null) ...[
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Text(
                errorMessage!,
                textAlign: TextAlign.center,
                style: textTheme.bodySmall?.copyWith(
                  color: AppColors.blushRose,
                ),
              ),
            ),
          ],
          FleuviButton(
            label: isSaving
                ? 'Saving privately...'
                : (isEditing ? 'Save Preferences' : 'Start using FLEUVI'),
            icon: isSaving ? null : Icons.check_rounded,
            expand: true,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            onPressed: isSaving ? null : onFinish,
          ),
        ],
      ),
      child: Column(
        children: [
          const OnboardingStepEmblem(
            icon: Icons.lock_outline_rounded,
            backgroundColor: AppColors.lavenderSoft,
            accentColor: AppColors.lavenderDeep,
          ),
          const SizedBox(height: 18),
          Text(
            'Your privacy comes first',
            textAlign: TextAlign.center,
            style: textTheme.headlineMedium,
          ),
          const SizedBox(height: 8),
          Text(
            'Menstrual health details are deeply personal. Here is how FLEUVI '
            'protects you from day one.',
            textAlign: TextAlign.center,
            style: textTheme.bodyMedium,
          ),
          const SizedBox(height: 22),
          const _PrivacyPromiseCard(
            icon: Icons.phone_android_rounded,
            iconBg: AppColors.blushSoft,
            iconColor: AppColors.blushRose,
            title: 'Encrypted on your phone',
            description:
                'Your onboarding choices are stored locally in protected device '
                'storage — never uploaded to outside servers or sold.',
          ),
          const SizedBox(height: 12),
          const _PrivacyPromiseCard(
            icon: Icons.tune_rounded,
            iconBg: AppColors.lavenderSoft,
            iconColor: AppColors.lavenderDeep,
            title: 'Only what you choose to share',
            description:
                'FLEUVI asks only for helpful basics. Every personal question '
                'is optional, can be skipped, and can be edited anytime.',
          ),
          const SizedBox(height: 12),
          const _PrivacyPromiseCard(
            icon: Icons.notifications_paused_outlined,
            iconBg: AppColors.sageSoft,
            iconColor: AppColors.sageAccent,
            title: 'No surprise permissions',
            description:
                'We only ask for Android notification permission when live '
                'reminders are activated — never before you need them.',
          ),
          const SizedBox(height: 12),
          const _PrivacyPromiseCard(
            icon: Icons.card_giftcard_rounded,
            iconBg: AppColors.peachSoft,
            iconColor: AppColors.peachAccent,
            title: 'First 12 months free',
            description: AppConstants.freeTrialNote,
          ),
          const SizedBox(height: 16),
          FleuviCard(
            color: AppColors.cream,
            borderColor: AppColors.creamDeep,
            showShadow: false,
            padding: const EdgeInsets.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.info_outline_rounded,
                  size: 18,
                  color: AppColors.plumMuted,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    AppConstants.wellnessDisclaimer,
                    style: textTheme.bodySmall,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PrivacyPromiseCard extends StatelessWidget {
  const _PrivacyPromiseCard({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return FleuviCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FleuviIconBadge(
            icon: icon,
            backgroundColor: iconBg,
            iconColor: iconColor,
            size: 44,
            iconSize: 21,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: textTheme.titleSmall),
                const SizedBox(height: 3),
                Text(description, style: textTheme.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
