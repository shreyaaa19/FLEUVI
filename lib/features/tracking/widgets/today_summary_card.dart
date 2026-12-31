import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/fleuvi_button.dart';
import '../../../core/widgets/fleuvi_card.dart';
import '../../../core/widgets/fleuvi_icon_badge.dart';
import '../../../core/widgets/fleuvi_tag_pill.dart';
import '../../../data/models/daily_log_entry.dart';

/// Compact pastel card displayed on the Home dashboard showing today's
/// recorded flow, mood, and symptoms — or an honest empty state if none logged.
class TodaySummaryCard extends StatelessWidget {
  const TodaySummaryCard({
    super.key,
    required this.entry,
    required this.onLogOrEdit,
  });

  final DailyLogEntry? entry;
  final VoidCallback onLogOrEdit;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final current = entry;

    if (current == null) {
      return FleuviCard(
        onTap: onLogOrEdit,
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            const FleuviIconBadge(
              icon: Icons.favorite_outline_rounded,
              backgroundColor: AppColors.blushSoft,
              iconColor: AppColors.blushRose,
              size: 48,
              iconSize: 22,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Today's check-in", style: textTheme.titleMedium),
                  const SizedBox(height: 3),
                  Text(
                    'Nothing recorded for today yet.',
                    style: textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            FleuviButton(
              label: 'Log',
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              onPressed: onLogOrEdit,
            ),
          ],
        ),
      );
    }

    return FleuviCard(
      onTap: onLogOrEdit,
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const FleuviIconBadge(
                icon: Icons.check_circle_outline_rounded,
                backgroundColor: AppColors.sageSoft,
                iconColor: AppColors.sageAccent,
                size: 40,
                iconSize: 20,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Today's check-in", style: textTheme.titleMedium),
                    Text(
                      'Saved privately on your phone',
                      style: textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: onLogOrEdit,
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.blushRose,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(
                  'Edit',
                  style: textTheme.labelMedium?.copyWith(
                    color: AppColors.blushRose,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (current.flowLevel != null)
                FleuviTagPill(
                  label: current.flowLevel!.label,
                  icon: current.flowLevel!.icon,
                  backgroundColor: current.flowLevel!.bgColor,
                  textColor: current.flowLevel!.accentColor,
                ),
              if (current.painLevel > 0)
                FleuviTagPill(
                  label: 'Pain ${current.painLevel}/10',
                  icon: Icons.healing_outlined,
                  backgroundColor: AppColors.peachSoft,
                  textColor: AppColors.peachAccent,
                ),
              ...current.moods.map(
                (mood) => FleuviTagPill(
                  label: mood.label,
                  icon: mood.icon,
                  backgroundColor: mood.bgColor,
                  textColor: mood.accentColor,
                ),
              ),
              ...current.symptoms.take(4).map(
                (symptom) => FleuviTagPill(
                  label: symptom.label,
                  icon: symptom.icon,
                  backgroundColor: AppColors.lavenderSoft,
                  textColor: AppColors.lavenderDeep,
                ),
              ),
              if (current.symptoms.length > 4)
                FleuviTagPill(
                  label: '+${current.symptoms.length - 4} more',
                  backgroundColor: AppColors.lavenderSoft,
                  textColor: AppColors.lavenderDeep,
                ),
            ],
          ),
          if (current.hasDiaryNote) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.cream,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                current.diaryNote!.trim(),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: textTheme.bodySmall?.copyWith(
                  color: AppColors.plumText,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
