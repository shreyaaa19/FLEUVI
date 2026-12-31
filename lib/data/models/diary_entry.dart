import 'dart:convert';

import 'daily_log_entry.dart';

/// A private Personal Health Diary entry stored encrypted on-device.
class DiaryEntry {
  DiaryEntry({
    required this.id,
    required DateTime date,
    required this.title,
    this.physicalChanges = '',
    this.emotionalChanges = '',
    this.observations = '',
    this.notes = '',
    this.moodTags = const [],
    DateTime? updatedAt,
  })  : date = DailyLogEntry.normalizeDate(date),
        updatedAt = updatedAt ?? DateTime.now();

  final String id;
  final DateTime date;
  final String title;
  final String physicalChanges;
  final String emotionalChanges;
  final String observations;
  final String notes;
  final List<MoodType> moodTags;
  final DateTime updatedAt;

  bool get isEmpty =>
      title.trim().isEmpty &&
      physicalChanges.trim().isEmpty &&
      emotionalChanges.trim().isEmpty &&
      observations.trim().isEmpty &&
      notes.trim().isEmpty &&
      moodTags.isEmpty;

  /// Case-insensitive keyword search across all user-written fields and mood labels.
  bool matchesQuery(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return true;
    final haystack = [
      title,
      physicalChanges,
      emotionalChanges,
      observations,
      notes,
      ...moodTags.map((m) => m.label),
    ].join(' ').toLowerCase();
    return haystack.contains(q);
  }

  DiaryEntry copyWith({
    String? id,
    DateTime? date,
    String? title,
    String? physicalChanges,
    String? emotionalChanges,
    String? observations,
    String? notes,
    List<MoodType>? moodTags,
    DateTime? updatedAt,
  }) {
    return DiaryEntry(
      id: id ?? this.id,
      date: date ?? this.date,
      title: title ?? this.title,
      physicalChanges: physicalChanges ?? this.physicalChanges,
      emotionalChanges: emotionalChanges ?? this.emotionalChanges,
      observations: observations ?? this.observations,
      notes: notes ?? this.notes,
      moodTags: moodTags ?? this.moodTags,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'date': DailyLogEntry.formatDateKey(date),
      'title': title.trim(),
      'physicalChanges': physicalChanges.trim(),
      'emotionalChanges': emotionalChanges.trim(),
      'observations': observations.trim(),
      'notes': notes.trim(),
      'moodTags': moodTags.map((m) => m.id).toList(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  String toJson() => jsonEncode(toMap());

  factory DiaryEntry.fromMap(Map<String, dynamic> map) {
    final rawDate = map['date'] as String?;
    final rawUpdated = map['updatedAt'] as String?;
    final rawMoods = (map['moodTags'] as List<dynamic>?) ?? const [];
    final date =
        (rawDate != null ? DateTime.tryParse(rawDate) : null) ?? DateTime.now();

    return DiaryEntry(
      id: (map['id'] as String?) ??
          '${DailyLogEntry.formatDateKey(date)}_entry',
      date: date,
      title: (map['title'] as String?) ?? '',
      physicalChanges: (map['physicalChanges'] as String?) ?? '',
      emotionalChanges: (map['emotionalChanges'] as String?) ?? '',
      observations: (map['observations'] as String?) ?? '',
      notes: (map['notes'] as String?) ?? '',
      moodTags: rawMoods
          .map((e) => MoodType.fromId(e.toString()))
          .whereType<MoodType>()
          .toList(),
      updatedAt: rawUpdated != null ? DateTime.tryParse(rawUpdated) : null,
    );
  }

  factory DiaryEntry.fromJson(String source) {
    final decoded = jsonDecode(source);
    if (decoded is Map<String, dynamic>) {
      return DiaryEntry.fromMap(decoded);
    }
    return DiaryEntry(
      id: 'entry_${DateTime.now().microsecondsSinceEpoch}',
      date: DateTime.now(),
      title: '',
    );
  }
}
