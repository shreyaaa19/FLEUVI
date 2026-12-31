import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/fleuvi_button.dart';
import '../../core/widgets/fleuvi_card.dart';
import '../../core/widgets/fleuvi_icon_badge.dart';
import '../../core/widgets/fleuvi_tag_pill.dart';
import '../../data/models/menstrual_product.dart';
import '../../data/models/reminder_settings.dart';
import '../cycle/cycle_calculator.dart';
import 'reminders_controller.dart';

/// Complete Phase 5 Reminders & Personalized Period-Care Center.
class RemindersScreen extends StatelessWidget {
  const RemindersScreen({
    super.key,
    required this.controller,
    required this.cycleSummary,
  });

  final RemindersController controller;
  final CycleSummary cycleSummary;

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
    return MaterialLocalizations.of(context).formatTimeOfDay(time);
  }

  String _formatDateTime(BuildContext context, DateTime dateTime) {
    final localizations = MaterialLocalizations.of(context);
    final tod = TimeOfDay(hour: dateTime.hour, minute: dateTime.minute);
    final now = DateTime.now();
    final sameDay = dateTime.year == now.year &&
        dateTime.month == now.month &&
        dateTime.day == now.day;
    final tomorrow = now.add(const Duration(days: 1));
    final isTomorrow = dateTime.year == tomorrow.year &&
        dateTime.month == tomorrow.month &&
        dateTime.day == tomorrow.day;

    if (sameDay) return 'Today at ${localizations.formatTimeOfDay(tod)}';
    if (isTomorrow) return 'Tomorrow at ${localizations.formatTimeOfDay(tod)}';
    return '${dateTime.day}/${dateTime.month} at ${localizations.formatTimeOfDay(tod)}';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: AppColors.backgroundGradient,
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: ListenableBuilder(
            listenable: controller,
            builder: (context, _) {
              final textTheme = Theme.of(context).textTheme;
              final settings = controller.settings;
              final report = controller.lastReport;
              final scheduledCount = report?.scheduledCount ?? 0;

              return Column(
                children: [
                  // Top header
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
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Reminders & Care',
                                style: textTheme.headlineSmall,
                              ),
                              Text(
                                'Offline alerts • Discreet & customizable',
                                style: textTheme.bodySmall?.copyWith(
                                  color: AppColors.plumLight,
                                ),
                              ),
                            ],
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
                              // Honest Live Notification Status Banner
                              _StatusBannerCard(
                                permissionGranted: controller.permissionGranted,
                                anyEnabled: settings.anyReminderEnabled,
                                scheduledCount: scheduledCount,
                                isSyncing: controller.isSyncing,
                                notes: report?.notes ?? const [],
                                onRequestPermission:
                                    controller.requestPermissionAndSync,
                              ),

                              const SizedBox(height: 22),

                              // 1. Period Notifications
                              Text(
                                'Period notifications',
                                style: textTheme.titleLarge,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                cycleSummary.hasEstimatedPeriod
                                    ? 'Current est. window: ${cycleSummary.estimatedNextPeriodWindow!.formatShort()} (estimate only).'
                                    : 'Log a period in Cycle to unlock estimated period alerts.',
                                style: textTheme.bodySmall,
                              ),
                              const SizedBox(height: 12),
                              FleuviCard(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _ToggleRow(
                                      icon: Icons.notifications_active_outlined,
                                      iconBg: AppColors.blushSoft,
                                      iconColor: AppColors.blushRose,
                                      title: 'Before estimated period',
                                      subtitle:
                                          'Heads-up before your estimated date',
                                      value: settings.periodBeforeEnabled,
                                      onChanged: (v) => controller.applySettings(
                                        settings.copyWith(
                                          periodBeforeEnabled: v,
                                        ),
                                      ),
                                    ),
                                    if (settings.periodBeforeEnabled) ...[
                                      const SizedBox(height: 10),
                                      Wrap(
                                        spacing: 8,
                                        runSpacing: 8,
                                        children: [1, 2, 3, 5].map((days) {
                                          final selected =
                                              settings.periodDaysBefore == days;
                                          return ChoiceChip(
                                            label: Text(
                                              '$days ${days == 1 ? "day" : "days"} before',
                                            ),
                                            selected: selected,
                                            showCheckmark: false,
                                            selectedColor: AppColors.blushSoft,
                                            backgroundColor:
                                                AppColors.softWhite,
                                            side: BorderSide(
                                              color: selected
                                                  ? AppColors.blushRose
                                                  : AppColors.hairline,
                                            ),
                                            labelStyle: textTheme.labelMedium
                                                ?.copyWith(
                                              color: selected
                                                  ? AppColors.blushRose
                                                  : AppColors.plumMuted,
                                            ),
                                            onSelected: (_) =>
                                                controller.applySettings(
                                              settings.copyWith(
                                                periodDaysBefore: days,
                                              ),
                                            ),
                                          );
                                        }).toList(),
                                      ),
                                    ],
                                    const Padding(
                                      padding:
                                          EdgeInsets.symmetric(vertical: 12),
                                      child: Divider(),
                                    ),
                                    _ToggleRow(
                                      icon: Icons.event_available_outlined,
                                      iconBg: AppColors.lavenderSoft,
                                      iconColor: AppColors.lavenderDeep,
                                      title: 'On estimated period date',
                                      subtitle:
                                          'Gentle reminder on the estimated day',
                                      value: settings.periodOnDayEnabled,
                                      onChanged: (v) => controller.applySettings(
                                        settings.copyWith(
                                          periodOnDayEnabled: v,
                                        ),
                                      ),
                                    ),
                                    if (settings.periodBeforeEnabled ||
                                        settings.periodOnDayEnabled) ...[
                                      const SizedBox(height: 10),
                                      _TimeRow(
                                        label: 'Period alert time',
                                        timeText: _formatTime(
                                          context,
                                          settings.periodAlertTime,
                                        ),
                                        onTap: () => _pickTime(
                                          context,
                                          initialTime: settings.periodAlertTime,
                                          onPicked: (picked) =>
                                              controller.applySettings(
                                            settings.copyWith(
                                              periodAlertHour: picked.hour,
                                              periodAlertMinute: picked.minute,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),

                              const SizedBox(height: 24),

                              // 2. Menstrual Product Selection
                              Text(
                                'Menstrual products',
                                style: textTheme.titleLarge,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Select all products you are using for tailored reminders & hygiene tips.',
                                style: textTheme.bodySmall,
                              ),
                              const SizedBox(height: 12),
                              FleuviCard(
                                padding: const EdgeInsets.all(16),
                                child: Wrap(
                                  spacing: 8,
                                  runSpacing: 10,
                                  children: MenstrualProduct.values.map((p) {
                                    final selected =
                                        settings.selectedProducts.contains(p);
                                    return InkWell(
                                      onTap: () => controller.toggleProduct(p),
                                      borderRadius: BorderRadius.circular(999),
                                      child: AnimatedContainer(
                                        duration:
                                            const Duration(milliseconds: 160),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 9,
                                        ),
                                        decoration: BoxDecoration(
                                          color: selected
                                              ? p.bgColor
                                              : AppColors.softWhite,
                                          borderRadius:
                                              BorderRadius.circular(999),
                                          border: Border.all(
                                            color: selected
                                                ? p.accentColor
                                                : AppColors.hairline,
                                            width: selected ? 1.4 : 1,
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(
                                              p.icon,
                                              size: 16,
                                              color: selected
                                                  ? p.accentColor
                                                  : AppColors.plumLight,
                                            ),
                                            const SizedBox(width: 6),
                                            Text(
                                              p.label,
                                              style: textTheme.labelMedium
                                                  ?.copyWith(
                                                color: selected
                                                    ? p.accentColor
                                                    : AppColors.plumText,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  }).toList(),
                                ),
                              ),

                              // 3. Sanitary Pad Reminders (when selected)
                              if (settings.hasSanitaryPads) ...[
                                const SizedBox(height: 20),
                                _SanitaryPadCard(
                                  settings: settings,
                                  nextCheckText: settings.nextPadCheckAt != null
                                      ? _formatDateTime(
                                          context,
                                          settings.nextPadCheckAt!,
                                        )
                                      : null,
                                  onSelectPace: controller.setPadFlowPace,
                                  onSelectInterval: (hours) =>
                                      controller.applySettings(
                                    settings.copyWith(padIntervalHours: hours),
                                    requestPermissionIfEnabling: false,
                                  ),
                                  onStart: controller.startOrResetPadTimer,
                                  onChanged: controller.markPadChanged,
                                  onSnooze: () => controller.snoozePadReminder(),
                                  onSkip: controller.skipPadReminder,
                                  onStop: controller.stopPadReminder,
                                ),
                              ],

                              // 4. Other Product Safety & Reminders
                              if (settings.otherSelectedProducts.isNotEmpty) ...[
                                const SizedBox(height: 18),
                                FleuviCard(
                                  padding: const EdgeInsets.all(16),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Other product safety & reminders',
                                        style: textTheme.titleMedium,
                                      ),
                                      const SizedBox(height: 10),
                                      ...settings.otherSelectedProducts.map(
                                        (p) => Padding(
                                          padding: const EdgeInsets.only(
                                            bottom: 10,
                                          ),
                                          child: Container(
                                            width: double.infinity,
                                            padding: const EdgeInsets.all(12),
                                            decoration: BoxDecoration(
                                              color: p.bgColor
                                                  .withValues(alpha: 0.7),
                                              borderRadius:
                                                  BorderRadius.circular(16),
                                            ),
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  p.guidanceTitle,
                                                  style: textTheme.titleSmall
                                                      ?.copyWith(
                                                    color: p.accentColor,
                                                  ),
                                                ),
                                                const SizedBox(height: 3),
                                                Text(
                                                  p.guidanceBody,
                                                  style: textTheme.bodySmall
                                                      ?.copyWith(
                                                    color: AppColors.plumText,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                      _ToggleRow(
                                        icon: Icons.timer_outlined,
                                        iconBg: AppColors.skySoft,
                                        iconColor: AppColors.skyAccent,
                                        title: 'Product check reminder',
                                        subtitle: settings
                                                    .otherProductReminderEnabled &&
                                                settings.nextOtherProductCheckAt !=
                                                    null
                                            ? 'Next: ${_formatDateTime(context, settings.nextOtherProductCheckAt!)}'
                                            : 'Every ${settings.otherProductIntervalHours} hours',
                                        value:
                                            settings.otherProductReminderEnabled,
                                        onChanged: (v) {
                                          if (v) {
                                            controller
                                                .startOrResetOtherProductTimer();
                                          } else {
                                            controller
                                                .stopOtherProductReminder();
                                          }
                                        },
                                      ),
                                      const SizedBox(height: 8),
                                      Wrap(
                                        spacing: 8,
                                        runSpacing: 8,
                                        children: [4, 6, 8, 10, 12].map((h) {
                                          final selected =
                                              settings.otherProductIntervalHours ==
                                                  h;
                                          return ChoiceChip(
                                            label: Text('Every ${h}h'),
                                            selected: selected,
                                            showCheckmark: false,
                                            selectedColor: AppColors.skySoft,
                                            backgroundColor:
                                                AppColors.softWhite,
                                            onSelected: (_) =>
                                                controller.applySettings(
                                              settings.copyWith(
                                                otherProductIntervalHours: h,
                                              ),
                                              requestPermissionIfEnabling:
                                                  false,
                                            ),
                                          );
                                        }).toList(),
                                      ),
                                    ],
                                  ),
                                ),
                              ],

                              const SizedBox(height: 24),

                              // 5. Daily Care Reminders
                              Text(
                                'Daily care reminders',
                                style: textTheme.titleLarge,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Turn on only the gentle habits that support you.',
                                style: textTheme.bodySmall,
                              ),
                              const SizedBox(height: 12),
                              FleuviCard(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  children: [
                                    _DailyReminderItem(
                                      icon: Icons.water_drop_outlined,
                                      iconBg: AppColors.skySoft,
                                      iconColor: AppColors.skyAccent,
                                      title: 'Water reminder',
                                      subtitle: 'Gentle hydration check-in',
                                      enabled: settings.waterReminderEnabled,
                                      timeText: _formatTime(
                                        context,
                                        settings.waterTime,
                                      ),
                                      onToggle: (v) => controller.applySettings(
                                        settings.copyWith(
                                          waterReminderEnabled: v,
                                        ),
                                      ),
                                      onPickTime: () => _pickTime(
                                        context,
                                        initialTime: settings.waterTime,
                                        onPicked: (t) =>
                                            controller.applySettings(
                                          settings.copyWith(
                                            waterReminderHour: t.hour,
                                            waterReminderMinute: t.minute,
                                          ),
                                        ),
                                      ),
                                    ),
                                    const Divider(height: 22),
                                    _DailyReminderItem(
                                      icon: Icons.wb_sunny_outlined,
                                      iconBg: AppColors.cream,
                                      iconColor: AppColors.peachAccent,
                                      title: 'Morning hygiene',
                                      subtitle: 'Freshen up & morning comfort',
                                      enabled: settings.morningHygieneEnabled,
                                      timeText: _formatTime(
                                        context,
                                        settings.morningHygieneTime,
                                      ),
                                      onToggle: (v) => controller.applySettings(
                                        settings.copyWith(
                                          morningHygieneEnabled: v,
                                        ),
                                      ),
                                      onPickTime: () => _pickTime(
                                        context,
                                        initialTime:
                                            settings.morningHygieneTime,
                                        onPicked: (t) =>
                                            controller.applySettings(
                                          settings.copyWith(
                                            morningHygieneHour: t.hour,
                                            morningHygieneMinute: t.minute,
                                          ),
                                        ),
                                      ),
                                    ),
                                    const Divider(height: 22),
                                    _DailyReminderItem(
                                      icon: Icons.restaurant_outlined,
                                      iconBg: AppColors.sageSoft,
                                      iconColor: AppColors.sageAccent,
                                      title: 'Meal reminder',
                                      subtitle: 'Pause for nourishment',
                                      enabled: settings.mealReminderEnabled,
                                      timeText: _formatTime(
                                        context,
                                        settings.mealTime,
                                      ),
                                      onToggle: (v) => controller.applySettings(
                                        settings.copyWith(
                                          mealReminderEnabled: v,
                                        ),
                                      ),
                                      onPickTime: () => _pickTime(
                                        context,
                                        initialTime: settings.mealTime,
                                        onPicked: (t) =>
                                            controller.applySettings(
                                          settings.copyWith(
                                            mealReminderHour: t.hour,
                                            mealReminderMinute: t.minute,
                                          ),
                                        ),
                                      ),
                                    ),
                                    const Divider(height: 22),
                                    _DailyReminderItem(
                                      icon: Icons.clean_hands_outlined,
                                      iconBg: AppColors.blushSoft,
                                      iconColor: AppColors.blushRose,
                                      title: 'Night-time hygiene',
                                      subtitle: 'Evening comfort before bed',
                                      enabled: settings.nightHygieneEnabled,
                                      timeText: _formatTime(
                                        context,
                                        settings.nightHygieneTime,
                                      ),
                                      onToggle: (v) => controller.applySettings(
                                        settings.copyWith(
                                          nightHygieneEnabled: v,
                                        ),
                                      ),
                                      onPickTime: () => _pickTime(
                                        context,
                                        initialTime: settings.nightHygieneTime,
                                        onPicked: (t) =>
                                            controller.applySettings(
                                          settings.copyWith(
                                            nightHygieneHour: t.hour,
                                            nightHygieneMinute: t.minute,
                                          ),
                                        ),
                                      ),
                                    ),
                                    const Divider(height: 22),
                                    _DailyReminderItem(
                                      icon: Icons.bedtime_outlined,
                                      iconBg: AppColors.lavenderSoft,
                                      iconColor: AppColors.lavenderDeep,
                                      title: 'Sleep reminder',
                                      subtitle: 'Gentle wind-down for rest',
                                      enabled: settings.sleepReminderEnabled,
                                      timeText: _formatTime(
                                        context,
                                        settings.sleepTime,
                                      ),
                                      onToggle: (v) => controller.applySettings(
                                        settings.copyWith(
                                          sleepReminderEnabled: v,
                                        ),
                                      ),
                                      onPickTime: () => _pickTime(
                                        context,
                                        initialTime: settings.sleepTime,
                                        onPicked: (t) =>
                                            controller.applySettings(
                                          settings.copyWith(
                                            sleepReminderHour: t.hour,
                                            sleepReminderMinute: t.minute,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              const SizedBox(height: 24),

                              // 6. Smart Settings (Quiet Hours, Discreet, Snooze)
                              Text(
                                'Smart settings',
                                style: textTheme.titleLarge,
                              ),
                              const SizedBox(height: 12),
                              FleuviCard(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _ToggleRow(
                                      icon: Icons.do_not_disturb_on_outlined,
                                      iconBg: AppColors.lavenderSoft,
                                      iconColor: AppColors.lavenderDeep,
                                      title: 'Quiet hours',
                                      subtitle:
                                          'Shift check reminders past sleep time',
                                      value: settings.quietHoursEnabled,
                                      onChanged: (v) => controller.applySettings(
                                        settings.copyWith(
                                          quietHoursEnabled: v,
                                        ),
                                        requestPermissionIfEnabling: false,
                                      ),
                                    ),
                                    if (settings.quietHoursEnabled) ...[
                                      const SizedBox(height: 10),
                                      Row(
                                        children: [
                                          Expanded(
                                            child: _TimeRow(
                                              label: 'From',
                                              timeText: _formatTime(
                                                context,
                                                settings.quietStartTime,
                                              ),
                                              onTap: () => _pickTime(
                                                context,
                                                initialTime:
                                                    settings.quietStartTime,
                                                onPicked: (t) =>
                                                    controller.applySettings(
                                                  settings.copyWith(
                                                    quietStartHour: t.hour,
                                                    quietStartMinute: t.minute,
                                                  ),
                                                  requestPermissionIfEnabling:
                                                      false,
                                                ),
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: _TimeRow(
                                              label: 'Until',
                                              timeText: _formatTime(
                                                context,
                                                settings.quietEndTime,
                                              ),
                                              onTap: () => _pickTime(
                                                context,
                                                initialTime:
                                                    settings.quietEndTime,
                                                onPicked: (t) =>
                                                    controller.applySettings(
                                                  settings.copyWith(
                                                    quietEndHour: t.hour,
                                                    quietEndMinute: t.minute,
                                                  ),
                                                  requestPermissionIfEnabling:
                                                      false,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                    const Divider(height: 22),
                                    _ToggleRow(
                                      icon: Icons.visibility_off_outlined,
                                      iconBg: AppColors.blushSoft,
                                      iconColor: AppColors.blushRose,
                                      title: 'Discreet wording',
                                      subtitle:
                                          'Hide period details on lock screen',
                                      value: settings.discreetMode,
                                      onChanged: (v) => controller.applySettings(
                                        settings.copyWith(discreetMode: v),
                                        requestPermissionIfEnabling: false,
                                      ),
                                    ),
                                    const Divider(height: 22),
                                    Text(
                                      'Snooze length',
                                      style: textTheme.titleSmall,
                                    ),
                                    const SizedBox(height: 8),
                                    Wrap(
                                      spacing: 8,
                                      children: [15, 30, 60].map((m) {
                                        final selected =
                                            settings.snoozeMinutes == m;
                                        return ChoiceChip(
                                          label: Text('$m min'),
                                          selected: selected,
                                          showCheckmark: false,
                                          selectedColor: AppColors.blushSoft,
                                          backgroundColor: AppColors.softWhite,
                                          onSelected: (_) =>
                                              controller.applySettings(
                                            settings.copyWith(snoozeMinutes: m),
                                            requestPermissionIfEnabling: false,
                                          ),
                                        );
                                      }).toList(),
                                    ),
                                  ],
                                ),
                              ),

                              const SizedBox(height: 16),

                              // Helpful Android battery tip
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
                                      color: AppColors.peachAccent,
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        'Reminders stay local on your phone and '
                                        'reschedule after restart. On Redmi/Xiaomi '
                                        'phones, if reminders ever arrive late, '
                                        'set Battery Saver to "No restrictions" '
                                        'for FLEUVI in App info.',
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

class _StatusBannerCard extends StatelessWidget {
  const _StatusBannerCard({
    required this.permissionGranted,
    required this.anyEnabled,
    required this.scheduledCount,
    required this.isSyncing,
    required this.notes,
    required this.onRequestPermission,
  });

  final bool permissionGranted;
  final bool anyEnabled;
  final int scheduledCount;
  final bool isSyncing;
  final List<String> notes;
  final VoidCallback onRequestPermission;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final needsPermission = !permissionGranted;

    return FleuviCard(
      gradient: AppColors.heroGradient,
      borderRadius: 24,
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              FleuviIconBadge(
                icon: needsPermission
                    ? Icons.notifications_off_outlined
                    : Icons.notifications_active_rounded,
                backgroundColor: AppColors.pureWhite,
                iconColor: needsPermission
                    ? AppColors.peachAccent
                    : AppColors.sageAccent,
                size: 44,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isSyncing
                          ? 'Updating reminders...'
                          : (needsPermission
                              ? 'Notifications not enabled yet'
                              : (scheduledCount > 0
                                  ? '$scheduledCount ${scheduledCount == 1 ? "reminder" : "reminders"} scheduled'
                                  : (anyEnabled
                                      ? 'Waiting to schedule'
                                      : 'All reminders turned off'))),
                      style: textTheme.titleMedium,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      needsPermission
                          ? (kIsWeb
                              ? 'Browser demo mode: real OS alarms require the Android app. You can still explore all controls below.'
                              : 'FLEUVI never claims an alert is scheduled until Android grants permission.')
                          : 'Saved privately on your phone.',
                      style: textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (needsPermission && !kIsWeb) ...[
            const SizedBox(height: 12),
            FleuviButton(
              label: 'Allow Notifications',
              icon: Icons.notifications_outlined,
              onPressed: onRequestPermission,
            ),
          ],
          if (notes.isNotEmpty) ...[
            const SizedBox(height: 10),
            ...notes.map(
              (note) => Padding(
                padding: const EdgeInsets.only(top: 3),
                child: Text(
                  '• $note',
                  style: textTheme.bodySmall?.copyWith(
                    color: AppColors.plumText.withValues(alpha: 0.8),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SanitaryPadCard extends StatelessWidget {
  const _SanitaryPadCard({
    required this.settings,
    required this.nextCheckText,
    required this.onSelectPace,
    required this.onSelectInterval,
    required this.onStart,
    required this.onChanged,
    required this.onSnooze,
    required this.onSkip,
    required this.onStop,
  });

  final ReminderSettings settings;
  final String? nextCheckText;
  final ValueChanged<PadFlowPace> onSelectPace;
  final ValueChanged<int> onSelectInterval;
  final VoidCallback onStart;
  final VoidCallback onChanged;
  final VoidCallback onSnooze;
  final VoidCallback onSkip;
  final VoidCallback onStop;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final isActive = settings.padReminderEnabled && nextCheckText != null;

    return FleuviCard(
      color: AppColors.blushMist,
      borderColor: AppColors.blushPink.withValues(alpha: 0.6),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const FleuviIconBadge(
                icon: Icons.layers_outlined,
                backgroundColor: AppColors.pureWhite,
                iconColor: AppColors.blushRose,
                size: 42,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Sanitary pad check reminders',
                      style: textTheme.titleMedium,
                    ),
                    Text(
                      isActive
                          ? 'Next check: $nextCheckText'
                          : 'Timer not active right now',
                      style: textTheme.bodySmall?.copyWith(
                        color: isActive
                            ? AppColors.blushRose
                            : AppColors.plumMuted,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text('Your current flow:', style: textTheme.titleSmall),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: PadFlowPace.values.map((pace) {
              final selected = settings.padFlowPace == pace;
              return ChoiceChip(
                label: Text(pace.label),
                selected: selected,
                showCheckmark: false,
                selectedColor: AppColors.blushSoft,
                backgroundColor: AppColors.pureWhite,
                side: BorderSide(
                  color: selected ? AppColors.blushRose : AppColors.hairline,
                ),
                onSelected: (_) => onSelectPace(pace),
              );
            }).toList(),
          ),
          const SizedBox(height: 10),
          Text('Check interval:', style: textTheme.titleSmall),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [2, 3, 4, 5, 6].map((h) {
              final selected = settings.padIntervalHours == h;
              return ChoiceChip(
                label: Text('Every ${h}h'),
                selected: selected,
                showCheckmark: false,
                selectedColor: AppColors.lavenderSoft,
                backgroundColor: AppColors.pureWhite,
                side: BorderSide(
                  color:
                      selected ? AppColors.lavenderDeep : AppColors.hairline,
                ),
                onSelected: (_) => onSelectInterval(h),
              );
            }).toList(),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.pureWhite,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              'Reminder: change your pad sooner if it feels saturated, wet, '
              'or uncomfortable. ${settings.padFlowPace.note}',
              style: textTheme.bodySmall,
            ),
          ),
          const SizedBox(height: 14),
          if (!isActive)
            FleuviButton(
              label: 'Start Pad Check Timer',
              icon: Icons.play_arrow_rounded,
              expand: true,
              onPressed: onStart,
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FleuviButton(
                  label: 'I changed it',
                  icon: Icons.check_rounded,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 11,
                  ),
                  onPressed: onChanged,
                ),
                FleuviButton(
                  label: 'Snooze ${settings.snoozeMinutes}m',
                  variant: FleuviButtonVariant.secondary,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 11,
                  ),
                  onPressed: onSnooze,
                ),
                TextButton(
                  onPressed: onSkip,
                  child: const Text('Skip'),
                ),
                TextButton(
                  onPressed: onStop,
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.blushRose,
                  ),
                  child: const Text('Stop'),
                ),
              ],
            ),
          if (settings.completedTodayCount > 0) ...[
            const SizedBox(height: 8),
            FleuviTagPill(
              label:
                  'Logged ${settings.completedTodayCount} ${settings.completedTodayCount == 1 ? "check" : "checks"} today',
              icon: Icons.check_circle_outline_rounded,
              backgroundColor: AppColors.sageSoft,
              textColor: AppColors.sageAccent,
            ),
          ],
        ],
      ),
    );
  }
}

class _DailyReminderItem extends StatelessWidget {
  const _DailyReminderItem({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.enabled,
    required this.timeText,
    required this.onToggle,
    required this.onPickTime,
  });

  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String title;
  final String subtitle;
  final bool enabled;
  final String timeText;
  final ValueChanged<bool> onToggle;
  final VoidCallback onPickTime;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _ToggleRow(
          icon: icon,
          iconBg: iconBg,
          iconColor: iconColor,
          title: title,
          subtitle: subtitle,
          value: enabled,
          onChanged: onToggle,
        ),
        if (enabled) ...[
          const SizedBox(height: 8),
          _TimeRow(
            label: 'Reminder time',
            timeText: timeText,
            onTap: onPickTime,
          ),
        ],
      ],
    );
  }
}

class _ToggleRow extends StatelessWidget {
  const _ToggleRow({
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
          size: 40,
          iconSize: 20,
        ),
        const SizedBox(width: 12),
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
        const SizedBox(width: 6),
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

class _TimeRow extends StatelessWidget {
  const _TimeRow({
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
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        decoration: BoxDecoration(
          color: AppColors.blushMist,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.hairline),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.schedule_rounded,
              size: 16,
              color: AppColors.blushRose,
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.bodySmall,
              ),
            ),
            Text(
              timeText,
              style: textTheme.labelMedium?.copyWith(
                color: AppColors.blushRose,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
