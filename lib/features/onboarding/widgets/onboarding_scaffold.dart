import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../onboarding_controller.dart';

/// Shared pastel layout wrapper for steps 2–6 of FLEUVI onboarding.
class OnboardingScaffold extends StatelessWidget {
  const OnboardingScaffold({
    super.key,
    required this.stepIndex,
    required this.child,
    required this.footer,
    this.onBack,
    this.onSkip,
    this.skipLabel = 'Skip',
    this.stepLabel,
  });

  /// Zero-based index within the inner steps (1..5 of 6 total screens).
  final int stepIndex;
  final Widget child;
  final Widget footer;
  final VoidCallback? onBack;
  final VoidCallback? onSkip;
  final String skipLabel;
  final String? stepLabel;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final progress = (stepIndex + 1) / OnboardingController.totalSteps;

    return Column(
      children: [
        // Top bar with Back, smooth progress indicator, and optional Skip
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
          child: Row(
            children: [
              SizedBox(
                width: 44,
                height: 44,
                child: onBack == null
                    ? null
                    : Material(
                        color: AppColors.pureWhite.withValues(alpha: 0.9),
                        shape: const CircleBorder(
                          side: BorderSide(color: AppColors.hairline),
                        ),
                        child: InkWell(
                          onTap: onBack,
                          customBorder: const CircleBorder(),
                          child: const Icon(
                            Icons.arrow_back_rounded,
                            size: 20,
                            color: AppColors.plumText,
                          ),
                        ),
                      ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: LinearProgressIndicator(
                          value: progress,
                          minHeight: 7,
                          backgroundColor:
                              AppColors.blushPink.withValues(alpha: 0.22),
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            AppColors.blushRose,
                          ),
                        ),
                      ),
                      if (stepLabel != null) ...[
                        const SizedBox(height: 5),
                        Text(
                          stepLabel!,
                          style: textTheme.bodySmall?.copyWith(
                            fontSize: 11.5,
                            color: AppColors.plumLight,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              SizedBox(
                width: 56,
                child: onSkip == null
                    ? null
                    : TextButton(
                        onPressed: onSkip,
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.plumMuted,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 6,
                          ),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: Text(
                          skipLabel,
                          style: textTheme.labelMedium?.copyWith(
                            color: AppColors.plumMuted,
                          ),
                        ),
                      ),
              ),
            ],
          ),
        ),

        // Scrollable step body
        Expanded(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(22, 16, 22, 20),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: child,
              ),
            ),
          ),
        ),

        // Pinned rounded action footer
        Padding(
          padding: const EdgeInsets.fromLTRB(22, 6, 22, 20),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: footer,
            ),
          ),
        ),
      ],
    );
  }
}
