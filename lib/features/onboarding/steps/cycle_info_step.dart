import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/fleuvi_button.dart';
import '../../../core/widgets/fleuvi_card.dart';
import '../../../core/widgets/fleuvi_tag_pill.dart';
import '../widgets/onboarding_illustrations.dart';
import '../widgets/onboarding_scaffold.dart';

/// Step 3: Optional cycle baseline details with explicit "I don't know" options.
/// Does NOT calculate or show any fake cycle predictions.
class CycleInfoStep extends StatelessWidget {
  const CycleInfoStep({
    super.key,
    required this.lastPeriodDate,
    required this.lastPeriodUnknown,
    required this.cycleLengthDays,
    required this.cycleLengthUnknown,
    required this.periodDurationDays,
    required this.periodDurationUnknown,
    required this.onSelectLastPeriodDate,
    required this.onToggleLastPeriodUnknown,
    required this.onChangeCycleLength,
    required this.onToggleCycleLengthUnknown,
    required this.onChangePeriodDuration,
    required this.onTogglePeriodDurationUnknown,
    required this.onNext,
    required this.onSkip,
    required this.onBack,
  });

  final DateTime? lastPeriodDate;
  final bool lastPeriodUnknown;
  final int? cycleLengthDays;
  final bool cycleLengthUnknown;
  final int? periodDurationDays;
  final bool periodDurationUnknown;

  final ValueChanged<DateTime> onSelectLastPeriodDate;
  final ValueChanged<bool> onToggleLastPeriodUnknown;
  final ValueChanged<int> onChangeCycleLength;
  final ValueChanged<bool> onToggleCycleLengthUnknown;
  final ValueChanged<int> onChangePeriodDuration;
  final ValueChanged<bool> onTogglePeriodDurationUnknown;

  final VoidCallback onNext;
  final VoidCallback onSkip;
  final VoidCallback onBack;

  Future<void> _pickDate(BuildContext context) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final initial = lastPeriodDate != null && !lastPeriodDate!.isAfter(today)
        ? lastPeriodDate!
        : today;

    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(today.year - 1, today.month, today.day),
      lastDate: today,
      helpText: 'First day of your last period',
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(
                  primary: AppColors.blushRose,
                  onPrimary: AppColors.pureWhite,
                  surface: AppColors.softWhite,
                  onSurface: AppColors.plumText,
                ),
          ),
          child: child ?? const SizedBox.shrink(),
        );
      },
    );

    if (picked != null) {
      onSelectLastPeriodDate(picked);
    }
  }

  String _formatDate(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return OnboardingScaffold(
      stepIndex: 2,
      stepLabel: 'Step 2 of 5 • Optional',
      onBack: widgetCallback(onBack),
      onSkip: onSkip,
      footer: FleuviButton(
        label: 'Continue',
        icon: Icons.arrow_forward_rounded,
        expand: true,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        onPressed: onNext,
      ),
      child: Column(
        children: [
          const OnboardingStepEmblem(
            icon: Icons.calendar_month_rounded,
            backgroundColor: AppColors.lavenderSoft,
            accentColor: AppColors.lavenderDeep,
          ),
          const SizedBox(height: 18),
          Text(
            'Tell us about your cycle',
            textAlign: TextAlign.center,
            style: textTheme.headlineMedium,
          ),
          const SizedBox(height: 8),
          Text(
            'Share only what you know. Choosing "I don\'t know" is totally '
            'okay — you can update everything later.',
            textAlign: TextAlign.center,
            style: textTheme.bodyMedium,
          ),
          const SizedBox(height: 22),

          // 1. First day of last period
          FleuviCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'First day of your last period',
                  style: textTheme.titleSmall,
                ),
                const SizedBox(height: 10),
                InkWell(
                  onTap: () => _pickDate(context),
                  borderRadius: BorderRadius.circular(18),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.blushMist,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: lastPeriodDate != null && !lastPeriodUnknown
                            ? AppColors.blushPink
                            : AppColors.hairline,
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.event_outlined,
                          size: 20,
                          color: AppColors.blushRose,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            lastPeriodUnknown
                                ? "I don't know yet"
                                : (lastPeriodDate != null
                                    ? _formatDate(lastPeriodDate!)
                                    : 'Tap to choose a date'),
                            style: textTheme.bodyLarge?.copyWith(
                              color: lastPeriodDate != null && !lastPeriodUnknown
                                  ? AppColors.plumText
                                  : AppColors.plumMuted,
                            ),
                          ),
                        ),
                        const Icon(
                          Icons.chevron_right_rounded,
                          color: AppColors.plumLight,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                _UnknownOptionChip(
                  selected: lastPeriodUnknown,
                  onTap: () => onToggleLastPeriodUnknown(!lastPeriodUnknown),
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          // 2. Average cycle length
          _NumberStepperCard(
            title: 'Average cycle length',
            helper: 'Days from the start of one period to the next',
            value: cycleLengthDays,
            defaultValue: 28,
            min: 21,
            max: 45,
            unit: 'days',
            isUnknown: cycleLengthUnknown,
            onChanged: onChangeCycleLength,
            onToggleUnknown: () =>
                onToggleCycleLengthUnknown(!cycleLengthUnknown),
          ),

          const SizedBox(height: 14),

          // 3. Average period duration
          _NumberStepperCard(
            title: 'Average period duration',
            helper: 'How many days your period usually lasts',
            value: periodDurationDays,
            defaultValue: 5,
            min: 2,
            max: 10,
            unit: 'days',
            isUnknown: periodDurationUnknown,
            onChanged: onChangePeriodDuration,
            onToggleUnknown: () =>
                onTogglePeriodDurationUnknown(!periodDurationUnknown),
          ),

          const SizedBox(height: 16),
          const FleuviTagPill(
            label: 'No predictions are generated in this step',
            icon: Icons.info_outline_rounded,
            backgroundColor: AppColors.cream,
            textColor: AppColors.plumMuted,
          ),
        ],
      ),
    );
  }

  VoidCallback widgetCallback(VoidCallback fn) => fn;
}

