import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/fleuvi_brand_mark.dart';
import '../../core/widgets/fleuvi_button.dart';
import '../../core/widgets/fleuvi_card.dart';
import '../../core/widgets/fleuvi_icon_badge.dart';
import '../../core/widgets/fleuvi_section_header.dart';
import '../../core/widgets/fleuvi_tag_pill.dart';

import '../../data/models/daily_log_entry.dart';
import '../../data/models/user_profile.dart';
import '../cycle/cycle_calculator.dart';
import '../reminders/reminders_controller.dart';
import '../tracking/widgets/today_summary_card.dart';

/// Home dashboard for FLEUVI.
/// Preserves the Phase 1 design and shows only real saved data and clearly
/// labeled estimates — zero fake health data or guaranteed predictions.
class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.profile,
    required this.todayEntry,
    required this.cycleSummary,
    required this.remindersController,
    required this.onNavigateToTab,
    required this.onEditPreferences,
    required this.onOpenTracking,
    required this.onOpenReminders,
    required this.onOpenDiary,
  });

  final UserProfile profile;
  final DailyLogEntry? todayEntry;
  final CycleSummary cycleSummary;
  final RemindersController remindersController;
  final ValueChanged<int> onNavigateToTab;
  final VoidCallback onEditPreferences;
  final void Function({bool focusDiary}) onOpenTracking;
  final VoidCallback onOpenReminders;
  final VoidCallback onOpenDiary;

  String _formatSavedSummary() {
    if (cycleSummary.hasEstimatedPeriod) {
      final parts = <String>[
        'Est. next period: ${cycleSummary.estimatedNextPeriodWindow!.formatShort()}',
      ];
      if (cycleSummary.averageCycleLengthDays != null) {
        parts.add('Avg. cycle: ${cycleSummary.averageCycleLengthDays} days');
      }
      return '${parts.join(' • ')}\nEstimate only — cycles can vary.';
    }

    final parts = <String>[];
    if (profile.lastPeriodStartDate != null) {
      final d = profile.lastPeriodStartDate!;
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
      parts.add('Last period: ${d.day} ${months[d.month - 1]}');
    }
    if (profile.averageCycleLengthDays != null) {
      parts.add('Cycle: ${profile.averageCycleLengthDays} days');
    }
    if (profile.averagePeriodDurationDays != null) {
      parts.add('Duration: ${profile.averagePeriodDurationDays} days');
    }
    if (parts.isEmpty) {
      return 'No cycle details entered yet. Log a period in the Cycle tab '
          'whenever you are ready to view estimated windows.';
    }
    return '${parts.join(' • ')}.\nLog your period dates in Cycle to unlock estimates.';
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Brand header
              Row(
                children: [
                  const FleuviBrandMark(size: 46),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppConstants.appName,
                          style: textTheme.headlineSmall?.copyWith(
                            letterSpacing: 1.4,
                          ),
                        ),
                        Text(
                          AppConstants.tagline,
                          style: textTheme.bodySmall?.copyWith(
                            color: AppColors.blushRose,
                          ),
                        ),
                      ],
                    ),
                  ),
                  _CircleActionButton(
                    icon: Icons.notifications_none_rounded,
                    tooltip: 'Reminders',
                    onTap: onOpenReminders,
                  ),
                ],
              ),

              const SizedBox(height: 22),

              // Signature Hero Card (honest empty state — no fake dates)
              FleuviCard(
                gradient: AppColors.heroGradient,
                borderRadius: 28,
                padding: const EdgeInsets.all(22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FleuviTagPill(
                      label: cycleSummary.currentCycleDay != null
                          ? 'Cycle Day ${cycleSummary.currentCycleDay} • Estimate'
                          : (profile.hasAnyCycleInfo ||
                                  cycleSummary.lastRecordedPeriod != null
                              ? 'Cycle saved privately'
                              : 'No cycle details yet'),
                      icon: Icons.spa_outlined,
                      backgroundColor: AppColors.pureWhite,
                      textColor: AppColors.lavenderDeep,
                    ),
                    const SizedBox(height: 14),
                    Text(
                      profile.hasPreferredName
                          ? 'Hi, ${profile.preferredName!.trim()}!\nWelcome back.'
                          : 'A soft, private space\nmade for your rhythm.',
                      style: textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _formatSavedSummary(),
                      style: textTheme.bodyMedium?.copyWith(
                        color: AppColors.plumText.withValues(alpha: 0.8),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        FleuviButton(
                          label: cycleSummary.hasEstimatedPeriod
                              ? 'Open Calendar'
                              : (profile.hasAnyCycleInfo
                                  ? 'Edit Preferences'
                                  : 'Add Preferences'),
                          icon: cycleSummary.hasEstimatedPeriod
                              ? Icons.calendar_month_rounded
                              : Icons.tune_rounded,
                          onPressed: cycleSummary.hasEstimatedPeriod
                              ? () => onNavigateToTab(1)
                              : onEditPreferences,
                        ),
                        FleuviButton(
                          label: 'Explore Care',
                          variant: FleuviButtonVariant.secondary,
                          onPressed: () => onNavigateToTab(2),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Today's live check-in card (zero fake data)
              TodaySummaryCard(
                entry: todayEntry,
                onLogOrEdit: () => onOpenTracking(),
              ),

              // Active Pad Check Card (shown only when timer is actually active)
              if (remindersController.settings.padReminderEnabled &&
                  remindersController.settings.nextPadCheckAt != null) ...[
                const SizedBox(height: 14),
                FleuviCard(
                  onTap: onOpenReminders,
                  color: AppColors.lavenderSoft,
                  borderColor: AppColors.lavender.withValues(alpha: 0.7),
                  showShadow: false,
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const FleuviIconBadge(
                            icon: Icons.timer_outlined,
                            backgroundColor: AppColors.pureWhite,
                            iconColor: AppColors.lavenderDeep,
                            size: 40,
                            iconSize: 20,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Pad check reminder',
                                  style: textTheme.titleSmall,
                                ),
                                Text(
                                  'Next check: ${MaterialLocalizations.of(context).formatTimeOfDay(TimeOfDay.fromDateTime(remindersController.settings.nextPadCheckAt!))}',
                                  style: textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          FleuviButton(
                            label: 'I changed it',
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 9,
                            ),
                            onPressed: remindersController.markPadChanged,
                          ),
                          FleuviButton(
                            label:
                                'Snooze ${remindersController.settings.snoozeMinutes}m',
                            variant: FleuviButtonVariant.secondary,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 9,
                            ),
                            onPressed: () =>
                                remindersController.snoozePadReminder(),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 24),

              // Quick Actions Grid
              const FleuviSectionHeader(
                title: 'Quick actions',
                subtitle: 'Everything gentle and organized in one place',
              ),
              const SizedBox(height: 14),
              LayoutBuilder(
                builder: (context, constraints) {
                  const double spacing = 12;
                  final double cardWidth =
                      (constraints.maxWidth - spacing) / 2;

                  return Wrap(
                    spacing: spacing,
                    runSpacing: spacing,
                    children: [
                      SizedBox(
                        width: cardWidth,
                        child: _QuickActionCard(
                          icon: Icons.water_drop_outlined,
                          title: 'Log Check-In',
                          subtitle: 'Flow, pain & mood',
                          badgeText: todayEntry == null ? 'Log' : 'Edit',
                          badgeBg: AppColors.blushSoft,
                          accentColor: AppColors.blushRose,
                          onTap: () => onOpenTracking(),
                        ),
                      ),
                      SizedBox(
                        width: cardWidth,
                        child: _QuickActionCard(
                          icon: Icons.timer_outlined,
                          title: 'Pad Reminder',
                          subtitle: 'Custom timer alerts',
                          badgeText: remindersController
                                  .settings.padReminderEnabled
                              ? 'Active'
                              : 'Open',
                          badgeBg: AppColors.lavenderSoft,
                          accentColor: AppColors.lavenderDeep,
                          onTap: onOpenReminders,
                        ),
                      ),
                      SizedBox(
                        width: cardWidth,
                        child: _QuickActionCard(
                          icon: Icons.menu_book_outlined,
                          title: 'Care Guides',
                          subtitle: 'Hygiene & food tips',
                          badgeText: 'Open',
                          badgeBg: AppColors.sageSoft,
                          accentColor: AppColors.sageAccent,
                          onTap: () => onNavigateToTab(2),
                        ),
                      ),
                      SizedBox(
                        width: cardWidth,
                        child: _QuickActionCard(
                          icon: Icons.edit_note_rounded,
                          title: 'Health Diary',
                          subtitle: 'Private reflections',
                          badgeText: 'Open',
                          badgeBg: AppColors.peachSoft,
                          accentColor: AppColors.peachAccent,
                          onTap: onOpenDiary,
                        ),
                      ),
                    ],
                  );
                },
              ),

              const SizedBox(height: 24),

              // Gentle Self-Care Moment Card (non-medical)
              FleuviCard(
                color: AppColors.cream,
                borderColor: AppColors.creamDeep,
                showShadow: false,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const FleuviIconBadge(
                      icon: Icons.wb_twilight_rounded,
                      backgroundColor: AppColors.pureWhite,
                      iconColor: AppColors.peachAccent,
                      size: 46,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Gentle daily pause',
                            style: textTheme.titleMedium,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Take a slow breath, sip some water when you can, '
                            'and give yourself extra kindness today.',
                            style: textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 14),

              // Privacy & Disclaimer Card
              FleuviCard(
                color: AppColors.blushMist,
                borderColor: AppColors.hairline,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                showShadow: false,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.lock_outline_rounded,
                      size: 18,
                      color: AppColors.blushRose,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        '${AppConstants.privacyNotice}\n${AppConstants.wellnessDisclaimer}',
                        style: textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CircleActionButton extends StatelessWidget {
  const _CircleActionButton({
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
        color: AppColors.pureWhite,
        shape: const CircleBorder(
          side: BorderSide(color: AppColors.hairline),
        ),
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: SizedBox(
            width: 44,
            height: 44,
            child: Icon(
              icon,
              size: 22,
              color: AppColors.plumText,
            ),
          ),
        ),
      ),
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  const _QuickActionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.badgeText,
    required this.badgeBg,
    required this.accentColor,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String badgeText;
  final Color badgeBg;
  final Color accentColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return FleuviCard(
      onTap: onTap,
      padding: const EdgeInsets.all(15),
      borderRadius: 22,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              FleuviIconBadge(
                icon: icon,
                backgroundColor: badgeBg,
                iconColor: accentColor,
                size: 40,
                iconSize: 20,
              ),
              const SizedBox(width: 6),
              Flexible(
                child: FleuviTagPill(
                  label: badgeText,
                  backgroundColor: badgeBg,
                  textColor: accentColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textTheme.titleMedium,
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}
