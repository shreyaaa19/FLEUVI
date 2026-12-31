import '../models/reminder_settings.dart';

/// Result of checking a timestamp against the user's quiet hours.
class QuietHoursAdjustment {
  const QuietHoursAdjustment({
    required this.scheduledAt,
    required this.wasAdjusted,
  });

  final DateTime scheduledAt;
  final bool wasAdjusted;
}

/// Pure helper for overnight and same-day quiet hours logic.
class QuietHoursHelper {
  QuietHoursHelper._();

  static bool isInsideQuietHours(DateTime dateTime, ReminderSettings settings) {
    if (!settings.quietHoursEnabled) return false;
    final current = dateTime.hour * 60 + dateTime.minute;
    final start = settings.quietStartHour * 60 + settings.quietStartMinute;
    final end = settings.quietEndHour * 60 + settings.quietEndMinute;

    if (start == end) return false;

    if (start < end) {
      // Same-day window (e.g., 13:00 -> 15:00)
      return current >= start && current < end;
    }

    // Overnight window (e.g., 22:30 -> 07:00)
    return current >= start || current < end;
  }

  /// Shifts a one-shot reminder timestamp to the end of quiet hours if it lands
  /// inside the quiet window.
  static QuietHoursAdjustment adjustIfNeeded(
    DateTime candidate,
    ReminderSettings settings,
  ) {
    if (!isInsideQuietHours(candidate, settings)) {
      return QuietHoursAdjustment(scheduledAt: candidate, wasAdjusted: false);
    }

    final endMinutes = settings.quietEndHour * 60 + settings.quietEndMinute;
    final candidateMinutes = candidate.hour * 60 + candidate.minute;

    var adjusted = DateTime(
      candidate.year,
      candidate.month,
      candidate.day,
      settings.quietEndHour,
      settings.quietEndMinute,
    );

    if (candidateMinutes >= endMinutes || !adjusted.isAfter(candidate)) {
      adjusted = adjusted.add(const Duration(days: 1));
    }

    return QuietHoursAdjustment(scheduledAt: adjusted, wasAdjusted: true);
  }
}