class _NumberStepperCard extends StatelessWidget {
  const _NumberStepperCard({
    required this.title,
    required this.helper,
    required this.value,
    required this.defaultValue,
    required this.min,
    required this.max,
    required this.unit,
    required this.isUnknown,
    required this.onChanged,
    required this.onToggleUnknown,
  });

  final String title;
  final String helper;
  final int? value;
  final int defaultValue;
  final int min;
  final int max;
  final String unit;
  final bool isUnknown;
  final ValueChanged<int> onChanged;
  final VoidCallback onToggleUnknown;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final displayValue = value ?? defaultValue;
    final hasChosenValue = !isUnknown && value != null;

    return FleuviCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: textTheme.titleSmall),
          const SizedBox(height: 2),
          Text(helper, style: textTheme.bodySmall),
          const SizedBox(height: 12),
          Row(
            children: [
              _StepperCircleButton(
                icon: Icons.remove_rounded,
                enabled: !isUnknown && displayValue > min,
                onTap: () => onChanged(
                  (hasChosenValue ? value! - 1 : defaultValue).clamp(min, max),
                ),
              ),
              Expanded(
                child: Column(
                  children: [
                    Text(
                      isUnknown
                          ? "I don't know"
                          : (hasChosenValue ? '$value $unit' : 'Not set'),
                      style: textTheme.headlineSmall?.copyWith(
                        color: isUnknown || !hasChosenValue
                            ? AppColors.plumMuted
                            : AppColors.blushRose,
                      ),
                    ),
                    if (!isUnknown && !hasChosenValue)
                      Text(
                        'Tap + or − to set',
                        style: textTheme.bodySmall?.copyWith(
                          color: AppColors.plumLight,
                        ),
                      ),
                  ],
                ),
              ),
              _StepperCircleButton(
                icon: Icons.add_rounded,
                enabled: !isUnknown && displayValue < max,
                onTap: () => onChanged(
                  (hasChosenValue ? value! + 1 : defaultValue).clamp(min, max),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _UnknownOptionChip(
            selected: isUnknown,
            onTap: onToggleUnknown,
          ),
        ],
      ),
    );
  }
}

class _StepperCircleButton extends StatelessWidget {
  const _StepperCircleButton({
    required this.icon,
    required this.enabled,
    required this.onTap,
  });

  final IconData icon;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: enabled ? 1 : 0.4,
      child: Material(
        color: AppColors.blushSoft,
        shape: const CircleBorder(),
        child: InkWell(
          onTap: enabled ? onTap : null,
          customBorder: const CircleBorder(),
          child: SizedBox(
            width: 44,
            height: 44,
            child: Icon(icon, color: AppColors.blushRose, size: 22),
          ),
        ),
      ),
    );
  }
}

class _UnknownOptionChip extends StatelessWidget {
  const _UnknownOptionChip({
    required this.selected,
    required this.onTap,
  });

  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.lavenderSoft : AppColors.softWhite,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected ? AppColors.lavenderDeep : AppColors.hairline,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              selected
                  ? Icons.check_circle_rounded
                  : Icons.radio_button_unchecked_rounded,
              size: 17,
              color: selected ? AppColors.lavenderDeep : AppColors.plumLight,
            ),
            const SizedBox(width: 6),
            Text(
              "I don't know",
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: selected
                        ? AppColors.lavenderDeep
                        : AppColors.plumMuted,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
