import 'dart:convert';

import 'package:flutter/material.dart';

/// All goals a user can optionally select during onboarding.
enum PeriodGoal {
  trackPeriods(
    id: 'track_periods',
    label: 'Track my periods',
    subtitle: 'Log dates and flow gently in one place',
    icon: Icons.calendar_month_outlined,
  ),
  manageReminders(
    id: 'manage_reminders',
    label: 'Manage period reminders',
    subtitle: 'Prepare calmly ahead of time',
    icon: Icons.notifications_none_rounded,
  ),
  understandSymptoms(
    id: 'understand_symptoms',
    label: 'Understand my symptoms',
    subtitle: 'Notice pain, mood, and body patterns',
    icon: Icons.favorite_outline_rounded,
  ),
  improveHygiene(
    id: 'improve_hygiene',
    label: 'Improve menstrual hygiene',
    subtitle: 'Simple, practical everyday care habits',
    icon: Icons.clean_hands_outlined,
  ),
  improveWellness(
    id: 'improve_wellness',
    label: 'Improve daily wellness',
    subtitle: 'Hydration, comfort foods, and gentle rest',
    icon: Icons.spa_outlined,
  );

  const PeriodGoal({
    required this.id,
    required this.label,
    required this.subtitle,
    required this.icon,
  });

  final String id;
  final String label;
  final String subtitle;
  final IconData icon;

  static PeriodGoal? fromId(String id) {
    for (final goal in PeriodGoal.values) {
      if (goal.id == id) return goal;
    }
    return null;
  }
}

/// Customizable reminder preferences saved locally on the device.
/// Actual live OS notifications will be wired in Phase 5.
class ReminderPreferences {
  const ReminderPreferences({
    this.periodNotificationsEnabled = false,
    this.periodDaysBefore = 2,
    this.morningCareEnabled = false,
    this.morningCareHour = 8,
    this.morningCareMinute = 30,
    this.nightCareEnabled = false,
    this.nightCareHour = 21,
    this.nightCareMinute = 30,
    this.discreetMode = true,
  });

  final bool periodNotificationsEnabled;
  final int periodDaysBefore;
  final bool morningCareEnabled;
  final int morningCareHour;
  final int morningCareMinute;
  final bool nightCareEnabled;
  final int nightCareHour;
  final int nightCareMinute;
  final bool discreetMode;

  TimeOfDay get morningTime =>
      TimeOfDay(hour: morningCareHour, minute: morningCareMinute);

  TimeOfDay get nightTime =>
      TimeOfDay(hour: nightCareHour, minute: nightCareMinute);

  bool get anyEnabled =>
      periodNotificationsEnabled || morningCareEnabled || nightCareEnabled;

  ReminderPreferences copyWith({
    bool? periodNotificationsEnabled,
    int? periodDaysBefore,
    bool? morningCareEnabled,
    int? morningCareHour,
    int? morningCareMinute,
    bool? nightCareEnabled,
    int? nightCareHour,
    int? nightCareMinute,
    bool? discreetMode,
  }) {
    return ReminderPreferences(
      periodNotificationsEnabled:
          periodNotificationsEnabled ?? this.periodNotificationsEnabled,
      periodDaysBefore: periodDaysBefore ?? this.periodDaysBefore,
      morningCareEnabled: morningCareEnabled ?? this.morningCareEnabled,
      morningCareHour: morningCareHour ?? this.morningCareHour,
      morningCareMinute: morningCareMinute ?? this.morningCareMinute,
      nightCareEnabled: nightCareEnabled ?? this.nightCareEnabled,
      nightCareHour: nightCareHour ?? this.nightCareHour,
      nightCareMinute: nightCareMinute ?? this.nightCareMinute,
      discreetMode: discreetMode ?? this.discreetMode,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'periodNotificationsEnabled': periodNotificationsEnabled,
      'periodDaysBefore': periodDaysBefore,
      'morningCareEnabled': morningCareEnabled,
      'morningCareHour': morningCareHour,
      'morningCareMinute': morningCareMinute,
      'nightCareEnabled': nightCareEnabled,
      'nightCareHour': nightCareHour,
      'nightCareMinute': nightCareMinute,
      'discreetMode': discreetMode,
    };
  }

