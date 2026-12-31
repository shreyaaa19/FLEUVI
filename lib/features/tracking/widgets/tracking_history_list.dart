import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/fleuvi_card.dart';
import '../../../core/widgets/fleuvi_icon_badge.dart';
import '../../../core/widgets/fleuvi_tag_pill.dart';
import '../../../data/models/daily_log_entry.dart';

/// Displays previous saved tracking records with Edit and Delete actions.
class TrackingHistoryList extends StatelessWidget {
  const TrackingHistoryList({
    super.key,
    required this.entries,
    required this.onEdit,
    required this.onDelete,
  });

  final List<DailyLogEntry> entries;
  final ValueChanged<DailyLogEntry> onEdit;
  final ValueChanged<DailyLogEntry> onDelete;

  Future<void> _confirmDelete(BuildContext context, DailyLogEntry entry) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.softWhite,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Delete this record?'),
        content: Text(
          'Remove your saved tracking entry for '
          '${DailyLogEntry.formatReadableDate(entry.date)}?',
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
      onDelete(entry);
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    if (entries.isEmpty) {
      return FleuviCard(
        padding: const EdgeInsets.all(20),
        showShadow: false,
        color: AppColors.blushMist,
        child: Row(
          children: [
            const FleuviIconBadge(
              icon: Icons.edit_note_rounded,
              backgroundColor: AppColors.pureWhite,
              iconColor: AppColors.blushRose,
              size: 46,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('No tracking records yet', style: textTheme.titleSmall),
                  const SizedBox(height: 2),
                  Text(
                    'Your saved flow, pain, symptoms, moods, and diary notes '
                    'will appear here.',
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
      children: entries.map((entry) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: FleuviCard(
            onTap: () => onEdit(entry),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        DailyLogEntry.formatReadableDate(entry.date),
                        style: textTheme.titleSmall,
                      ),
                    ),
                    IconButton(
                      onPressed: () => onEdit(entry),
                      tooltip: 'Edit',
                      visualDensity: VisualDensity.compact,
                      icon: const Icon(
                        Icons.edit_outlined,
                        size: 19,
                        color: AppColors.lavenderDeep,
                      ),
                    ),
                    IconButton(
                      onPressed: () => _confirmDelete(context, entry),
                      tooltip: 'Delete',
                      visualDensity: VisualDensity.compact,
                      icon: const Icon(
                        Icons.delete_outline_rounded,
                        size: 19,
                        color: AppColors.blushRose,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    if (entry.flowLevel != null)
                      FleuviTagPill(
                        label: entry.flowLevel!.label,
                        icon: entry.flowLevel!.icon,
                        backgroundColor: entry.flowLevel!.bgColor,
                        textColor: entry.flowLevel!.accentColor,
                      ),
                    if (entry.painLevel > 0)
                      FleuviTagPill(
                        label: 'Pain ${entry.painLevel}/10',
                        icon: Icons.healing_outlined,
                        backgroundColor: AppColors.peachSoft,
                        textColor: AppColors.peachAccent,
                      ),
                    ...entry.moods.map(
                      (mood) => FleuviTagPill(
                        label: mood.label,
                        icon: mood.icon,
                        backgroundColor: mood.bgColor,
                        textColor: mood.accentColor,
                      ),
                    ),
                    ...entry.symptoms.map(
                      (symptom) => FleuviTagPill(
                        label: symptom.label,
                        icon: symptom.icon,
                        backgroundColor: AppColors.lavenderSoft,
                        textColor: AppColors.lavenderDeep,
                      ),
                    ),
                  ],
                ),
                if (entry.painLocations.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    'Pain area: ${entry.painLocations.map((l) => l.label).join(', ')}',
                    style: textTheme.bodySmall,
                  ),
                ],
                if (entry.hasPainNotes) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Pain note: ${entry.painNotes!.trim()}',
                    style: textTheme.bodySmall,
                  ),
                ],
                if (entry.hasOtherSymptomNote) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Other symptom: ${entry.otherSymptomNote!.trim()}',
                    style: textTheme.bodySmall,
                  ),
                ],
                if (entry.hasDiaryNote) ...[
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(11),
                    decoration: BoxDecoration(
                      color: AppColors.cream,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      entry.diaryNote!.trim(),
                      style: textTheme.bodySmall?.copyWith(
                        color: AppColors.plumText,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}
