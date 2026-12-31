import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/fleuvi_brand_mark.dart';
import '../../../core/widgets/fleuvi_button.dart';
import '../../../core/widgets/fleuvi_tag_pill.dart';
import '../widgets/onboarding_illustrations.dart';

/// Step 1: Soft feminine Welcome Screen with logo, tagline, illustration,
/// Get Started button, and Already have an account option.
class WelcomeStep extends StatelessWidget {
  const WelcomeStep({
    super.key,
    required this.onGetStarted,
    required this.onExistingAccount,
    this.isEditing = false,
  });

  final VoidCallback onGetStarted;
  final VoidCallback onExistingAccount;
  final bool isEditing;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return LayoutBuilder(
      builder: (context, constraints) {
        final double illustrationSize =
            (constraints.maxWidth * 0.56).clamp(165.0, 230.0);

        return SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: (constraints.maxHeight - 48).clamp(0, double.infinity),
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Top logo + brand name
                    Column(
                      children: [
                        const FleuviBrandMark(size: 62),
                        const SizedBox(height: 14),
                        Text(
                          AppConstants.appName,
                          style: textTheme.displaySmall?.copyWith(
                            letterSpacing: 3.0,
                            fontSize: 32,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          AppConstants.tagline,
                          style: textTheme.titleMedium?.copyWith(
                            color: AppColors.blushRose,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),

                    // Center feminine botanical glow illustration
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      child: WelcomeGlowIllustration(size: illustrationSize),
                    ),

                    // Welcome message + primary & secondary actions
                    Column(
                      children: [
                        const FleuviTagPill(
                          label: 'Private • Gentle • Made for you',
                          icon: Icons.favorite_outline_rounded,
                          backgroundColor: AppColors.pureWhite,
                          textColor: AppColors.lavenderDeep,
                        ),
                        const SizedBox(height: 14),
                        Text(
                          'Welcome to your calm space\nfor period care.',
                          textAlign: TextAlign.center,
                          style: textTheme.headlineMedium,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Track your rhythm at your own pace, organize gentle '
                          'reminders, and keep your private health details safely '
                          'on your own phone.',
                          textAlign: TextAlign.center,
                          style: textTheme.bodyMedium?.copyWith(
                            color: AppColors.plumText.withValues(alpha: 0.78),
                          ),
                        ),
                        const SizedBox(height: 26),
                        FleuviButton(
                          label: isEditing ? 'Update Preferences' : 'Get Started',
                          icon: Icons.arrow_forward_rounded,
                          expand: true,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 16,
                          ),
                          onPressed: onGetStarted,
                        ),
                        const SizedBox(height: 10),
                        TextButton(
                          onPressed: onExistingAccount,
                          style: TextButton.styleFrom(
                            foregroundColor: AppColors.plumMuted,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                          ),
                          child: Text(
                            'Already have an account?',
                            style: textTheme.titleSmall?.copyWith(
                              color: AppColors.lavenderDeep,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
