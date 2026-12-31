import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/fleuvi_button.dart';
import '../../core/widgets/fleuvi_card.dart';
import '../../data/models/daily_log_entry.dart';
import '../../data/models/diary_entry.dart';
import 'diary_controller.dart';

/// Distraction-free private composer & editor for Personal Health Diary entries.
class DiaryEntryEditorScreen extends StatefulWidget {
  const DiaryEntryEditorScreen({
    super.key,
    required this.controller,
    this.existingEntry,
  });

  final DiaryController controller;
  final DiaryEntry? existingEntry;

  @override
  State<DiaryEntryEditorScreen> createState() => _DiaryEntryEditorScreenState();
}

class _DiaryEntryEditorScreenState extends State<DiaryEntryEditorScreen> {
  late DateTime _date;
  late final TextEditingController _titleController;
  late final TextEditingController _physicalController;
  late final TextEditingController _emotionalController;
  late final TextEditingController _observationsController;
  late final TextEditingController _notesController;
  late List<MoodType> _moodTags;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingEntry;
    _date = existing?.date ?? DailyLogEntry.normalizeDate(DateTime.now());
    _titleController = TextEditingController(text: existing?.title ?? '');
    _physicalController =
        TextEditingController(text: existing?.physicalChanges ?? '');
    _emotionalController =
        TextEditingController(text: existing?.emotionalChanges ?? '');
    _observationsController =
        TextEditingController(text: existing?.observations ?? '');
    _notesController = TextEditingController(text: existing?.notes ?? '');
    _moodTags = List<MoodType>.from(existing?.moodTags ?? const []);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _physicalController.dispose();
    _emotionalController.dispose();
    _observationsController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final today = DailyLogEntry.normalizeDate(DateTime.now());
    final picked = await showDatePicker(
      context: context,
      initialDate: _date.isAfter(today) ? today : _date,
      firstDate: DateTime(today.year - 3, today.month, today.day),
      lastDate: today,
      helpText: 'Diary entry date',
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
    if (picked != null && mounted) {
      setState(() => _date = DailyLogEntry.normalizeDate(picked));
    }
  }

  Future<void> _handleSave() async {
    FocusScope.of(context).unfocus();
    final entry = DiaryEntry(
      id: widget.existingEntry?.id ??
          'diary_${DateTime.now().microsecondsSinceEpoch}',
      date: _date,
      title: _titleController.text.trim(),
      physicalChanges: _physicalController.text.trim(),
      emotionalChanges: _emotionalController.text.trim(),
      observations: _observationsController.text.trim(),
      notes: _notesController.text.trim(),
      moodTags: _moodTags,
    );

    if (entry.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Write at least one thought before saving.'),
          backgroundColor: AppColors.plumText,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      );
      return;
    }

    setState(() => _isSaving = true);
    final ok = await widget.controller.saveEntry(entry);
    if (!mounted) return;
    setState(() => _isSaving = false);

