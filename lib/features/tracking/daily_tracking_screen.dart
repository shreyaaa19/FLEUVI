import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/fleuvi_button.dart';
import '../../core/widgets/fleuvi_card.dart';
import '../../core/widgets/fleuvi_icon_badge.dart';
import '../../core/widgets/fleuvi_tag_pill.dart';
import '../../data/models/daily_log_entry.dart';
import 'tracking_controller.dart';

/// Full daily period, pain, symptom, mood, and health diary tracking screen.
class DailyTrackingScreen extends StatefulWidget {
  const DailyTrackingScreen({
    super.key,
    required this.controller,
    required this.initialDate,
    this.focusDiary = false,
  });

  final TrackingController controller;
  final DateTime initialDate;
  final bool focusDiary;

  @override
  State<DailyTrackingScreen> createState() => _DailyTrackingScreenState();
}

class _DailyTrackingScreenState extends State<DailyTrackingScreen> {
  final ScrollController _scrollController = ScrollController();
  final GlobalKey _diarySectionKey = GlobalKey();
  late final TextEditingController _painNotesController;
  late final TextEditingController _otherSymptomController;
  late final TextEditingController _diaryController;

  late DateTime _selectedDate;
  FlowLevel? _flowLevel;
  int _painLevel = 0;
  List<PainLocation> _painLocations = [];
  List<SymptomType> _symptoms = [];
  List<MoodType> _moods = [];
  bool _hasExistingEntry = false;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _painNotesController = TextEditingController();
    _otherSymptomController = TextEditingController();
    _diaryController = TextEditingController();
    _loadDate(DailyLogEntry.normalizeDate(widget.initialDate));

