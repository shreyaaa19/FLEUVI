import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/fleuvi_button.dart';
import '../../../core/widgets/fleuvi_card.dart';
import '../../../core/widgets/fleuvi_icon_badge.dart';
import '../../../core/widgets/fleuvi_tag_pill.dart';
import '../../../data/models/period_cycle.dart';
import '../cycle_calculator.dart';

/// Displays cycle stats & clearly labeled honest estimates computed from real data.
class CycleOverviewCard extends StatelessWidget {
  const CycleOverviewCard({
    super.key,
    required this.summary,
    required this.onLogPeriod,
    required this.onLogToday,
  });

  final CycleSummary summary;
  final VoidCallback onLogPeriod;
  final VoidCallback onLogToday;

  String _formatShortDate(DateTime date) {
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
    return '${date.day} ${months[date.month - 1]}';
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return FleuviCard(
      gradient: AppColors.heroGradient,
      borderRadius: 28,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const FleuviIconBadge(
                icon: Icons.calendar_month_rounded,
                backgroundColor: AppColors.pureWhite,
                iconColor: AppColors.blushRose,
                size: 46,
                iconSize: 22,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      summary.currentCycleDay != null
                          ? 'Cycle Day ${summary.currentCycleDay}'
                          : 'Your cycle overview',
                      style: textTheme.headlineSmall,
                    ),
                    Text(
                      summary.hasEstimatedPeriod
                          ? 'Est. next period: ${summary.estimatedNextPeriodWindow!.formatShort()}'
                          : 'Log a period to unlock estimates',
                      style: textTheme.bodySmall?.copyWith(
                        color: AppColors.blushRose,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Stats grid (honest values only)
          LayoutBuilder(
            builder: (context, constraints) {
              const spacing = 10.0;
              final tileWidth = (constraints.maxWidth - spacing) / 2;

              return Wrap(
                spacing: spacing,
                runSpacing: spacing,
                children: [
                  SizedBox(
                    width: tileWidth,
                    child: _StatTile(
                      label: 'Last recorded',
                      value: summary.lastRecordedPeriod != null
                          ? PeriodCycle.formatRange(summary.lastRecordedPeriod!)
                          : 'Not logged yet',
                    ),
                  ),
                  SizedBox(
                    width: tileWidth,
                    child: _StatTile(
                      label: 'Est. next period',
                      value: summary.hasEstimatedPeriod
                          ? summary.estimatedNextPeriodWindow!.formatShort()
                          : 'Not enough data',
                      badge: summary.hasEstimatedPeriod ? 'Estimate' : null,
                    ),
                  ),
                  SizedBox(
                    width: tileWidth,
                    child: _StatTile(
                      label: 'Avg. cycle length',
                      value: summary.averageCycleLengthDays != null
                          ? '${summary.averageCycleLengthDays} days'
                          : 'Not set yet',
                      caption: summary.averageCycleLengthDays != null
                          ? (summary.cycleLengthFromHistory
                              ? 'From your logs'
                              : 'From setup')
                          : null,
                    ),
                  ),
                  SizedBox(
                    width: tileWidth,
                    child: _StatTile(
                      label: 'Avg. period length',
                      value: summary.averagePeriodDurationDays != null
                          ? '${summary.averagePeriodDurationDays} days'
                          : 'Not set yet',
                      caption: summary.averagePeriodDurationDays != null
                          ? (summary.periodDurationFromHistory
                              ? 'From your logs'
                              : 'From setup')
                          : null,
                    ),
                  ),
                ],
              );
            },
          ),

          const SizedBox(height: 14),

          // Estimated fertile / ovulation note (only with sufficient real data)
          if (summary.hasEstimatedFertility)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.pureWhite.withValues(alpha: 0.85),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  FleuviTagPill(
                    label:
                        'Est. ovulation: ${_formatShortDate(summary.estimatedOvulationDay!)}',
                    icon: Icons.brightness_5_outlined,
                    backgroundColor: AppColors.lavenderSoft,
                    textColor: AppColors.lavenderDeep,
                  ),
                  FleuviTagPill(
                    label:
                        'Est. fertile: ${summary.estimatedFertileWindow!.formatShort()}',
                    icon: Icons.eco_outlined,
                    backgroundColor: const Color(0xFFDFF1E6),
                    textColor: AppColors.sageAccent,
                  ),
                ],
              ),
            )
          else
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.pureWhite.withValues(alpha: 0.78),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                'Log at least 2 periods to see estimated ovulation and fertile windows.',
                style: textTheme.bodySmall,
              ),
            ),

          if (summary.predictionSourceNote != null) ...[
            const SizedBox(height: 10),
            Text(
              '${summary.predictionSourceNote!} Predictions are estimates only '
              'and can be inaccurate, especially with irregular cycles.',
              style: textTheme.bodySmall?.copyWith(
                fontSize: 11.5,
                color: AppColors.plumMuted,
              ),
            ),
          ],

          const SizedBox(height: 16),

          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              FleuviButton(
                label: 'Log Period',
                icon: Icons.water_drop_outlined,
                onPressed: onLogPeriod,
              ),
              FleuviButton(
                label: 'Log Today',
                variant: FleuviButtonVariant.secondary,
                icon: Icons.add_rounded,
                onPressed: onLogToday,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.label,
    required this.value,
    this.caption,
    this.badge,
  });

  final String label;
  final String value;
  final String? caption;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.pureWhite.withValues(alpha: 0.88),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.pureWhite),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodySmall?.copyWith(
                    fontSize: 11.5,
                    color: AppColors.plumLight,
                  ),
                ),
              ),
              if (badge != null)
                Text(
                  badge!,
                  style: textTheme.bodySmall?.copyWith(
                    fontSize: 10,
                    color: AppColors.blushRose,
                    fontWeight: FontWeight.w800,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            value,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: textTheme.titleSmall,
          ),
          if (caption != null) ...[
            const SizedBox(height: 2),
            Text(
              caption!,
              style: textTheme.bodySmall?.copyWith(
                fontSize: 11,
                color: AppColors.plumMuted,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