    if (ok) {
      Navigator.of(context).pop(true);
    }
  }

  Future<void> _handleDelete() async {
    final existing = widget.existingEntry;
    if (existing == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.softWhite,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Delete diary entry?'),
        content: const Text(
          'This private entry will be removed from your device permanently.',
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

    if (confirmed != true || !mounted) return;
    await widget.controller.deleteEntry(existing.id);
    if (!mounted) return;
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final isEditing = widget.existingEntry != null;

    return Container(
      decoration: const BoxDecoration(gradient: AppColors.backgroundGradient),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Column(
            children: [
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
                      child: Text(
                        isEditing ? 'Edit Diary Entry' : 'New Diary Entry',
                        style: textTheme.headlineSmall,
                      ),
                    ),
                    if (isEditing)
                      Material(
                        color: AppColors.blushSoft,
                        shape: const CircleBorder(),
                        child: InkWell(
                          onTap: _handleDelete,
                          customBorder: const CircleBorder(),
                          child: const SizedBox(
                            width: 44,
                            height: 44,
                            child: Icon(
                              Icons.delete_outline_rounded,
                              color: AppColors.blushRose,
                              size: 20,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 560),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          FleuviCard(
                            onTap: _pickDate,
                            gradient: AppColors.heroGradient,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.calendar_today_rounded,
                                  size: 18,
                                  color: AppColors.blushRose,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    DailyLogEntry.formatReadableDate(_date),
                                    style: textTheme.titleSmall,
                                  ),
                                ),
                                Text(
                                  'Change',
                                  style: textTheme.labelMedium?.copyWith(
                                    color: AppColors.blushRose,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),

                          _LabeledInput(
                            label: 'Title (optional)',
                            controller: _titleController,
                            hintText: 'e.g., Quiet cozy evening',
                            maxLines: 1,
                          ),
                          const SizedBox(height: 14),

                          Text('Mood tags', style: textTheme.titleSmall),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: MoodType.values.map((mood) {
                              final selected = _moodTags.contains(mood);
                              return FilterChip(
                                label: Text(mood.label),
                                avatar: Icon(
                                  mood.icon,
                                  size: 15,
                                  color: selected
                                      ? mood.accentColor
                                      : AppColors.plumLight,
                                ),
                                selected: selected,
                                showCheckmark: false,
                                selectedColor: mood.bgColor,
                                backgroundColor: AppColors.pureWhite,
                                side: BorderSide(
                                  color: selected
                                      ? mood.accentColor
                                      : AppColors.hairline,
                                ),
                                onSelected: (_) => setState(() {
                                  if (selected) {
                                    _moodTags.remove(mood);
                                  } else {
                                    _moodTags.add(mood);
                                  }
                                }),
                              );
                            }).toList(),
                          ),
                          const SizedBox(height: 16),

                          _LabeledInput(
                            label: 'Physical changes',
                            controller: _physicalController,
                            hintText: 'Energy level, cramps, sleep, skin, cravings...',
                            maxLines: 2,
                          ),
                          const SizedBox(height: 14),

                          _LabeledInput(
                            label: 'Emotional changes',
                            controller: _emotionalController,
                            hintText: 'Feelings, stress, moments of calm or joy...',
                            maxLines: 2,
                          ),
                          const SizedBox(height: 14),

                          _LabeledInput(
                            label: 'Personal observations',
                            controller: _observationsController,
                            hintText: 'What helped today? Any pattern to remember?',
                            maxLines: 2,
                          ),
                          const SizedBox(height: 14),

                          _LabeledInput(
                            label: 'Daily notes',
                            controller: _notesController,
                            hintText: 'Write freely — this diary stays private on your phone.',
                            maxLines: 5,
                            fillColor: AppColors.cream,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 18),
                decoration: const BoxDecoration(
                  color: AppColors.pureWhite,
                  border: Border(top: BorderSide(color: AppColors.hairline)),
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 560),
                    child: FleuviButton(
                      label: _isSaving
                          ? 'Saving privately...'
                          : (isEditing ? 'Update Entry' : 'Save Diary Entry'),
                      icon: _isSaving ? null : Icons.check_rounded,
                      expand: true,
                      onPressed: _isSaving ? null : _handleSave,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LabeledInput extends StatelessWidget {
  const _LabeledInput({
    required this.label,
    required this.controller,
    required this.hintText,
    required this.maxLines,
    this.fillColor = AppColors.pureWhite,
  });

  final String label;
  final TextEditingController controller;
  final String hintText;
  final int maxLines;
  final Color fillColor;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: textTheme.titleSmall),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          maxLines: maxLines,
          textCapitalization: TextCapitalization.sentences,
          style: textTheme.bodyLarge,
          decoration: InputDecoration(
            hintText: hintText,
            hintStyle: textTheme.bodyMedium?.copyWith(color: AppColors.plumLight),
            filled: true,
            fillColor: fillColor,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: const BorderSide(color: AppColors.hairline),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: const BorderSide(color: AppColors.hairline),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: const BorderSide(
                color: AppColors.blushPink,
                width: 1.4,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
