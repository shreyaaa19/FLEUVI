import '../../features/cycle/cycle_calculator.dart';
import '../models/reminder_settings.dart';
import 'notification_client.dart';
import 'quiet_hours_helper.dart';

/// Fixed notification IDs so reminders can be cleanly updated or cancelled.
class ReminderIds {
  ReminderIds._();

  static const int periodBefore = 1001;
  static const int periodOnDay = 1002;
  static const int padCheck = 2001;
  static const int otherProductCheck = 2002;
  static const int water = 3001;
  static const int morningHygiene = 3002;
  static const int meal = 3003;
  static const int nightHygiene = 3004;
  static const int sleep = 3005;

  static const List<int> all = [
    periodBefore,
    periodOnDay,
    padCheck,
    otherProductCheck,
    water,
    morningHygiene,
    meal,
    nightHygiene,
    sleep,
  ];
}

/// Honest outcome report returned after attempting to sync notifications.
class ReminderSyncReport {
  const ReminderSyncReport({
    required this.permissionGranted,
    required this.scheduledIds,
    required this.notes,
    this.adjustedForQuietHours = false,
    this.effectivePadCheckAt,
    this.effectiveOtherCheckAt,
    this.hasError = false,
  });

  final bool permissionGranted;
  final Set<int> scheduledIds;
  final List<String> notes;
  final bool adjustedForQuietHours;
  final DateTime? effectivePadCheckAt;
  final DateTime? effectiveOtherCheckAt;
  final bool hasError;

  int get scheduledCount => scheduledIds.length;
}

/// Honest, testable notification scheduling engine for FLEUVI.
/// Never claims a reminder is scheduled unless the OS scheduling call succeeds.
class ReminderScheduler {
  ReminderScheduler({required this._client});

  final NotificationClient _client;

  static const String _periodChannelId = 'fleuvi_period_alerts';
  static const String _periodChannelName = 'Period Alerts';
  static const String _productChannelId = 'fleuvi_product_care';
  static const String _productChannelName = 'Product Care Checks';
  static const String _dailyChannelId = 'fleuvi_daily_care';
  static const String _dailyChannelName = 'Daily Care Reminders';