  factory ReminderPreferences.fromMap(Map<String, dynamic> map) {
    return ReminderPreferences(
      periodNotificationsEnabled:
          map['periodNotificationsEnabled'] as bool? ?? false,
      periodDaysBefore: (map['periodDaysBefore'] as num?)?.toInt() ?? 2,
      morningCareEnabled: map['morningCareEnabled'] as bool? ?? false,
      morningCareHour: (map['morningCareHour'] as num?)?.toInt() ?? 8,
      morningCareMinute: (map['morningCareMinute'] as num?)?.toInt() ?? 30,
      nightCareEnabled: map['nightCareEnabled'] as bool? ?? false,
      nightCareHour: (map['nightCareHour'] as num?)?.toInt() ?? 21,
      nightCareMinute: (map['nightCareMinute'] as num?)?.toInt() ?? 30,
      discreetMode: map['discreetMode'] as bool? ?? true,
    );
  }
}

/// Private on-device profile created during FLEUVI onboarding.
/// All optional fields are nullable so users can skip anything comfortably.
class UserProfile {
  const UserProfile({
    this.preferredName,
    this.lastPeriodStartDate,
    this.averageCycleLengthDays,
    this.averagePeriodDurationDays,
    this.goals = const [],
    this.reminders = const ReminderPreferences(),
    this.onboardingCompleted = false,
  });

  final String? preferredName;
  final DateTime? lastPeriodStartDate;
  final int? averageCycleLengthDays;
  final int? averagePeriodDurationDays;
  final List<PeriodGoal> goals;
  final ReminderPreferences reminders;
  final bool onboardingCompleted;

  bool get hasPreferredName =>
      preferredName != null && preferredName!.trim().isNotEmpty;

  bool get hasAnyCycleInfo =>
      lastPeriodStartDate != null ||
      averageCycleLengthDays != null ||
      averagePeriodDurationDays != null;

  UserProfile copyWith({
    Object? preferredName = _unset,
    Object? lastPeriodStartDate = _unset,
    Object? averageCycleLengthDays = _unset,
    Object? averagePeriodDurationDays = _unset,
    List<PeriodGoal>? goals,
    ReminderPreferences? reminders,
    bool? onboardingCompleted,
  }) {
    return UserProfile(
      preferredName: identical(preferredName, _unset)
          ? this.preferredName
          : preferredName as String?,
      lastPeriodStartDate: identical(lastPeriodStartDate, _unset)
          ? this.lastPeriodStartDate
          : lastPeriodStartDate as DateTime?,
      averageCycleLengthDays: identical(averageCycleLengthDays, _unset)
          ? this.averageCycleLengthDays
          : averageCycleLengthDays as int?,
      averagePeriodDurationDays: identical(averagePeriodDurationDays, _unset)
          ? this.averagePeriodDurationDays
          : averagePeriodDurationDays as int?,
      goals: goals ?? this.goals,
      reminders: reminders ?? this.reminders,
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'preferredName': preferredName?.trim(),
      'lastPeriodStartDate': lastPeriodStartDate?.toIso8601String(),
      'averageCycleLengthDays': averageCycleLengthDays,
      'averagePeriodDurationDays': averagePeriodDurationDays,
      'goals': goals.map((g) => g.id).toList(),
      'reminders': reminders.toMap(),
      'onboardingCompleted': onboardingCompleted,
    };
  }

  String toJson() => jsonEncode(toMap());

  factory UserProfile.fromMap(Map<String, dynamic> map) {
    final rawDate = map['lastPeriodStartDate'] as String?;
    final rawGoals = (map['goals'] as List<dynamic>?) ?? const [];
    final rawReminders = map['reminders'] as Map<String, dynamic>?;

    return UserProfile(
      preferredName: map['preferredName'] as String?,
      lastPeriodStartDate: rawDate != null ? DateTime.tryParse(rawDate) : null,
      averageCycleLengthDays:
          (map['averageCycleLengthDays'] as num?)?.toInt(),
      averagePeriodDurationDays:
          (map['averagePeriodDurationDays'] as num?)?.toInt(),
      goals: rawGoals
          .map((item) => PeriodGoal.fromId(item.toString()))
          .whereType<PeriodGoal>()
          .toList(),
      reminders: rawReminders != null
          ? ReminderPreferences.fromMap(rawReminders)
          : const ReminderPreferences(),
      onboardingCompleted: map['onboardingCompleted'] as bool? ?? false,
    );
  }

  factory UserProfile.fromJson(String source) {
    final decoded = jsonDecode(source);
    if (decoded is Map<String, dynamic>) {
      return UserProfile.fromMap(decoded);
    }
    return const UserProfile();
  }
}

const Object _unset = Object();
