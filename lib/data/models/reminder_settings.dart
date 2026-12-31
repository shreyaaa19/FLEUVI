import 'dart:convert';

import 'package:flutter/material.dart';

import 'menstrual_product.dart';
import 'user_profile.dart';

/// Full customizable reminder settings saved privately on the device.
class ReminderSettings {
  const ReminderSettings({
    // 1. Period alerts (based on estimated period date)
    this.periodBeforeEnabled = false,
    this.periodDaysBefore = 2,
    this.periodOnDayEnabled = false,
    this.periodAlertHour = 9,
    this.periodAlertMinute = 0,

    // 2. Menstrual product & sanitary pad reminders
    this.selectedProducts = const [],
    this.padFlowPace = PadFlowPace.medium,
    this.padReminderEnabled = false,
    this.padIntervalHours = 4,
    this.nextPadCheckAt,
    this.lastPadChangedAt,
    this.otherProductReminderEnabled = false,
    this.otherProductIntervalHours = 8,
    this.nextOtherProductCheckAt,

    // 3. Daily care reminders
    this.waterReminderEnabled = false,
    this.waterReminderHour = 11,
    this.waterReminderMinute = 0,
    this.morningHygieneEnabled = false,
    this.morningHygieneHour = 8,
    this.morningHygieneMinute = 0,
    this.mealReminderEnabled = false,
    this.mealReminderHour = 13,
    this.mealReminderMinute = 0,
    this.nightHygieneEnabled = false,
    this.nightHygieneHour = 21,
    this.nightHygieneMinute = 0,
    this.sleepReminderEnabled = false,
    this.sleepReminderHour = 22,
    this.sleepReminderMinute = 30,

    // 4. Smart controls
    this.quietHoursEnabled = true,
    this.quietStartHour = 22,
    this.quietStartMinute = 30,
    this.quietEndHour = 7,
    this.quietEndMinute = 0,
    this.discreetMode = true,
    this.snoozeMinutes = 30,
    this.completedTodayCount = 0,
    this.completedTodayDateKey,
  });

  // Period notifications
  final bool periodBeforeEnabled;
  final int periodDaysBefore;
  final bool periodOnDayEnabled;
  final int periodAlertHour;
  final int periodAlertMinute;

  // Menstrual products & changing reminders
  final List<MenstrualProduct> selectedProducts;
  final PadFlowPace padFlowPace;
  final bool padReminderEnabled;
  final int padIntervalHours;
  final DateTime? nextPadCheckAt;
  final DateTime? lastPadChangedAt;
  final bool otherProductReminderEnabled;
  final int otherProductIntervalHours;
  final DateTime? nextOtherProductCheckAt;

  // Daily care reminders
  final bool waterReminderEnabled;
  final int waterReminderHour;
  final int waterReminderMinute;
  final bool morningHygieneEnabled;
  final int morningHygieneHour;
  final int morningHygieneMinute;
  final bool mealReminderEnabled;
  final int mealReminderHour;
  final int mealReminderMinute;
  final bool nightHygieneEnabled;
  final int nightHygieneHour;
  final int nightHygieneMinute;
  final bool sleepReminderEnabled;
  final int sleepReminderHour;
  final int sleepReminderMinute;

  // Smart controls
  final bool quietHoursEnabled;
  final int quietStartHour;
  final int quietStartMinute;
  final int quietEndHour;
  final int quietEndMinute;
  final bool discreetMode;
  final int snoozeMinutes;
  final int completedTodayCount;
  final String? completedTodayDateKey;

  bool get hasSanitaryPads =>
      selectedProducts.contains(MenstrualProduct.sanitaryPads);

  List<MenstrualProduct> get otherSelectedProducts => selectedProducts
      .where((p) => p != MenstrualProduct.sanitaryPads)
      .toList();

  TimeOfDay get periodAlertTime =>
      TimeOfDay(hour: periodAlertHour, minute: periodAlertMinute);
  TimeOfDay get waterTime =>
      TimeOfDay(hour: waterReminderHour, minute: waterReminderMinute);
  TimeOfDay get morningHygieneTime =>
      TimeOfDay(hour: morningHygieneHour, minute: morningHygieneMinute);
  TimeOfDay get mealTime =>
      TimeOfDay(hour: mealReminderHour, minute: mealReminderMinute);
  TimeOfDay get nightHygieneTime =>
      TimeOfDay(hour: nightHygieneHour, minute: nightHygieneMinute);
  TimeOfDay get sleepTime =>
      TimeOfDay(hour: sleepReminderHour, minute: sleepReminderMinute);
  TimeOfDay get quietStartTime =>
      TimeOfDay(hour: quietStartHour, minute: quietStartMinute);
  TimeOfDay get quietEndTime =>
      TimeOfDay(hour: quietEndHour, minute: quietEndMinute);

