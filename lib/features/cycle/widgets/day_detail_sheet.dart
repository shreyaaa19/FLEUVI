import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/fleuvi_button.dart';
import '../../../core/widgets/fleuvi_tag_pill.dart';
import '../../../data/models/daily_log_entry.dart';
import '../../../data/models/period_cycle.dart';
import '../cycle_calculator.dart';

/// Opens when tapping any date on the Period Calendar.
/// Shows real status/logs for that date and actions to log/edit period or symptoms.
Future<void> showDayDetailSheet(
  BuildContext context, {
  required DateTime date,
  required PeriodCycle? matchingCycle,
  required DailyLogEntry? dailyLog,
  required CycleSummary summary,
  required VoidCallback onLogOrEditPeriod,
  required VoidCallback onLogOrEditDaily,
}) {
  final today = DailyLogEntry.normalizeDate(DateTime.now());
  final normalized = DailyLogEntry.normalizeDate(date);
  final isFuture = normalized.isAfter(today);
  final isActualPeriod = matchingCycle != null ||
      dailyLog?.flowLevel == FlowLevel.light ||
      dailyLog?.flowLevel == FlowLevel.medium ||
      dailyLog?.flowLevel == FlowLevel.heavy;

  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    backgroundColor: AppColors.softWhite,
    builder: (sheetContext) {
      final textTheme = Theme.of(sheetContext).textTheme;

      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 6, 22, 26),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                DailyLogEntry.formatReadableDate(normalized),
                style: textTheme.headlineSmall,
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (isActualPeriod)
                    const FleuviTagPill(
                      label: 'Logged period day',
                      icon: Icons.water_drop_rounded,
                      backgroundColor: AppColors.blushSoft,
                      textColor: AppColors.blushRose,
                    ),
                  if (!isActualPeriod && summary.isEstimatedPeriodDay(normalized))
                    const FleuviTagPill(
                      label: 'Estimated period day',
                      icon: Icons.water_drop_outlined,
                      backgroundColor: AppColors.blushMist,
                      textColor: AppColors.blushRose,
                    ),
                  if (summary.isEstimatedOvulationDay(normalized))
                    const FleuviTagPill(
                      label: 'Estimated ovulation day',
                      icon: Icons.brightness_5_outlined,
                      backgroundColor: AppColors.lavenderSoft,
                      textColor: AppColors.lavenderDeep,
                    )
                  else if (summary.isEstimatedFertileDay(normalized))
                    const FleuviTagPill(
                      label: 'Estimated fertile window',
                      icon: Icons.eco_outlined,
                      backgroundColor: Color(0xFFDFF1E6),
                      textColor: AppColors.sageAccent,
                    ),
                  if (!isActualPeriod &&
                      !summary.isEstimatedPeriodDay(normalized) &&
                      !summary.isEstimatedOvulationDay(normalized) &&
                      !summary.isEstimatedFertileDay(normalized) &&
                      dailyLog == null)
                    const FleuviTagPill(
                      label: 'No records for this day',
                      backgroundColor: AppColors.cream,
                      textColor: AppColors.plumMuted,
                    ),
                ],
              ),
              if (matchingCycle != null) ...[
                const SizedBox(height: 12),
                Text(
                  'Period record: ${PeriodCycle.formatRange(matchingCycle)}',
                  style: textTheme.bodySmall,
                ),
              ],
              if (dailyLog != null) ...[
                const SizedBox(height: 12),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    if (dailyLog.flowLevel != null)
                      FleuviTagPill(
                        label: dailyLog.flowLevel!.label,
                        backgroundColor: dailyLog.flowLevel!.bgColor,
                        textColor: dailyLog.flowLevel!.accentColor,
                      ),
                    if (dailyLog.painLevel > 0)
                      FleuviTagPill(
                        label: 'Pain ${dailyLog.painLevel}/10',
                        backgroundColor: AppColors.peachSoft,
                        textColor: AppColors.peachAccent,
                      ),
                    ...dailyLog.moods.map(
                      (m) => FleuviTagPill(
                        label: m.label,
                        backgroundColor: m.bgColor,
                        textColor: m.accentColor,
                      ),
                    ),
                    ...dailyLog.symptoms.map(
                      (s) => FleuviTagPill(
                        label: s.label,
                        backgroundColor: AppColors.lavenderSoft,
                        textColor: AppColors.lavenderDeep,
                      ),
                    ),
                  ],
                ),
                if (dailyLog.hasDiaryNote) ...[
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.cream,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      dailyLog.diaryNote!.trim(),
                      style: textTheme.bodySmall?.copyWith(
                        color: AppColors.plumText,
                      ),
                    ),
                  ),
                ],
              ],
              const SizedBox(height: 20),
              if (isFuture)
                Text(
                  'Future dates show estimates only — you can log real data '
                  'once this day arrives.',
                  style: textTheme.bodySmall,
                )
              else
                Column(
                  children: [
                    FleuviButton(
                      label: matchingCycle != null
                          ? 'Edit Period Dates'
                          : 'Log Period Starting Here',
                      icon: Icons.water_drop_outlined,
                      expand: true,
                      onPressed: () {
                        Navigator.of(sheetContext).pop();
                        onLogOrEditPeriod();
                      },
                    ),
                    const SizedBox(height: 10),
                    FleuviButton(
                      label: dailyLog != null
                          ? 'Edit Daily Check-In'
                          : 'Log Symptoms & Mood',
                      variant: FleuviButtonVariant.secondary,
                      icon: Icons.edit_note_rounded,
                      expand: true,
                      onPressed: () {
                        Navigator.of(sheetContext).pop();
                        onLogOrEditDaily();
                      },
                    ),
                  ],
                ),
            ],
          ),
        ),
      );
    },
  );
}
