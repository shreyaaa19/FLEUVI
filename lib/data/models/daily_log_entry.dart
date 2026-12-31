import 'dart:convert';

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// Period flow intensity options.
enum FlowLevel {
  none(
    id: 'none',
    label: 'No bleeding',
    shortLabel: 'No flow',
    icon: Icons.check_circle_outline_rounded,
    bgColor: AppColors.sageSoft,
    accentColor: AppColors.sageAccent,
  ),
  spotting(
    id: 'spotting',
    label: 'Spotting',
    shortLabel: 'Spotting',
    icon: Icons.grain_rounded,
    bgColor: AppColors.cream,
    accentColor: AppColors.peachAccent,
  ),
  light(
    id: 'light',
    label: 'Light flow',
    shortLabel: 'Light',
    icon: Icons.water_drop_outlined,
    bgColor: Color(0xFFFDEEF2),
    accentColor: Color(0xFFE996AC),
  ),
  medium(
    id: 'medium',
    label: 'Medium flow',
    shortLabel: 'Medium',
    icon: Icons.water_drop_rounded,
    bgColor: AppColors.blushSoft,
    accentColor: AppColors.blushRose,
  ),
  heavy(
    id: 'heavy',
    label: 'Heavy flow',
    shortLabel: 'Heavy',
    icon: Icons.opacity_rounded,
    bgColor: Color(0xFFF6DCE4),
    accentColor: Color(0xFFC05374),
  );

  const FlowLevel({
    required this.id,
    required this.label,
    required this.shortLabel,
    required this.icon,
    required this.bgColor,
    required this.accentColor,
  });

  final String id;
  final String label;
  final String shortLabel;
  final IconData icon;
  final Color bgColor;
  final Color accentColor;

  static FlowLevel? fromId(String? id) {
    if (id == null) return null;
    for (final level in FlowLevel.values) {
      if (level.id == id) return level;
    }
    return null;
  }
}

/// Pain location options.
enum PainLocation {
  lowerAbdomen(
    id: 'lower_abdomen',
    label: 'Lower abdomen',
    icon: Icons.radio_button_checked_rounded,
  ),
  back(
    id: 'back',
    label: 'Back',
    icon: Icons.accessibility_new_rounded,
  ),
  legs(
    id: 'legs',
    label: 'Legs',
    icon: Icons.directions_walk_rounded,
  ),
  other(
    id: 'other',
    label: 'Other',
    icon: Icons.more_horiz_rounded,
  );

  const PainLocation({
    required this.id,
    required this.label,
    required this.icon,
  });

  final String id;
  final String label;
  final IconData icon;

  static PainLocation? fromId(String id) {
    for (final loc in PainLocation.values) {
      if (loc.id == id) return loc;
    }
    return null;
  }
}

/// Menstrual symptom options (multi-select).
enum SymptomType {
  cramps(id: 'cramps', label: 'Cramps', icon: Icons.flash_on_outlined),
  headache(id: 'headache', label: 'Headache', icon: Icons.psychology_outlined),
  bloating(id: 'bloating', label: 'Bloating', icon: Icons.bubble_chart_outlined),
  nausea(id: 'nausea', label: 'Nausea', icon: Icons.sick_outlined),
  breastTenderness(
    id: 'breast_tenderness',
    label: 'Breast tenderness',
    icon: Icons.favorite_outline_rounded,
  ),
  fatigue(id: 'fatigue', label: 'Fatigue', icon: Icons.battery_2_bar_rounded),
  acne(id: 'acne', label: 'Acne', icon: Icons.auto_awesome_outlined),
  backPain(
    id: 'back_pain',
    label: 'Back pain',
    icon: Icons.accessibility_new_rounded,
  ),
  other(id: 'other', label: 'Other', icon: Icons.add_circle_outline_rounded);

  const SymptomType({
    required this.id,
    required this.label,
    required this.icon,
  });

  final String id;
  final String label;
  final IconData icon;