  bool get anyReminderEnabled =>
      periodBeforeEnabled ||
      periodOnDayEnabled ||
      (padReminderEnabled && hasSanitaryPads) ||
      (otherProductReminderEnabled && otherSelectedProducts.isNotEmpty) ||
      waterReminderEnabled ||
      morningHygieneEnabled ||
      mealReminderEnabled ||
      nightHygieneEnabled ||
      sleepReminderEnabled;

  /// Creates initial reminder settings seeded gently from Phase 2 onboarding choices.
  factory ReminderSettings.fromOnboarding(ReminderPreferences prefs) {
    return ReminderSettings(
      periodBeforeEnabled: prefs.periodNotificationsEnabled &&
          prefs.periodDaysBefore > 0,
      periodDaysBefore: prefs.periodDaysBefore > 0 ? prefs.periodDaysBefore : 2,
      periodOnDayEnabled: prefs.periodNotificationsEnabled,
      morningHygieneEnabled: prefs.morningCareEnabled,
      morningHygieneHour: prefs.morningCareHour,
      morningHygieneMinute: prefs.morningCareMinute,
      nightHygieneEnabled: prefs.nightCareEnabled,
      nightHygieneHour: prefs.nightCareHour,
      nightHygieneMinute: prefs.nightCareMinute,
      discreetMode: prefs.discreetMode,
    );
  }

