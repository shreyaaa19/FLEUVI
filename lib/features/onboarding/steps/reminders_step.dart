import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/fleuvi_button.dart';
import '../../../core/widgets/fleuvi_card.dart';
import '../../../core/widgets/fleuvi_icon_badge.dart';
import '../../../core/widgets/fleuvi_tag_pill.dart';
import '../../../data/models/user_profile.dart';
import '../widgets/onboarding_illustrations.dart';
import '../widgets/onboarding_scaffold.dart';

/// Step 5: Customizable reminder preferences.
/// Saves preferences locally WITHOUT prematurely asking Android for notification permission.
class RemindersStep extends StatelessWidget {
  const RemindersStep({
    super.key,
    required this.reminders,
    required this.onChanged,
    required this.onNext,
    required this.onSkip,
    required this.onBack,
  });

  final ReminderPreferences reminders;
  final ValueChanged<ReminderPreferences> onChanged;
  final VoidCallback onNext;
  final VoidCallback onSkip;
  final VoidCallback onBack;

  Future<void> _pickTime(
    BuildContext context, {
    required TimeOfDay initialTime,
    required ValueChanged<TimeOfDay> onPicked,
  }) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: initialTime,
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
      onPicked(picked);
    }
  }

  String _formatTime(BuildContext context, TimeOfDay time) {
    final localizations = MaterialLocalizations.of(context);
    return localizations.formatTimeOfDay(time);
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return OnboardingScaffold(
      stepIndex: 4,
      stepLabel: 'Step 4 of 5 • Optional',
      onBack: onBack,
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
            icon: Icons.notifications_active_outlined,
            backgroundColor: AppColors.peachSoft,
            accentColor: AppColors.peachAccent,
          ),
          const SizedBox(height: 18),
          Text(
            'Gentle reminders, your way',
            textAlign: TextAlign.center,
            style: textTheme.headlineMedium,
          ),
          const SizedBox(height: 8),
          Text(
            'Choose which reminders you would like later. You can customize '
            'or turn them off anytime.',
            textAlign: TextAlign.center,
            style: textTheme.bodyMedium,
          ),
          const SizedBox(height: 22),

          // 1. Period notifications
          FleuviCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _ReminderToggleRow(
                  icon: Icons.calendar_today_outlined,
                  iconBg: AppColors.blushSoft,
                  iconColor: AppColors.blushRose,
                  title: 'Period notifications',
                  subtitle: 'Gentle heads-up before your estimated date',
                  value: reminders.periodNotificationsEnabled,
                  onChanged: (value) => onChanged(
                    reminders.copyWith(periodNotificationsEnabled: value),
                  ),
                ),
                if (reminders.periodNotificationsEnabled) ...[
                  const SizedBox(height: 12),
                  Text(
                    'Notify me before:',
                    style: textTheme.bodySmall,
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [0, 1, 2, 3].map((days) {
                      final isSelected = reminders.periodDaysBefore == days;
                      final label = days == 0
                          ? 'On the day'
                          : '$days ${days == 1 ? "day" : "days"} before';
                      return ChoiceChip(
                        label: Text(label),
                        selected: isSelected,
                        showCheckmark: false,
                        selectedColor: AppColors.blushSoft,
                        backgroundColor: AppColors.softWhite,
                        side: BorderSide(
                          color: isSelected
                              ? AppColors.blushRose
                              : AppColors.hairline,
                        ),
                        labelStyle: textTheme.labelMedium?.copyWith(
                          color: isSelected
                              ? AppColors.blushRose
                              : AppColors.plumMuted,
                        ),
                        onSelected: (_) => onChanged(
                          reminders.copyWith(periodDaysBefore: days),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(height: 14),

          // 2. Morning care reminder
          FleuviCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _ReminderToggleRow(
                  icon: Icons.wb_sunny_outlined,
                  iconBg: AppColors.cream,
                  iconColor: AppColors.peachAccent,
                  title: 'Morning care reminders',
                  subtitle: 'Soft hydration and comfort check-in',
                  value: reminders.morningCareEnabled,
                  onChanged: (value) => onChanged(
                    reminders.copyWith(morningCareEnabled: value),
                  ),
                ),
                if (reminders.morningCareEnabled) ...[
                  const SizedBox(height: 10),
                  _TimePillButton(
                    label: 'Morning time',
                    timeText: _formatTime(context, reminders.morningTime),
                    onTap: () => _pickTime(
                      context,
                      initialTime: reminders.morningTime,
                      onPicked: (picked) => onChanged(
                        reminders.copyWith(
                          morningCareHour: picked.hour,
                          morningCareMinute: picked.minute,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(height: 14),

          // 3. Night-time care reminder
          FleuviCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _ReminderToggleRow(
                  icon: Icons.nightlight_outlined,
                  iconBg: AppColors.lavenderSoft,
                  iconColor: AppColors.lavenderDeep,
                  title: 'Night-time care reminders',
                  subtitle: 'Peaceful wind-down & rest reminder',
                  value: reminders.nightCareEnabled,
                  onChanged: (value) => onChanged(
                    reminders.copyWith(nightCareEnabled: value),
                  ),
                ),
                if (reminders.nightCareEnabled) ...[
                  const SizedBox(height: 10),
                  _TimePillButton(
                    label: 'Night time',
                    timeText: _formatTime(context, reminders.nightTime),
                    onTap: () => _pickTime(
                      context,
                      initialTime: reminders.nightTime,
                      onPicked: (picked) => onChanged(
                        reminders.copyWith(
                          nightCareHour: picked.hour,
                          nightCareMinute: picked.minute,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(height: 14),

          // 4. Discreet wording option
          FleuviCard(
            color: AppColors.blushMist,
            showShadow: false,
            padding: const EdgeInsets.all(16),
            child: _ReminderToggleRow(
              icon: Icons.visibility_off_outlined,
              iconBg: AppColors.pureWhite,
              iconColor: AppColors.lavenderDeep,
              title: 'Discreet notification wording',
              subtitle: 'Keep lock-screen messages private',
              value: reminders.discreetMode,
              onChanged: (value) => onChanged(
                reminders.copyWith(discreetMode: value),
              ),
            ),
          ),

          const SizedBox(height: 16),
          const FleuviTagPill(
            label: 'Notification permission asked only when live alerts start',
            icon: Icons.shield_outlined,
            backgroundColor: AppColors.sageSoft,
            textColor: AppColors.sageAccent,
          ),
        ],
      ),
    );
  }
}

class _ReminderToggleRow extends StatelessWidget {
  const _ReminderToggleRow({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Row(
      children: [
        FleuviIconBadge(
          icon: icon,
          backgroundColor: iconBg,
          iconColor: iconColor,
          size: 42,
          iconSize: 20,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: textTheme.titleSmall),
              const SizedBox(height: 2),
              Text(subtitle, style: textTheme.bodySmall),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Switch(
          value: value,
          onChanged: onChanged,
          activeThumbColor: AppColors.pureWhite,
          activeTrackColor: AppColors.blushRose,
          inactiveThumbColor: AppColors.pureWhite,
          inactiveTrackColor: AppColors.hairline,
        ),
      ],
    );
  }
}

class _TimePillButton extends StatelessWidget {
  const _TimePillButton({
    required this.label,
    required this.timeText,
    required this.onTap,
  });

  final String label;
  final String timeText;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.blushMist,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.hairline),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.schedule_rounded,
              size: 18,
              color: AppColors.blushRose,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(label, style: textTheme.bodySmall),
            ),
            Text(
              timeText,
              style: textTheme.titleSmall?.copyWith(color: AppColors.blushRose),
            ),
            const SizedBox(width: 4),
            const Icon(
              Icons.edit_outlined,
              size: 15,
              color: AppColors.plumLight,
            ),
          ],
        ),
      ),
    );
  }
}