  static SymptomType? fromId(String id) {
    for (final item in SymptomType.values) {
      if (item.id == id) return item;
    }
    return null;
  }
}

/// Mood and emotional wellness options (multi-select).
enum MoodType {
  happy(
    id: 'happy',
    label: 'Happy',
    icon: Icons.sentiment_very_satisfied_rounded,
    bgColor: AppColors.cream,
    accentColor: AppColors.peachAccent,
  ),
  calm(
    id: 'calm',
    label: 'Calm',
    icon: Icons.spa_outlined,
    bgColor: AppColors.sageSoft,
    accentColor: AppColors.sageAccent,
  ),
  sad(
    id: 'sad',
    label: 'Sad',
    icon: Icons.sentiment_dissatisfied_rounded,
    bgColor: AppColors.skySoft,
    accentColor: AppColors.skyAccent,
  ),
  anxious(
    id: 'anxious',
    label: 'Anxious',
    icon: Icons.cloud_outlined,
    bgColor: AppColors.lavenderSoft,
    accentColor: AppColors.lavenderDeep,
  ),
  irritated(
    id: 'irritated',
    label: 'Irritated',
    icon: Icons.bolt_rounded,
    bgColor: AppColors.peachSoft,
    accentColor: AppColors.peachAccent,
  ),
  emotional(
    id: 'emotional',
    label: 'Emotional',
    icon: Icons.favorite_outline_rounded,
    bgColor: AppColors.blushSoft,
    accentColor: AppColors.blushRose,
  ),
  tired(
    id: 'tired',
    label: 'Tired',
    icon: Icons.bedtime_outlined,
    bgColor: Color(0xFFF3EEF8),
    accentColor: Color(0xFF7D69A2),
  );

  const MoodType({
    required this.id,
    required this.label,
    required this.icon,
    required this.bgColor,
    required this.accentColor,
  });

  final String id;
  final String label;
  final IconData icon;
  final Color bgColor;
  final Color accentColor;

  static MoodType? fromId(String id) {
    for (final item in MoodType.values) {
      if (item.id == id) return item;
    }
    return null;
  }
}

/// A single day's private tracking record & health diary note.
class DailyLogEntry {
  DailyLogEntry({
    required DateTime date,
    this.flowLevel,
    int painLevel = 0,
    this.painLocations = const [],
    this.painNotes,
    this.symptoms = const [],
    this.otherSymptomNote,
    this.moods = const [],
    this.diaryNote,
    DateTime? updatedAt,
  })  : date = normalizeDate(date),
        painLevel = painLevel.clamp(0, 10),
        updatedAt = updatedAt ?? DateTime.now();

  final DateTime date;
  final FlowLevel? flowLevel;
  final int painLevel;
  final List<PainLocation> painLocations;
  final String? painNotes;
  final List<SymptomType> symptoms;
  final String? otherSymptomNote;
  final List<MoodType> moods;
  final String? diaryNote;
  final DateTime updatedAt;

  /// Normalized key in `YYYY-MM-DD` format.
  String get dateKey => formatDateKey(date);

  bool get hasPainNotes => painNotes != null && painNotes!.trim().isNotEmpty;
  bool get hasDiaryNote => diaryNote != null && diaryNote!.trim().isNotEmpty;
  bool get hasOtherSymptomNote =>
      otherSymptomNote != null && otherSymptomNote!.trim().isNotEmpty;

  bool get isEmpty =>
      flowLevel == null &&
      painLevel == 0 &&
      painLocations.isEmpty &&
      !hasPainNotes &&
      symptoms.isEmpty &&
      !hasOtherSymptomNote &&
      moods.isEmpty &&
      !hasDiaryNote;

