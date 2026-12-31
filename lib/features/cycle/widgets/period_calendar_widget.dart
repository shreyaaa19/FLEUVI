import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/fleuvi_card.dart';
import '../../../data/models/daily_log_entry.dart';
import '../../../data/models/period_cycle.dart';
import '../cycle_calculator.dart';

/// Soft, interactive monthly period calendar with color-coded highlights and legend.
class PeriodCalendarWidget extends StatelessWidget {
  const PeriodCalendarWidget({
    super.key,
    required this.displayedMonth,
    required this.cycles,
    required this.entries,
    required this.summary,
    required this.selectedDate,
    required this.onPreviousMonth,
    required this.onNextMonth,
    required this.onJumpToToday,
    required this.onSelectDate,
  });

  final DateTime displayedMonth;
  final List<PeriodCycle> cycles;
  final List<DailyLogEntry> entries;
  final CycleSummary summary;
  final DateTime selectedDate;
  final VoidCallback onPreviousMonth;
  final VoidCallback onNextMonth;
  final VoidCallback onJumpToToday;
  final ValueChanged<DateTime> onSelectDate;

  static const List<String> _weekdayLabels = [
    'M',
    'T',
    'W',
    'T',
    'F',
    'S',
    'S',
  ];

  static const List<String> _monthNames = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  Set<String> _buildActualPeriodKeys() {
    final keys = <String>{};
    for (final cycle in cycles) {
      final end = cycle.endDate ?? cycle.startDate;
      var cursor = cycle.startDate;
      while (!cursor.isAfter(end)) {
        keys.add(DailyLogEntry.formatDateKey(cursor));
        cursor = cursor.add(const Duration(days: 1));
      }
    }
    for (final entry in entries) {
      if (entry.flowLevel == FlowLevel.light ||
          entry.flowLevel == FlowLevel.medium ||
          entry.flowLevel == FlowLevel.heavy) {
        keys.add(entry.dateKey);
      }
    }
    return keys;
  }