  ReminderSettings copyWith({
    bool? periodBeforeEnabled,
    int? periodDaysBefore,
    bool? periodOnDayEnabled,
    int? periodAlertHour,
    int? periodAlertMinute,
    List<MenstrualProduct>? selectedProducts,
    PadFlowPace? padFlowPace,
    bool? padReminderEnabled,
    int? padIntervalHours,
    Object? nextPadCheckAt = _unset,
    Object? lastPadChangedAt = _unset,
    bool? otherProductReminderEnabled,
    int? otherProductIntervalHours,
    Object? nextOtherProductCheckAt = _unset,
    bool? waterReminderEnabled,
    int? waterReminderHour,
    int? waterReminderMinute,
    bool? morningHygieneEnabled,
    int? morningHygieneHour,
    int? morningHygieneMinute,
    bool? mealReminderEnabled,
    int? mealReminderHour,
    int? mealReminderMinute,
    bool? nightHygieneEnabled,
    int? nightHygieneHour,
    int? nightHygieneMinute,
    bool? sleepReminderEnabled,
    int? sleepReminderHour,
    int? sleepReminderMinute,
    bool? quietHoursEnabled,
    int? quietStartHour,
    int? quietStartMinute,
    int? quietEndHour,
    int? quietEndMinute,
    bool? discreetMode,
    int? snoozeMinutes,
    int? completedTodayCount,
    Object? completedTodayDateKey = _unset,
  }) {
    return ReminderSettings(
      periodBeforeEnabled: periodBeforeEnabled ?? this.periodBeforeEnabled,
      periodDaysBefore: periodDaysBefore ?? this.periodDaysBefore,
      periodOnDayEnabled: periodOnDayEnabled ?? this.periodOnDayEnabled,
      periodAlertHour: periodAlertHour ?? this.periodAlertHour,
      periodAlertMinute: periodAlertMinute ?? this.periodAlertMinute,
      selectedProducts: selectedProducts ?? this.selectedProducts,
      padFlowPace: padFlowPace ?? this.padFlowPace,
      padReminderEnabled: padReminderEnabled ?? this.padReminderEnabled,
      padIntervalHours: padIntervalHours ?? this.padIntervalHours,
      nextPadCheckAt: identical(nextPadCheckAt, _unset)
          ? this.nextPadCheckAt
          : nextPadCheckAt as DateTime?,
      lastPadChangedAt: identical(lastPadChangedAt, _unset)
          ? this.lastPadChangedAt
          : lastPadChangedAt as DateTime?,
      otherProductReminderEnabled:
          otherProductReminderEnabled ?? this.otherProductReminderEnabled,
      otherProductIntervalHours:
          otherProductIntervalHours ?? this.otherProductIntervalHours,
      nextOtherProductCheckAt: identical(nextOtherProductCheckAt, _unset)
          ? this.nextOtherProductCheckAt
          : nextOtherProductCheckAt as DateTime?,
      waterReminderEnabled: waterReminderEnabled ?? this.waterReminderEnabled,
      waterReminderHour: waterReminderHour ?? this.waterReminderHour,
      waterReminderMinute: waterReminderMinute ?? this.waterReminderMinute,
      morningHygieneEnabled:
          morningHygieneEnabled ?? this.morningHygieneEnabled,
      morningHygieneHour: morningHygieneHour ?? this.morningHygieneHour,
      morningHygieneMinute: morningHygieneMinute ?? this.morningHygieneMinute,
      mealReminderEnabled: mealReminderEnabled ?? this.mealReminderEnabled,
      mealReminderHour: mealReminderHour ?? this.mealReminderHour,
      mealReminderMinute: mealReminderMinute ?? this.mealReminderMinute,
      nightHygieneEnabled: nightHygieneEnabled ?? this.nightHygieneEnabled,
      nightHygieneHour: nightHygieneHour ?? this.nightHygieneHour,
      nightHygieneMinute: nightHygieneMinute ?? this.nightHygieneMinute,
      sleepReminderEnabled: sleepReminderEnabled ?? this.sleepReminderEnabled,
      sleepReminderHour: sleepReminderHour ?? this.sleepReminderHour,
      sleepReminderMinute: sleepReminderMinute ?? this.sleepReminderMinute,
      quietHoursEnabled: quietHoursEnabled ?? this.quietHoursEnabled,
      quietStartHour: quietStartHour ?? this.quietStartHour,
      quietStartMinute: quietStartMinute ?? this.quietStartMinute,
      quietEndHour: quietEndHour ?? this.quietEndHour,
      quietEndMinute: quietEndMinute ?? this.quietEndMinute,
      discreetMode: discreetMode ?? this.discreetMode,
      snoozeMinutes: snoozeMinutes ?? this.snoozeMinutes,
      completedTodayCount: completedTodayCount ?? this.completedTodayCount,
      completedTodayDateKey: identical(completedTodayDateKey, _unset)
          ? this.completedTodayDateKey
          : completedTodayDateKey as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'periodBeforeEnabled': periodBeforeEnabled,
      'periodDaysBefore': periodDaysBefore,
      'periodOnDayEnabled': periodOnDayEnabled,
      'periodAlertHour': periodAlertHour,
      'periodAlertMinute': periodAlertMinute,
      'selectedProducts': selectedProducts.map((p) => p.id).toList(),
      'padFlowPace': padFlowPace.id,
      'padReminderEnabled': padReminderEnabled,
      'padIntervalHours': padIntervalHours,
      'nextPadCheckAt': nextPadCheckAt?.toIso8601String(),
      'lastPadChangedAt': lastPadChangedAt?.toIso8601String(),
      'otherProductReminderEnabled': otherProductReminderEnabled,
      'otherProductIntervalHours': otherProductIntervalHours,
      'nextOtherProductCheckAt': nextOtherProductCheckAt?.toIso8601String(),
      'waterReminderEnabled': waterReminderEnabled,
      'waterReminderHour': waterReminderHour,
      'waterReminderMinute': waterReminderMinute,
      'morningHygieneEnabled': morningHygieneEnabled,
      'morningHygieneHour': morningHygieneHour,
      'morningHygieneMinute': morningHygieneMinute,
      'mealReminderEnabled': mealReminderEnabled,
      'mealReminderHour': mealReminderHour,
      'mealReminderMinute': mealReminderMinute,
      'nightHygieneEnabled': nightHygieneEnabled,
      'nightHygieneHour': nightHygieneHour,
      'nightHygieneMinute': nightHygieneMinute,
      'sleepReminderEnabled': sleepReminderEnabled,
      'sleepReminderHour': sleepReminderHour,
      'sleepReminderMinute': sleepReminderMinute,
      'quietHoursEnabled': quietHoursEnabled,
      'quietStartHour': quietStartHour,
      'quietStartMinute': quietStartMinute,
      'quietEndHour': quietEndHour,
      'quietEndMinute': quietEndMinute,
      'discreetMode': discreetMode,
      'snoozeMinutes': snoozeMinutes,
      'completedTodayCount': completedTodayCount,
      'completedTodayDateKey': completedTodayDateKey,
    };
  }

  String toJson() => jsonEncode(toMap());