  static DateTime normalizeDate(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  static String formatDateKey(DateTime date) {
    final n = normalizeDate(date);
    final month = n.month.toString().padLeft(2, '0');
    final day = n.day.toString().padLeft(2, '0');
    return '${n.year}-$month-$day';
  }

  static String formatReadableDate(DateTime date) {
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
    final today = normalizeDate(DateTime.now());
    final target = normalizeDate(date);
    final formatted = '${target.day} ${months[target.month - 1]} ${target.year}';
    if (target == today) return 'Today • $formatted';
    if (target == today.subtract(const Duration(days: 1))) {
      return 'Yesterday • $formatted';
    }
    return formatted;
  }

  static String painDescription(int level) {
    if (level == 0) return 'No pain';
    if (level <= 3) return 'Mild';
    if (level <= 6) return 'Moderate';
    if (level <= 8) return 'Strong';
    return 'Severe';
  }

  DailyLogEntry copyWith({
    DateTime? date,
    Object? flowLevel = _unset,
    int? painLevel,
    List<PainLocation>? painLocations,
    Object? painNotes = _unset,
    List<SymptomType>? symptoms,
    Object? otherSymptomNote = _unset,
    List<MoodType>? moods,
    Object? diaryNote = _unset,
    DateTime? updatedAt,
  }) {
    return DailyLogEntry(
      date: date ?? this.date,
      flowLevel: identical(flowLevel, _unset)
          ? this.flowLevel
          : flowLevel as FlowLevel?,
      painLevel: painLevel ?? this.painLevel,
      painLocations: painLocations ?? this.painLocations,
      painNotes: identical(painNotes, _unset)
          ? this.painNotes
          : painNotes as String?,
      symptoms: symptoms ?? this.symptoms,
      otherSymptomNote: identical(otherSymptomNote, _unset)
          ? this.otherSymptomNote
          : otherSymptomNote as String?,
      moods: moods ?? this.moods,
      diaryNote: identical(diaryNote, _unset)
          ? this.diaryNote
          : diaryNote as String?,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'date': dateKey,
      'flowLevel': flowLevel?.id,
      'painLevel': painLevel,
      'painLocations': painLocations.map((l) => l.id).toList(),
      'painNotes': painNotes?.trim(),
      'symptoms': symptoms.map((s) => s.id).toList(),
      'otherSymptomNote': otherSymptomNote?.trim(),
      'moods': moods.map((m) => m.id).toList(),
      'diaryNote': diaryNote?.trim(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  String toJson() => jsonEncode(toMap());

  factory DailyLogEntry.fromMap(Map<String, dynamic> map) {
    final rawDate = (map['date'] as String?) ?? formatDateKey(DateTime.now());
    final parsedDate = DateTime.tryParse(rawDate) ?? DateTime.now();
    final rawLocations = (map['painLocations'] as List<dynamic>?) ?? const [];
    final rawSymptoms = (map['symptoms'] as List<dynamic>?) ?? const [];
    final rawMoods = (map['moods'] as List<dynamic>?) ?? const [];
    final rawUpdated = map['updatedAt'] as String?;

    return DailyLogEntry(
      date: parsedDate,
      flowLevel: FlowLevel.fromId(map['flowLevel'] as String?),
      painLevel: (map['painLevel'] as num?)?.toInt() ?? 0,
      painLocations: rawLocations
          .map((e) => PainLocation.fromId(e.toString()))
          .whereType<PainLocation>()
          .toList(),
      painNotes: map['painNotes'] as String?,
      symptoms: rawSymptoms
          .map((e) => SymptomType.fromId(e.toString()))
          .whereType<SymptomType>()
          .toList(),
      otherSymptomNote: map['otherSymptomNote'] as String?,
      moods: rawMoods
          .map((e) => MoodType.fromId(e.toString()))
          .whereType<MoodType>()
          .toList(),
      diaryNote: map['diaryNote'] as String?,
      updatedAt: rawUpdated != null ? DateTime.tryParse(rawUpdated) : null,
    );
  }

  factory DailyLogEntry.fromJson(String source) {
    final decoded = jsonDecode(source);
    if (decoded is Map<String, dynamic>) {
      return DailyLogEntry.fromMap(decoded);
    }
    return DailyLogEntry(date: DateTime.now());
  }
}

const Object _unset = Object();