  Set<String> _buildSymptomKeys() {
    final keys = <String>{};
    for (final entry in entries) {
      if (entry.symptoms.isNotEmpty ||
          entry.painLevel > 0 ||
          entry.moods.isNotEmpty ||
          entry.hasDiaryNote) {
        keys.add(entry.dateKey);
      }
    }
    return keys;
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final today = DailyLogEntry.normalizeDate(DateTime.now());
    final isCurrentMonth =
        displayedMonth.year == today.year && displayedMonth.month == today.month;

    final firstOfMonth = DateTime(displayedMonth.year, displayedMonth.month, 1);
    final daysInMonth =
        DateTime(displayedMonth.year, displayedMonth.month + 1, 0).day;
    final leadingBlanks = firstOfMonth.weekday - 1; // Monday = 1 -> 0 blanks
    final totalCells = ((leadingBlanks + daysInMonth) / 7).ceil() * 7;

    final actualPeriodKeys = _buildActualPeriodKeys();
    final symptomKeys = _buildSymptomKeys();

    return FleuviCard(
      borderRadius: 28,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
      child: Column(
        children: [
          // Month Header + Navigation arrows
          Row(
            children: [
              _MonthNavButton(
                icon: Icons.chevron_left_rounded,
                tooltip: 'Previous month',
                onTap: onPreviousMonth,
              ),
              Expanded(
                child: Column(
                  children: [
                    Text(
                      '${_monthNames[displayedMonth.month - 1]} ${displayedMonth.year}',
                      style: textTheme.titleLarge,
                      textAlign: TextAlign.center,
                    ),
                    if (!isCurrentMonth)
                      GestureDetector(
                        onTap: onJumpToToday,
                        child: Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: Text(
                            'Back to today',
                            style: textTheme.bodySmall?.copyWith(
                              color: AppColors.blushRose,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              _MonthNavButton(
                icon: Icons.chevron_right_rounded,
                tooltip: 'Next month',
                onTap: onNextMonth,
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Weekday Row
          Row(
            children: _weekdayLabels
                .map(
                  (label) => Expanded(
                    child: Center(
                      child: Text(
                        label,
                        style: textTheme.labelMedium?.copyWith(
                          color: AppColors.plumLight,
                        ),
                      ),
                    ),
                  ),
                )
                .toList(),
          ),

          const SizedBox(height: 8),

          // Calendar Days Grid
          GestureDetector(
            onHorizontalDragEnd: (details) {
              final velocity = details.primaryVelocity ?? 0;
              if (velocity < -200) onNextMonth();
              if (velocity > 200) onPreviousMonth();
            },
            child: GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: totalCells,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                mainAxisSpacing: 6,
                crossAxisSpacing: 4,
                childAspectRatio: 0.92,
              ),
              itemBuilder: (context, index) {
                final dayNumber = index - leadingBlanks + 1;
                if (dayNumber < 1 || dayNumber > daysInMonth) {
                  return const SizedBox.shrink();
                }

                final date = DateTime(
                  displayedMonth.year,
                  displayedMonth.month,
                  dayNumber,
                );
                final key = DailyLogEntry.formatDateKey(date);
                final isToday = date == today;
                final isSelected =
                    DailyLogEntry.normalizeDate(selectedDate) == date;
                final isActualPeriod = actualPeriodKeys.contains(key);
                final isEstPeriod =
                    !isActualPeriod && summary.isEstimatedPeriodDay(date);
                final isEstOvulation = !isActualPeriod &&
                    !isEstPeriod &&
                    summary.isEstimatedOvulationDay(date);
                final isEstFertile = !isActualPeriod &&
                    !isEstPeriod &&
                    !isEstOvulation &&
                    summary.isEstimatedFertileDay(date);
                final hasSymptomLog = symptomKeys.contains(key);

                return _CalendarDayCell(
                  dayNumber: dayNumber,
                  isToday: isToday,
                  isSelected: isSelected,
                  isActualPeriod: isActualPeriod,
                  isEstPeriod: isEstPeriod,
                  isEstOvulation: isEstOvulation,
                  isEstFertile: isEstFertile,
                  hasSymptomLog: hasSymptomLog,
                  onTap: () => onSelectDate(date),
                );
              },
            ),
          ),

          const SizedBox(height: 16),
          const Divider(),
          const SizedBox(height: 12),

          // Soft pastel Calendar Legend
          const Wrap(
            spacing: 14,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: [
              _LegendItem(
                color: AppColors.blushRose,
                label: 'Actual period',
              ),
              _LegendItem(
                color: AppColors.blushSoft,
                borderColor: AppColors.blushRose,
                dashed: true,
                label: 'Est. period',
              ),
              _LegendItem(
                color: AppColors.lavenderDeep,
                isDot: true,
                label: 'Logged symptoms',
              ),
              _LegendItem(
                color: Color(0xFFDFF1E6),
                borderColor: AppColors.sageAccent,
                label: 'Est. fertile',
              ),
              _LegendItem(
                color: AppColors.lavenderSoft,
                borderColor: AppColors.lavenderDeep,
                label: 'Est. ovulation',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MonthNavButton extends StatelessWidget {
  const _MonthNavButton({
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
        color: AppColors.blushMist,
        shape: const CircleBorder(
          side: BorderSide(color: AppColors.hairline),
        ),
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: SizedBox(
            width: 38,
            height: 38,
            child: Icon(icon, color: AppColors.plumText, size: 22),
          ),
        ),
      ),
    );
  }
}

class _CalendarDayCell extends StatelessWidget {
  const _CalendarDayCell({
    required this.dayNumber,
    required this.isToday,
    required this.isSelected,
    required this.isActualPeriod,
    required this.isEstPeriod,
    required this.isEstOvulation,
    required this.isEstFertile,
    required this.hasSymptomLog,
    required this.onTap,
  });

  final int dayNumber;
  final bool isToday;
  final bool isSelected;
  final bool isActualPeriod;
  final bool isEstPeriod;
  final bool isEstOvulation;
  final bool isEstFertile;
  final bool hasSymptomLog;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    Color bgColor = Colors.transparent;
    Color textColor = AppColors.plumText;
    Color? borderColor;

    if (isActualPeriod) {
      bgColor = AppColors.blushRose;
      textColor = AppColors.pureWhite;
    } else if (isEstPeriod) {
      bgColor = AppColors.blushSoft;
      textColor = AppColors.blushRose;
      borderColor = AppColors.blushRose;
    } else if (isEstOvulation) {
      bgColor = AppColors.lavenderSoft;
      textColor = AppColors.lavenderDeep;
      borderColor = AppColors.lavenderDeep;
    } else if (isEstFertile) {
      bgColor = const Color(0xFFDFF1E6);
      textColor = AppColors.sageAccent;
    }

    if (isSelected) {
      borderColor = AppColors.plumText;
    } else if (isToday && borderColor == null) {
      borderColor = AppColors.blushPink;
    }

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 38,
            height: 40,
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(14),
              border: borderColor != null && !isEstPeriod
                  ? Border.all(
                      color: borderColor,
                      width: isSelected ? 1.8 : 1.3,
                    )
                  : null,
            ),
            child: isEstPeriod
                ? CustomPaint(
                    painter: _DashedRoundedRectPainter(
                      color: isSelected
                          ? AppColors.plumText
                          : AppColors.blushRose.withValues(alpha: 0.75),
                      radius: 14,
                    ),
                  )
                : null,
          ),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '$dayNumber',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontSize: 13.5,
                      fontWeight: isToday || isActualPeriod || isSelected
                          ? FontWeight.w800
                          : FontWeight.w600,
                      color: textColor,
                      height: 1.0,
                    ),
              ),
              const SizedBox(height: 3),
              SizedBox(
                height: 5,
                child: hasSymptomLog
                    ? Container(
                        width: 5,
                        height: 5,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isActualPeriod
                              ? AppColors.pureWhite
                              : AppColors.lavenderDeep,
                        ),
                      )
                    : null,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DashedRoundedRectPainter extends CustomPainter {
  const _DashedRoundedRectPainter({
    required this.color,
    required this.radius,
  });

  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.3
      ..style = PaintingStyle.stroke;

    final rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius),
    );
    final path = Path()..addRRect(rrect);

    for (final metric in path.computeMetrics()) {
      double distance = 0;
      const double dash = 4;
      const double gap = 3;
      while (distance < metric.length) {
        final next = (distance + dash).clamp(0.0, metric.length);
        canvas.drawPath(metric.extractPath(distance, next), paint);
        distance += dash + gap;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedRoundedRectPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.radius != radius;
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({
    required this.color,
    required this.label,
    this.borderColor,
    this.dashed = false,
    this.isDot = false,
  });

  final Color color;
  final String label;
  final Color? borderColor;
  final bool dashed;
  final bool isDot;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (isDot)
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          )
        else if (dashed)
          SizedBox(
            width: 14,
            height: 14,
            child: CustomPaint(
              painter: _DashedRoundedRectPainter(
                color: borderColor ?? color,
                radius: 5,
              ),
              child: Container(
                margin: const EdgeInsets.all(1.5),
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
          )
        else
          Container(
            width: 14,
            height: 14,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(5),
              border: borderColor != null
                  ? Border.all(color: borderColor!, width: 1.2)
                  : null,
            ),
          ),
        const SizedBox(width: 6),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 11.5),
        ),
      ],
    );
  }
}