  Future<ReminderSyncReport> syncAll({
    required ReminderSettings settings,
    required CycleSummary cycleSummary,
    DateTime? now,
    bool requestPermissionIfNeeded = false,
  }) async {
    final currentTime = now ?? DateTime.now();
    final notes = <String>[];
    final scheduledIds = <int>{};
    bool adjustedForQuiet = false;
    DateTime? effectivePadAt = settings.nextPadCheckAt;
    DateTime? effectiveOtherAt = settings.nextOtherProductCheckAt;

    // If nothing is enabled, cleanly cancel all known FLEUVI reminders.
    if (!settings.anyReminderEnabled) {
      for (final id in ReminderIds.all) {
        try {
          await _client.cancel(id);
        } catch (_) {}
      }
      final allowed = await _safeCheckPermission();
      return ReminderSyncReport(
        permissionGranted: allowed,
        scheduledIds: const {},
        notes: const ['All reminders are currently turned off.'],
        effectivePadCheckAt: null,
        effectiveOtherCheckAt: null,
      );
    }

    bool allowed = await _safeCheckPermission();
    if (!allowed && requestPermissionIfNeeded) {
      try {
        allowed = await _client.requestPermission();
      } catch (_) {
        allowed = false;
      }
    }

    if (!allowed) {
      return const ReminderSyncReport(
        permissionGranted: false,
        scheduledIds: {},
        notes: [
          'Notification permission is not granted yet — no reminders are scheduled.',
        ],
        hasError: false,
      );
    }

    // Helper that cancels disabled reminders and tracks real errors honestly.
    Future<void> cancelQuietly(int id) async {
      try {
        await _client.cancel(id);
      } catch (_) {}
    }

    bool hasError = false;
    final discreet = settings.discreetMode;

    // 1. Period alerts (strictly from real estimated next period window)
    final estWindow = cycleSummary.estimatedNextPeriodWindow;
    DateTime? estCenterDate;
    if (estWindow != null) {
      final midOffset =
          (estWindow.end.difference(estWindow.start).inDays / 2).round();
      estCenterDate = estWindow.start.add(Duration(days: midOffset));
    }

    if (settings.periodBeforeEnabled && estCenterDate != null) {
      final rawTarget = DateTime(
        estCenterDate.year,
        estCenterDate.month,
        estCenterDate.day,
        settings.periodAlertHour,
        settings.periodAlertMinute,
      ).subtract(Duration(days: settings.periodDaysBefore));

      if (rawTarget.isAfter(currentTime)) {
        final adjusted = QuietHoursHelper.adjustIfNeeded(rawTarget, settings);
        if (adjusted.wasAdjusted) adjustedForQuiet = true;
        try {
          await _client.scheduleOnce(
            id: ReminderIds.periodBefore,
            title: discreet ? 'FLEUVI check-in' : 'Estimated period approaching',
            body: discreet
                ? 'Take a gentle moment to check your calendar.'
                : 'Your next period may begin soon (estimate only — cycles can vary).',
            scheduledAt: adjusted.scheduledAt,
            channelId: _periodChannelId,
            channelName: _periodChannelName,
            payload: 'period_before',
          );
          scheduledIds.add(ReminderIds.periodBefore);
        } catch (_) {
          hasError = true;
          notes.add('Could not schedule the upcoming period alert.');
        }
      } else {
        await cancelQuietly(ReminderIds.periodBefore);
        notes.add('Upcoming period alert date has already passed.');
      }
    } else {
      await cancelQuietly(ReminderIds.periodBefore);
      if (settings.periodBeforeEnabled && estCenterDate == null) {
        notes.add(
          'Period alert not scheduled yet — log a period first to get an estimate.',
        );
      }
    }

    if (settings.periodOnDayEnabled && estCenterDate != null) {
      final rawTarget = DateTime(
        estCenterDate.year,
        estCenterDate.month,
        estCenterDate.day,
        settings.periodAlertHour,
        settings.periodAlertMinute,
      );

      if (rawTarget.isAfter(currentTime)) {
        final adjusted = QuietHoursHelper.adjustIfNeeded(rawTarget, settings);
        if (adjusted.wasAdjusted) adjustedForQuiet = true;
        try {
          await _client.scheduleOnce(
            id: ReminderIds.periodOnDay,
            title: discreet ? 'FLEUVI check-in' : 'Estimated period day',
            body: discreet
                ? 'Open FLEUVI for your daily check-in.'
                : 'Today is around your estimated period start (estimate only).',
            scheduledAt: adjusted.scheduledAt,
            channelId: _periodChannelId,
            channelName: _periodChannelName,
            payload: 'period_on_day',
          );
          scheduledIds.add(ReminderIds.periodOnDay);
        } catch (_) {
          hasError = true;
          notes.add('Could not schedule the estimated period day alert.');
        }
      } else {
        await cancelQuietly(ReminderIds.periodOnDay);
      }
    } else {
      await cancelQuietly(ReminderIds.periodOnDay);
      if (settings.periodOnDayEnabled && estCenterDate == null) {
        notes.add(
          'Period day alert not scheduled yet — log a period first to get an estimate.',
        );
      }
    }

    // 2. Sanitary pad check reminder (one-shot, shifts past quiet hours!)
    if (settings.padReminderEnabled &&
        settings.hasSanitaryPads &&
        settings.nextPadCheckAt != null) {
      final candidate = settings.nextPadCheckAt!.isAfter(currentTime)
          ? settings.nextPadCheckAt!
          : currentTime.add(Duration(hours: settings.padIntervalHours));
      final adjusted = QuietHoursHelper.adjustIfNeeded(candidate, settings);
      if (adjusted.wasAdjusted) adjustedForQuiet = true;
      effectivePadAt = adjusted.scheduledAt;

      try {
        await _client.scheduleOnce(
          id: ReminderIds.padCheck,
          title: discreet ? 'FLEUVI self-care check' : 'Pad check reminder',
          body: discreet
              ? 'Time for a quick check-in whenever convenient.'
              : 'Check if your pad needs changing — change sooner if wet, saturated, or uncomfortable.',
          scheduledAt: adjusted.scheduledAt,
          channelId: _productChannelId,
          channelName: _productChannelName,
          payload: 'pad_check',
          includeCheckActions: true,
        );
        scheduledIds.add(ReminderIds.padCheck);
      } catch (_) {
        hasError = true;
        effectivePadAt = null;
        notes.add('Could not schedule the pad check reminder.');
      }
    } else {
      effectivePadAt = null;
      await cancelQuietly(ReminderIds.padCheck);
    }

    // 3. Other product check reminder
    if (settings.otherProductReminderEnabled &&
        settings.otherSelectedProducts.isNotEmpty &&
        settings.nextOtherProductCheckAt != null) {
      final candidate = settings.nextOtherProductCheckAt!.isAfter(currentTime)
          ? settings.nextOtherProductCheckAt!
          : currentTime
              .add(Duration(hours: settings.otherProductIntervalHours));
      final adjusted = QuietHoursHelper.adjustIfNeeded(candidate, settings);
      if (adjusted.wasAdjusted) adjustedForQuiet = true;
      effectiveOtherAt = adjusted.scheduledAt;

      final productLabel = settings.otherSelectedProducts.first.label;
      try {
        await _client.scheduleOnce(
          id: ReminderIds.otherProductCheck,
          title: discreet ? 'FLEUVI self-care check' : '$productLabel check',
          body: discreet
              ? 'Time for a gentle care check-in.'
              : 'Check or refresh your $productLabel following its hygiene guidelines.',
          scheduledAt: adjusted.scheduledAt,
          channelId: _productChannelId,
          channelName: _productChannelName,
          payload: 'other_product_check',
          includeCheckActions: true,
        );
        scheduledIds.add(ReminderIds.otherProductCheck);
      } catch (_) {
        hasError = true;
        effectiveOtherAt = null;
        notes.add('Could not schedule the product check reminder.');
      }
    } else {
      effectiveOtherAt = null;
      await cancelQuietly(ReminderIds.otherProductCheck);
    }

    // 4. Daily care reminders
    Future<void> syncDaily({
      required bool enabled,
      required int id,
      required int hour,
      required int minute,
      required String title,
      required String body,
      required String payload,
      required String errorLabel,
    }) async {
      if (!enabled) {
        await cancelQuietly(id);
        return;
      }
      final probe = DateTime(
        currentTime.year,
        currentTime.month,
        currentTime.day,
        hour,
        minute,
      );
      if (QuietHoursHelper.isInsideQuietHours(probe, settings)) {
        notes.add('$errorLabel falls inside your quiet hours.');
      }
      try {
        await _client.scheduleDaily(
          id: id,
          title: title,
          body: body,
          hour: hour,
          minute: minute,
          channelId: _dailyChannelId,
          channelName: _dailyChannelName,
          payload: payload,
          includeCheckActions: true,
        );
        scheduledIds.add(id);
      } catch (_) {
        hasError = true;
        notes.add('Could not schedule $errorLabel.');
      }
    }

    await syncDaily(
      enabled: settings.waterReminderEnabled,
      id: ReminderIds.water,
      hour: settings.waterReminderHour,
      minute: settings.waterReminderMinute,
      title: discreet ? 'FLEUVI gentle pause' : 'Hydration reminder',
      body: 'Take a slow sip of water and care for yourself.',
      payload: 'water',
      errorLabel: 'water reminder',
    );
    await syncDaily(
      enabled: settings.morningHygieneEnabled,
      id: ReminderIds.morningHygiene,
      hour: settings.morningHygieneHour,
      minute: settings.morningHygieneMinute,
      title: discreet ? 'FLEUVI morning check-in' : 'Morning hygiene care',
      body: discreet
          ? 'Start your morning with a gentle self-care moment.'
          : 'A gentle morning freshen-up and comfort check.',
      payload: 'morning_hygiene',
      errorLabel: 'morning hygiene reminder',
    );
    await syncDaily(
      enabled: settings.mealReminderEnabled,
      id: ReminderIds.meal,
      hour: settings.mealReminderHour,
      minute: settings.mealReminderMinute,
      title: discreet ? 'FLEUVI gentle pause' : 'Meal & nourishment reminder',
      body: 'Remember to pause for a comforting meal or snack.',
      payload: 'meal',
      errorLabel: 'meal reminder',
    );
    await syncDaily(
      enabled: settings.nightHygieneEnabled,
      id: ReminderIds.nightHygiene,
      hour: settings.nightHygieneHour,
      minute: settings.nightHygieneMinute,
      title: discreet ? 'FLEUVI evening check-in' : 'Night-time hygiene care',
      body: discreet
          ? 'Take a calm moment to get comfortable for the night.'
          : 'Freshen up and get comfortable before bedtime.',
      payload: 'night_hygiene',
      errorLabel: 'night-time hygiene reminder',
    );
    await syncDaily(
      enabled: settings.sleepReminderEnabled,
      id: ReminderIds.sleep,
      hour: settings.sleepReminderHour,
      minute: settings.sleepReminderMinute,
      title: discreet ? 'FLEUVI rest reminder' : 'Sleep & rest reminder',
      body: 'Wind down softly and give your body restful sleep.',
      payload: 'sleep',
      errorLabel: 'sleep reminder',
    );

    if (adjustedForQuiet) {
      notes.add(
        'One or more check reminders were shifted past your quiet hours.',
      );
    }

    return ReminderSyncReport(
      permissionGranted: true,
      scheduledIds: scheduledIds,
      notes: notes,
      adjustedForQuietHours: adjustedForQuiet,
      effectivePadCheckAt: effectivePadAt,
      effectiveOtherCheckAt: effectiveOtherAt,
      hasError: hasError,
    );
  }

  Future<bool> _safeCheckPermission() async {
    try {
      return await _client.areNotificationsAllowed();
    } catch (_) {
      return false;
    }
  }
}