  factory ReminderSettings.fromMap(Map<String, dynamic> map) {
    final rawProducts = (map['selectedProducts'] as List<dynamic>?) ?? const [];
    final rawNextPad = map['nextPadCheckAt'] as String?;
    final rawLastPad = map['lastPadChangedAt'] as String?;
    final rawNextOther = map['nextOtherProductCheckAt'] as String?;

    return ReminderSettings(
      periodBeforeEnabled: map['periodBeforeEnabled'] as bool? ?? false,
      periodDaysBefore: (map['periodDaysBefore'] as num?)?.toInt() ?? 2,
      periodOnDayEnabled: map['periodOnDayEnabled'] as bool? ?? false,
      periodAlertHour: (map['periodAlertHour'] as num?)?.toInt() ?? 9,
      periodAlertMinute: (map['periodAlertMinute'] as num?)?.toInt() ?? 0,
      selectedProducts: rawProducts
          .map((e) => MenstrualProduct.fromId(e.toString()))
          .whereType<MenstrualProduct>()
          .toList(),
      padFlowPace: PadFlowPace.fromId(map['padFlowPace'] as String?),
      padReminderEnabled: map['padReminderEnabled'] as bool? ?? false,
      padIntervalHours:
          ((map['padIntervalHours'] as num?)?.toInt() ?? 4).clamp(2, 6),
      nextPadCheckAt: rawNextPad != null ? DateTime.tryParse(rawNextPad) : null,
      lastPadChangedAt:
          rawLastPad != null ? DateTime.tryParse(rawLastPad) : null,
      otherProductReminderEnabled:
          map['otherProductReminderEnabled'] as bool? ?? false,
      otherProductIntervalHours:
          ((map['otherProductIntervalHours'] as num?)?.toInt() ?? 8)
              .clamp(2, 12),
      nextOtherProductCheckAt:
          rawNextOther != null ? DateTime.tryParse(rawNextOther) : null,
      waterReminderEnabled: map['waterReminderEnabled'] as bool? ?? false,
      waterReminderHour: (map['waterReminderHour'] as num?)?.toInt() ?? 11,
      waterReminderMinute: (map['waterReminderMinute'] as num?)?.toInt() ?? 0,
      morningHygieneEnabled: map['morningHygieneEnabled'] as bool? ?? false,
      morningHygieneHour: (map['morningHygieneHour'] as num?)?.toInt() ?? 8,
      morningHygieneMinute: (map['morningHygieneMinute'] as num?)?.toInt() ?? 0,
      mealReminderEnabled: map['mealReminderEnabled'] as bool? ?? false,
      mealReminderHour: (map['mealReminderHour'] as num?)?.toInt() ?? 13,
      mealReminderMinute: (map['mealReminderMinute'] as num?)?.toInt() ?? 0,
      nightHygieneEnabled: map['nightHygieneEnabled'] as bool? ?? false,
      nightHygieneHour: (map['nightHygieneHour'] as num?)?.toInt() ?? 21,
      nightHygieneMinute: (map['nightHygieneMinute'] as num?)?.toInt() ?? 0,
      sleepReminderEnabled: map['sleepReminderEnabled'] as bool? ?? false,
      sleepReminderHour: (map['sleepReminderHour'] as num?)?.toInt() ?? 22,
      sleepReminderMinute: (map['sleepReminderMinute'] as num?)?.toInt() ?? 30,
      quietHoursEnabled: map['quietHoursEnabled'] as bool? ?? true,
      quietStartHour: (map['quietStartHour'] as num?)?.toInt() ?? 22,
      quietStartMinute: (map['quietStartMinute'] as num?)?.toInt() ?? 30,
      quietEndHour: (map['quietEndHour'] as num?)?.toInt() ?? 7,
      quietEndMinute: (map['quietEndMinute'] as num?)?.toInt() ?? 0,
      discreetMode: map['discreetMode'] as bool? ?? true,
      snoozeMinutes: ((map['snoozeMinutes'] as num?)?.toInt() ?? 30).clamp(5, 120),
      completedTodayCount: (map['completedTodayCount'] as num?)?.toInt() ?? 0,
      completedTodayDateKey: map['completedTodayDateKey'] as String?,
    );
  }

  factory ReminderSettings.fromJson(String source) {
    final decoded = jsonDecode(source);
    if (decoded is Map<String, dynamic>) {
      return ReminderSettings.fromMap(decoded);
    }
    return const ReminderSettings();
  }
}

const Object _unset = Object();
