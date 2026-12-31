import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/fleuvi_button.dart';
import '../../core/widgets/fleuvi_card.dart';
import '../../core/widgets/fleuvi_icon_badge.dart';
import '../../core/widgets/fleuvi_tag_pill.dart';
import '../../data/models/daily_log_entry.dart';
import '../../data/models/diary_entry.dart';
import 'diary_controller.dart';
import 'diary_entry_editor_screen.dart';

/// Dedicated private Personal Health Diary with search, filters, view, edit & delete.
class HealthDiaryScreen extends StatefulWidget {
  const HealthDiaryScreen({
    super.key,
    required this.controller,
  });

  final DiaryController controller;

  @override
  State<HealthDiaryScreen> createState() => _HealthDiaryScreenState();
}

class _HealthDiaryScreenState extends State<HealthDiaryScreen> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(
      text: widget.controller.searchQuery,
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openEditor({DiaryEntry? existing}) async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => DiaryEntryEditorScreen(
          controller: widget.controller,
          existingEntry: existing,
        ),
      ),
    );
  }

  Future<void> _confirmDelete(DiaryEntry entry) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.softWhite,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Delete diary entry?'),
        content: Text(
          'Remove "${entry.title.isEmpty ? DailyLogEntry.formatReadableDate(entry.date) : entry.title}"?',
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
      await widget.controller.deleteEntry(entry.id);
    }
  }

  void _clearAllFilters() {
    _searchController.clear();
    widget.controller.clearFilters();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(gradient: AppColors.backgroundGradient),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => _openEditor(),
          backgroundColor: AppColors.blushRose,
          foregroundColor: AppColors.pureWhite,
          icon: const Icon(Icons.edit_outlined),
          label: const Text('Write'),
        ),
        body: SafeArea(
          child: ListenableBuilder(
            listenable: widget.controller,
            builder: (context, _) {
              final textTheme = Theme.of(context).textTheme;
              final entries = widget.controller.filteredEntries;

              return Column(
                children: [
                  // Header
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
                                'Personal Health Diary',
                                style: textTheme.headlineSmall,
                              ),
                              Text(
                                'Encrypted & private on your phone',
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

                  // Search + Filter Chips
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 6, 20, 8),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 560),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            TextField(
                              controller: _searchController,
                              onChanged: widget.controller.setSearchQuery,
                              style: textTheme.bodyLarge,
                              decoration: InputDecoration(
                                hintText: 'Search notes, moods, or observations...',
                                hintStyle: textTheme.bodyMedium?.copyWith(
                                  color: AppColors.plumLight,
                                ),
                                prefixIcon: const Icon(
                                  Icons.search_rounded,
                                  color: AppColors.plumLight,
                                ),
                                suffixIcon: widget.controller.searchQuery.isEmpty
                                    ? null
                                    : IconButton(
                                        icon: const Icon(
                                          Icons.close_rounded,
                                          size: 18,
                                        ),
                                        onPressed: () {
                                          _searchController.clear();
                                          widget.controller.setSearchQuery('');
                                        },
                                      ),
                                filled: true,
                                fillColor: AppColors.pureWhite,
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 12,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(20),
                                  borderSide: const BorderSide(
                                    color: AppColors.hairline,
                                  ),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(20),
                                  borderSide: const BorderSide(
                                    color: AppColors.hairline,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.only(right: 8),
                                    child: FilterChip(
                                      label: const Text('All'),
                                      selected:
                                          !widget.controller.hasActiveFilters,
                                      showCheckmark: false,
                                      selectedColor: AppColors.blushSoft,
                                      backgroundColor: AppColors.pureWhite,
                                      onSelected: (_) => _clearAllFilters(),
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.only(right: 8),
                                    child: FilterChip(
                                      label: const Text('Observations'),
                                      selected: widget
                                          .controller.onlyWithObservations,
                                      showCheckmark: false,
                                      selectedColor: AppColors.cream,
                                      backgroundColor: AppColors.pureWhite,
                                      onSelected: widget
                                          .controller.setOnlyWithObservations,
                                    ),
                                  ),
                                  ...MoodType.values.map(
                                    (mood) => Padding(
                                      padding: const EdgeInsets.only(right: 8),
                                      child: FilterChip(
                                        label: Text(mood.label),
                                        selected: widget
                                                .controller.selectedMoodFilter ==
                                            mood,
                                        showCheckmark: false,
                                        selectedColor: mood.bgColor,
                                        backgroundColor: AppColors.pureWhite,
                                        onSelected: (_) => widget.controller
                                            .setMoodFilter(mood),
                                      ),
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

                  // Entries list or honest empty state
                  Expanded(
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 88),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 560),
                          child: entries.isEmpty
                              ? _EmptyDiaryCard(
                                  hasFilters:
                                      widget.controller.hasActiveFilters,
                                  onClearFilters: _clearAllFilters,
                                  onWriteFirst: () => _openEditor(),
                                )
                              : Column(
                                  children: entries
                                      .map(
                                        (entry) => Padding(
                                          padding:
                                              const EdgeInsets.only(bottom: 12),
                                          child: _DiaryEntryCard(
                                            entry: entry,
                                            onEdit: () =>
                                                _openEditor(existing: entry),
                                            onDelete: () =>
                                                _confirmDelete(entry),
                                          ),
                                        ),
                                      )
                                      .toList(),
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

class _EmptyDiaryCard extends StatelessWidget {
  const _EmptyDiaryCard({
    required this.hasFilters,
    required this.onClearFilters,
    required this.onWriteFirst,
  });

  final bool hasFilters;
  final VoidCallback onClearFilters;
  final VoidCallback onWriteFirst;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return FleuviCard(
      gradient: AppColors.heroGradient,
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const FleuviIconBadge(
            icon: Icons.edit_note_rounded,
            backgroundColor: AppColors.pureWhite,
            iconColor: AppColors.blushRose,
            size: 60,
            iconSize: 30,
          ),
          const SizedBox(height: 14),
          Text(
            hasFilters
                ? 'No matching diary entries'
                : 'Your private diary is empty',
            style: textTheme.headlineSmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          Text(
            hasFilters
                ? 'Try a different keyword or clear your filters.'
                : 'Write daily notes, physical and emotional changes, and '
                    'personal observations safely on your phone.',
            style: textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 18),
          if (hasFilters)
            FleuviButton(
              label: 'Clear filters',
              variant: FleuviButtonVariant.secondary,
              onPressed: onClearFilters,
            )
          else
            FleuviButton(
              label: 'Write First Entry',
              icon: Icons.edit_outlined,
              onPressed: onWriteFirst,
            ),
        ],
      ),
    );
  }
}

class _DiaryEntryCard extends StatelessWidget {
  const _DiaryEntryCard({
    required this.entry,
    required this.onEdit,
    required this.onDelete,
  });

  final DiaryEntry entry;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return FleuviCard(
      onTap: onEdit,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      entry.title.trim().isNotEmpty
                          ? entry.title.trim()
                          : DailyLogEntry.formatReadableDate(entry.date),
                      style: textTheme.titleMedium,
                    ),
                    if (entry.title.trim().isNotEmpty)
                      Text(
                        DailyLogEntry.formatReadableDate(entry.date),
                        style: textTheme.bodySmall?.copyWith(
                          color: AppColors.plumLight,
                        ),
                      ),
                  ],
                ),
              ),
              IconButton(
                onPressed: onEdit,
                tooltip: 'Edit diary',
                visualDensity: VisualDensity.compact,
                icon: const Icon(
                  Icons.edit_outlined,
                  size: 19,
                  color: AppColors.lavenderDeep,
                ),
              ),
              IconButton(
                onPressed: onDelete,
                tooltip: 'Delete diary',
                visualDensity: VisualDensity.compact,
                icon: const Icon(
                  Icons.delete_outline_rounded,
                  size: 19,
                  color: AppColors.blushRose,
                ),
              ),
            ],
          ),
          if (entry.moodTags.isNotEmpty) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: entry.moodTags
                  .map(
                    (mood) => FleuviTagPill(
                      label: mood.label,
                      icon: mood.icon,
                      backgroundColor: mood.bgColor,
                      textColor: mood.accentColor,
                    ),
                  )
                  .toList(),
            ),
          ],
          if (entry.physicalChanges.trim().isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              'Physical: ${entry.physicalChanges.trim()}',
              style: textTheme.bodySmall?.copyWith(color: AppColors.plumText),
            ),
          ],
          if (entry.emotionalChanges.trim().isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              'Emotional: ${entry.emotionalChanges.trim()}',
              style: textTheme.bodySmall?.copyWith(color: AppColors.plumText),
            ),
          ],
          if (entry.observations.trim().isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              'Observation: ${entry.observations.trim()}',
              style: textTheme.bodySmall?.copyWith(color: AppColors.plumText),
            ),
          ],
          if (entry.notes.trim().isNotEmpty) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.cream,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                entry.notes.trim(),
                style: textTheme.bodyMedium?.copyWith(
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
