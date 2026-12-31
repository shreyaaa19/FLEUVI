import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/fleuvi_button.dart';
import '../../../core/widgets/fleuvi_card.dart';
import '../../../core/widgets/fleuvi_icon_badge.dart';
import '../../../data/models/user_profile.dart';
import '../widgets/onboarding_illustrations.dart';
import '../widgets/onboarding_scaffold.dart';

/// Step 4: Multi-select personal period-care goals.
class PeriodGoalsStep extends StatelessWidget {
  const PeriodGoalsStep({
    super.key,
    required this.selectedGoals,
    required this.onToggleGoal,
    required this.onNext,
    required this.onSkip,
    required this.onBack,
  });

  final List<PeriodGoal> selectedGoals;
  final ValueChanged<PeriodGoal> onToggleGoal;
  final VoidCallback onNext;
  final VoidCallback onSkip;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return OnboardingScaffold(
      stepIndex: 3,
      stepLabel: 'Step 3 of 5 • Optional',
      onBack: onBack,
      onSkip: onSkip,
      footer: FleuviButton(
        label: selectedGoals.isEmpty
            ? 'Continue'
            : 'Continue (${selectedGoals.length} selected)',
        icon: Icons.arrow_forward_rounded,
        expand: true,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        onPressed: onNext,
      ),
      child: Column(
        children: [
          const OnboardingStepEmblem(
            icon: Icons.auto_awesome_rounded,
            backgroundColor: AppColors.sageSoft,
            accentColor: AppColors.sageAccent,
          ),
          const SizedBox(height: 18),
          Text(
            'What would you love help with?',
            textAlign: TextAlign.center,
            style: textTheme.headlineMedium,
          ),
          const SizedBox(height: 8),
          Text(
            'Pick as many goals as you like — this helps FLEUVI feel truly '
            'yours. You can change them anytime.',
            textAlign: TextAlign.center,
            style: textTheme.bodyMedium,
          ),
          const SizedBox(height: 22),
          ...PeriodGoal.values.map((goal) {
            final isSelected = selectedGoals.contains(goal);
            final palette = _goalColors(goal);

            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: FleuviCard(
                onTap: () => onToggleGoal(goal),
                padding: const EdgeInsets.all(15),
                borderRadius: 22,
                color: isSelected ? palette.selectedBg : AppColors.pureWhite,
                borderColor: isSelected ? palette.accent : AppColors.hairline,
                showShadow: isSelected,
                child: Row(
                  children: [
                    FleuviIconBadge(
                      icon: goal.icon,
                      backgroundColor:
                          isSelected ? AppColors.pureWhite : palette.selectedBg,
                      iconColor: palette.accent,
                      size: 46,
                      iconSize: 22,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(goal.label, style: textTheme.titleSmall),
                          const SizedBox(height: 2),
                          Text(goal.subtitle, style: textTheme.bodySmall),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      width: 26,
                      height: 26,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isSelected ? palette.accent : Colors.transparent,
                        border: Border.all(
                          color:
                              isSelected ? palette.accent : AppColors.hairline,
                          width: 2,
                        ),
                      ),
                      child: isSelected
                          ? const Icon(
                              Icons.check_rounded,
                              size: 16,
                              color: AppColors.pureWhite,
                            )
                          : null,
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  _GoalColorSet _goalColors(PeriodGoal goal) {
    switch (goal) {
      case PeriodGoal.trackPeriods:
        return const _GoalColorSet(AppColors.blushSoft, AppColors.blushRose);
      case PeriodGoal.manageReminders:
        return const _GoalColorSet(
          AppColors.lavenderSoft,
          AppColors.lavenderDeep,
        );
      case PeriodGoal.understandSymptoms:
        return const _GoalColorSet(AppColors.peachSoft, AppColors.peachAccent);
      case PeriodGoal.improveHygiene:
        return const _GoalColorSet(AppColors.skySoft, AppColors.skyAccent);
      case PeriodGoal.improveWellness:
        return const _GoalColorSet(AppColors.sageSoft, AppColors.sageAccent);
    }
  }
}

class _GoalColorSet {
  const _GoalColorSet(this.selectedBg, this.accent);

  final Color selectedBg;
  final Color accent;
}
