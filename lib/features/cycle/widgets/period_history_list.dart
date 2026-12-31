import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/fleuvi_card.dart';
import '../../../core/widgets/fleuvi_icon_badge.dart';
import '../../../core/widgets/fleuvi_tag_pill.dart';
import '../../../data/models/period_cycle.dart';
import '../cycle_calculator.dart';

/// Displays previous recorded menstrual period cycles with Edit and Delete.
class PeriodHistoryList extends StatelessWidget {
  const PeriodHistoryList({
    super.key,
    required this.cycles,
    required this.onEdit,
    required this.onDelete,
  });

  final List<PeriodCycle> cycles;
  final ValueChanged<PeriodCycle> onEdit;
  final ValueChanged<PeriodCycle> onDelete;

  Future<void> _confirmDelete(BuildContext context, PeriodCycle cycle) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.softWhite,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Delete period record?'),
        content: Text(
          'Remove ${PeriodCycle.formatRange(cycle)} from your cycle history?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppColors.blushRose),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      onDelete(cycle);
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    if (cycles.isEmpty) {
      return FleuviCard(
        padding: const EdgeInsets.all(18),
        showShadow: false,
        color: AppColors.blushMist,
        child: Row(
          children: [
            const FleuviIconBadge(
              icon: Icons.water_drop_outlined,
              backgroundColor: AppColors.pureWhite,
              iconColor: AppColors.blushRose,
              size: 44,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('No period history yet', style: textTheme.titleSmall),
                  const SizedBox(height: 2),
                  Text(
                    'Tap "Log Period" to record your start and end dates.',
                    style: textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      children: List.generate(cycles.length, (index) {
        final cycle = cycles[index];
        final duration = cycle.durationDays;
        final cycleLength = CycleCalculator.cycleLengthFor(cycles, index);

        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: FleuviCard(
            onTap: () => onEdit(cycle),
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const FleuviIconBadge(
                      icon: Icons.water_drop_rounded,
                      backgroundColor: AppColors.blushSoft,
                      iconColor: AppColors.blushRose,
                      size: 38,
                      iconSize: 19,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            PeriodCycle.formatRange(cycle),
                            style: textTheme.titleSmall,
                          ),
                          const SizedBox(height: 4),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: [
                              FleuviTagPill(
                                label: duration != null
                                    ? '$duration ${duration == 1 ? "day" : "days"}'
                                    : 'Ongoing',
                                backgroundColor: AppColors.blushSoft,
                                textColor: AppColors.blushRose,
                              ),
                              if (cycleLength != null)
                                FleuviTagPill(
                                  label: '$cycleLength-day cycle',
                                  backgroundColor: AppColors.lavenderSoft,
                                  textColor: AppColors.lavenderDeep,
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => onEdit(cycle),
                      tooltip: 'Edit period',
                      visualDensity: VisualDensity.compact,
                      icon: const Icon(
                        Icons.edit_outlined,
                        size: 19,
                        color: AppColors.lavenderDeep,
                      ),
                    ),
                    IconButton(
                      onPressed: () => _confirmDelete(context, cycle),
                      tooltip: 'Delete period',
                      visualDensity: VisualDensity.compact,
                      icon: const Icon(
                        Icons.delete_outline_rounded,
                        size: 19,
                        color: AppColors.blushRose,
                      ),
                    ),
                  ],
                ),
                if (cycle.note != null && cycle.note!.trim().isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    cycle.note!.trim(),
                    style: textTheme.bodySmall,
                  ),
                ],
              ],
            ),
          ),
        );
      }),
    );
  }
}