    if (widget.focusDiary) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final ctx = _diarySectionKey.currentContext;
        if (ctx != null) {
          Scrollable.ensureVisible(
            ctx,
            duration: const Duration(milliseconds: 350),
            curve: Curves.easeOutCubic,
          );
        }
      });
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _painNotesController.dispose();
    _otherSymptomController.dispose();
    _diaryController.dispose();
    super.dispose();
  }

  void _loadDate(DateTime date) {
    final normalized = DailyLogEntry.normalizeDate(date);
    final existing = widget.controller.entryForDate(normalized);

    _selectedDate = normalized;
    _hasExistingEntry = existing != null;
    _flowLevel = existing?.flowLevel;
    _painLevel = existing?.painLevel ?? 0;
    _painLocations = List<PainLocation>.from(existing?.painLocations ?? const []);
    _symptoms = List<SymptomType>.from(existing?.symptoms ?? const []);
    _moods = List<MoodType>.from(existing?.moods ?? const []);
    _painNotesController.text = existing?.painNotes ?? '';
    _otherSymptomController.text = existing?.otherSymptomNote ?? '';
    _diaryController.text = existing?.diaryNote ?? '';
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate.isAfter(today) ? today : _selectedDate,
      firstDate: DateTime(today.year - 2, today.month, today.day),
      lastDate: today,
      helpText: 'Select tracking date',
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
      setState(() => _loadDate(picked));
    }
  }

  DailyLogEntry _buildCurrentEntry() {
    return DailyLogEntry(
      date: _selectedDate,
      flowLevel: _flowLevel,
      painLevel: _painLevel,
      painLocations: _painLocations,
      painNotes: _painNotesController.text.trim().isEmpty
          ? null
          : _painNotesController.text.trim(),
      symptoms: _symptoms,
      otherSymptomNote: _symptoms.contains(SymptomType.other) &&
              _otherSymptomController.text.trim().isNotEmpty
          ? _otherSymptomController.text.trim()
          : null,
      moods: _moods,
      diaryNote: _diaryController.text.trim().isEmpty
          ? null
          : _diaryController.text.trim(),
    );
  }

  Future<void> _handleSave() async {
    FocusScope.of(context).unfocus();
    final entry = _buildCurrentEntry();

    if (entry.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please record at least one detail before saving.'),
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
    final success = await widget.controller.saveEntry(entry);
    if (!mounted) return;
    setState(() => _isSaving = false);

    if (success) {
      Navigator.of(context).pop(true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.controller.errorMessage ?? 'Could not save entry.',
          ),
          backgroundColor: AppColors.blushRose,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      );
    }
  }

  Future<void> _handleDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.softWhite,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Delete this entry?'),
        content: Text(
          'This will permanently remove your saved record for '
          '${DailyLogEntry.formatReadableDate(_selectedDate)}.',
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
    final success = await widget.controller.deleteEntry(
      DailyLogEntry.formatDateKey(_selectedDate),
    );
    if (!mounted) return;
    if (success) {
      Navigator.of(context).pop(true);
    }
  }

  void _togglePainLocation(PainLocation loc) {
    setState(() {
      if (_painLocations.contains(loc)) {
        _painLocations.remove(loc);
      } else {
        _painLocations.add(loc);
      }
    });
  }

  void _toggleSymptom(SymptomType symptom) {
    setState(() {
      if (_symptoms.contains(symptom)) {
        _symptoms.remove(symptom);
      } else {
        _symptoms.add(symptom);
      }
    });
  }

  void _toggleMood(MoodType mood) {
    setState(() {
      if (_moods.contains(mood)) {
        _moods.remove(mood);
      } else {
        _moods.add(mood);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      decoration: const BoxDecoration(
        gradient: AppColors.backgroundGradient,
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Column(
            children: [
              // Top bar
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
                            _hasExistingEntry
                                ? 'Edit Check-In'
                                : 'Daily Check-In',
                            style: textTheme.headlineSmall,
                          ),
                          Text(
                            'Saved privately on your phone',
                            style: textTheme.bodySmall?.copyWith(
                              color: AppColors.plumLight,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (_hasExistingEntry)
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

              // Scrollable tracking form
              Expanded(
                child: SingleChildScrollView(
                  controller: _scrollController,
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 560),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Date selector pill
                          FleuviCard(
                            onTap: _pickDate,
                            gradient: AppColors.heroGradient,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 14,
                            ),
                            borderRadius: 20,
                            child: Row(
                              children: [
                                const FleuviIconBadge(
                                  icon: Icons.calendar_today_rounded,
                                  backgroundColor: AppColors.pureWhite,
                                  iconColor: AppColors.blushRose,
                                  size: 38,
                                  iconSize: 18,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        DailyLogEntry.formatReadableDate(
                                          _selectedDate,
                                        ),
                                        style: textTheme.titleSmall,
                                      ),
                                      Text(
                                        'Tap to switch date',
                                        style: textTheme.bodySmall,
                                      ),
                                    ],
                                  ),
                                ),
                                const Icon(
                                  Icons.chevron_right_rounded,
                                  color: AppColors.plumMuted,
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 22),

                          // 1. Period Flow Tracking
                          Text('Period flow', style: textTheme.titleLarge),
                          const SizedBox(height: 4),
                          Text(
                            'Choose what feels closest to today.',
                            style: textTheme.bodySmall,
                          ),
                          const SizedBox(height: 12),
                          LayoutBuilder(
                            builder: (context, constraints) {
                              const spacing = 10.0;
                              final cardWidth =
                                  (constraints.maxWidth - spacing) / 2;

                              return Wrap(
                                spacing: spacing,
                                runSpacing: spacing,
                                children: FlowLevel.values.map((level) {
                                  final selected = _flowLevel == level;
                                  final isLastOdd = level == FlowLevel.heavy;
                                  return SizedBox(
                                    width: isLastOdd
                                        ? constraints.maxWidth
                                        : cardWidth,
                                    child: _FlowOptionCard(
                                      level: level,
                                      selected: selected,
                                      onTap: () => setState(() {
                                        _flowLevel = selected ? null : level;
                                      }),
                                    ),
                                  );
                                }).toList(),
                              );
                            },
                          ),

                          const SizedBox(height: 24),

                          // 2. Menstrual Pain Tracking
                          Text('Menstrual pain', style: textTheme.titleLarge),
                          const SizedBox(height: 4),
                          Text(
                            'Slide from 0 (no pain) to 10 (severe).',
                            style: textTheme.bodySmall,
                          ),
                          const SizedBox(height: 12),
                          FleuviCard(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        'Pain level',
                                        style: textTheme.titleSmall,
                                      ),
                                    ),
                                    FleuviTagPill(
                                      label:
                                          '$_painLevel/10 • ${DailyLogEntry.painDescription(_painLevel)}',
                                      backgroundColor: _painLevel == 0
                                          ? AppColors.sageSoft
                                          : (_painLevel <= 5
                                              ? AppColors.cream
                                              : AppColors.blushSoft),
                                      textColor: _painLevel == 0
                                          ? AppColors.sageAccent
                                          : (_painLevel <= 5
                                              ? AppColors.peachAccent
                                              : AppColors.blushRose),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                SliderTheme(
                                  data: SliderTheme.of(context).copyWith(
                                    activeTrackColor: AppColors.blushRose,
                                    inactiveTrackColor: AppColors.blushSoft,
                                    thumbColor: AppColors.blushRose,
                                    overlayColor: AppColors.blushPink
                                        .withValues(alpha: 0.25),
                                    trackHeight: 6,
                                  ),
                                  child: Slider(
                                    value: _painLevel.toDouble(),
                                    min: 0,
                                    max: 10,
                                    divisions: 10,
                                    label: '$_painLevel',
                                    onChanged: (value) => setState(
                                      () => _painLevel = value.round(),
                                    ),
                                  ),
                                ),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text('0', style: textTheme.bodySmall),
                                    Text('5', style: textTheme.bodySmall),
                                    Text('10', style: textTheme.bodySmall),
                                  ],
                                ),
                                if (_painLevel >= 8) ...[
                                  const SizedBox(height: 10),
                                  Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: AppColors.blushMist,
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    child: Text(
                                      'If pain feels unusually severe or disrupts '
                                      'your daily routine, consider talking with '
                                      'a healthcare professional.',
                                      style: textTheme.bodySmall,
                                    ),
                                  ),
                                ],
                                const SizedBox(height: 16),
                                Text(
                                  'Pain location (optional)',
                                  style: textTheme.titleSmall,
                                ),
                                const SizedBox(height: 8),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: PainLocation.values.map((loc) {
                                    final selected =
                                        _painLocations.contains(loc);
                                    return _SelectableChip(
                                      label: loc.label,
                                      icon: loc.icon,
                                      selected: selected,
                                      selectedBg: AppColors.peachSoft,
                                      accent: AppColors.peachAccent,
                                      onTap: () => _togglePainLocation(loc),
                                    );
                                  }).toList(),
                                ),
                                const SizedBox(height: 14),
                                _RoundedTextField(
                                  controller: _painNotesController,
                                  hintText:
                                      'Optional notes about pain or what helped...',
                                  maxLines: 2,
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 24),

                          // 3. Symptom Tracking (multi-select)
                          Text('Symptoms', style: textTheme.titleLarge),
                          const SizedBox(height: 4),
                          Text(
                            'Select any symptoms you noticed today.',
                            style: textTheme.bodySmall,
                          ),
                          const SizedBox(height: 12),
                          FleuviCard(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 10,
                                  children: SymptomType.values.map((symptom) {
                                    final selected =
                                        _symptoms.contains(symptom);
                                    return _SelectableChip(
                                      label: symptom.label,
                                      icon: symptom.icon,
                                      selected: selected,
                                      selectedBg: AppColors.lavenderSoft,
                                      accent: AppColors.lavenderDeep,
                                      onTap: () => _toggleSymptom(symptom),
                                    );
                                  }).toList(),
                                ),
                                if (_symptoms.contains(SymptomType.other)) ...[
                                  const SizedBox(height: 12),
                                  _RoundedTextField(
                                    controller: _otherSymptomController,
                                    hintText: 'Describe other symptom (optional)',
                                    maxLines: 1,
                                  ),
                                ],
                              ],
                            ),
                          ),

                          const SizedBox(height: 24),

                          // 4. Mood Tracking (multi-select)
                          Text('Mood & emotions', style: textTheme.titleLarge),
                          const SizedBox(height: 4),
                          Text(
                            'How are you feeling emotionally?',
                            style: textTheme.bodySmall,
                          ),
                          const SizedBox(height: 12),
                          FleuviCard(
                            padding: const EdgeInsets.all(16),
                            child: Wrap(
                              spacing: 8,
                              runSpacing: 10,
                              children: MoodType.values.map((mood) {
                                final selected = _moods.contains(mood);
                                return _SelectableChip(
                                  label: mood.label,
                                  icon: mood.icon,
                                  selected: selected,
                                  selectedBg: mood.bgColor,
                                  accent: mood.accentColor,
                                  onTap: () => _toggleMood(mood),
                                );
                              }).toList(),
                            ),
                          ),

                          const SizedBox(height: 24),

                          // 5. Daily Health Diary
                          Container(
                            key: _diarySectionKey,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Daily health diary',
                                  style: textTheme.titleLarge,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'A private note about your physical and emotional wellbeing.',
                                  style: textTheme.bodySmall,
                                ),
                                const SizedBox(height: 12),
                                FleuviCard(
                                  color: AppColors.cream,
                                  borderColor: AppColors.creamDeep,
                                  padding: const EdgeInsets.all(16),
                                  child: _RoundedTextField(
                                    controller: _diaryController,
                                    hintText:
                                        'Write freely about your day, energy, cravings, or comfort...',
                                    maxLines: 5,
                                    fillColor: AppColors.pureWhite,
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

              // Bottom Save button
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
                          : (_hasExistingEntry
                              ? 'Update Entry'
                              : 'Save Check-In'),
                      icon: _isSaving ? null : Icons.check_rounded,
                      expand: true,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 15,
                      ),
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

class _FlowOptionCard extends StatelessWidget {
  const _FlowOptionCard({
    required this.level,
    required this.selected,
    required this.onTap,
  });

  final FlowLevel level;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return FleuviCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      borderRadius: 20,
      color: selected ? level.bgColor : AppColors.pureWhite,
      borderColor: selected ? level.accentColor : AppColors.hairline,
      showShadow: selected,
      child: Row(
        children: [
          FleuviIconBadge(
            icon: level.icon,
            backgroundColor: selected ? AppColors.pureWhite : level.bgColor,
            iconColor: level.accentColor,
            size: 38,
            iconSize: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              level.label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: textTheme.titleSmall?.copyWith(
                color: selected ? level.accentColor : AppColors.plumText,
              ),
            ),
          ),
          if (selected)
            Icon(
              Icons.check_circle_rounded,
              size: 18,
              color: level.accentColor,
            ),
        ],
      ),
    );
  }
}

class _SelectableChip extends StatelessWidget {
  const _SelectableChip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.selectedBg,
    required this.accent,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final Color selectedBg;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        decoration: BoxDecoration(
          color: selected ? selectedBg : AppColors.softWhite,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected ? accent : AppColors.hairline,
            width: selected ? 1.4 : 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 16,
              color: selected ? accent : AppColors.plumLight,
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: selected ? accent : AppColors.plumText,
                    ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RoundedTextField extends StatelessWidget {
  const _RoundedTextField({
    required this.controller,
    required this.hintText,
    this.maxLines = 2,
    this.fillColor = AppColors.blushMist,
  });

  final TextEditingController controller;
  final String hintText;
  final int maxLines;
  final Color fillColor;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return TextField(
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
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(
            color: AppColors.blushPink,
            width: 1.4,
          ),
        ),
      ),
    );
  }
}
