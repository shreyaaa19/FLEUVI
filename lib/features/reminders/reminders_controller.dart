import 'package:flutter/foundation.dart';

import '../../data/models/daily_log_entry.dart';
import '../../data/models/menstrual_product.dart';
import '../../data/models/reminder_settings.dart';
import '../../data/models/user_profile.dart';
import '../../data/repositories/reminder_repository.dart';
import '../../data/services/notification_client.dart';
import '../../data/services/reminder_scheduler.dart';
import '../cycle/cycle_calculator.dart';

/// Manages reminder settings, product selection, live Android scheduling,
/// snoozing, skipping, and marking pad/care reminders as completed.
class RemindersController extends ChangeNotifier {
  RemindersController({
    required this._repository,
    required this._notificationClient,
    UserProfile? initialProfile,
    DateTime Function()? clock,
  })  : _scheduler = ReminderScheduler(client: _notificationClient),
        _clock = clock ?? DateTime.now,
        _settings = initialProfile != null
            ? ReminderSettings.fromOnboarding(initialProfile.reminders)
            : const ReminderSettings();

  final ReminderRepository _repository;
  final NotificationClient _notificationClient;
  final ReminderScheduler _scheduler;
  final DateTime Function() _clock;

  ReminderSettings _settings;
  ReminderSyncReport? _lastReport;
  CycleSummary _latestCycleSummary = const CycleSummary();
  bool _isLoading = true;
  bool _isSyncing = false;
  bool _permissionGranted = false;

  ReminderSettings get settings => _settings;
  ReminderSyncReport? get lastReport => _lastReport;
  bool get isLoading => _isLoading;
  bool get isSyncing => _isSyncing;
  bool get permissionGranted => _permissionGranted;

  Future<void> load({required CycleSummary cycleSummary}) async {
    _latestCycleSummary = cycleSummary;
    _isLoading = true;
    notifyListeners();

    await _notificationClient.initialize(
      onAction: _handleNotificationAction,
    );

    final stored = await _repository.loadSettings();
    if (stored != null) {
      _settings = stored;
    }

    try {
      _permissionGranted = await _notificationClient.areNotificationsAllowed();
    } catch (_) {
      _permissionGranted = false;
    }

    _isLoading = false;
    notifyListeners();

    // Gently keep scheduled alerts aligned without prompting for permission on launch.
    if (_settings.anyReminderEnabled && _permissionGranted) {
      await _syncAndPersist(requestPermission: false);
    }
  }

  Future<void> updateCycleSummary(CycleSummary cycleSummary) async {
    _latestCycleSummary = cycleSummary;
    if (_settings.anyReminderEnabled && _permissionGranted) {
      await _syncAndPersist(requestPermission: false);
    }
  }

  Future<bool> requestPermissionAndSync() async {
    _isSyncing = true;
    notifyListeners();

    try {
      _permissionGranted = await _notificationClient.requestPermission();
    } catch (_) {
      _permissionGranted = false;
    }

    await _syncAndPersist(requestPermission: false);
    return _permissionGranted;
  }

  Future<void> applySettings(
    ReminderSettings updated, {
    bool requestPermissionIfEnabling = true,
  }) async {
    final becameEnabled = updated.anyReminderEnabled && !_settings.anyReminderEnabled;
    _settings = updated;
    await _repository.saveSettings(_settings);
    await _syncAndPersist(
      requestPermission:
          requestPermissionIfEnabling && (becameEnabled || updated.anyReminderEnabled),
    );
  }

  /// Called when a user logs a period with selected menstrual products.
  Future<void> setProductsFromPeriod(List<MenstrualProduct> products) async {
    if (products.isEmpty) return;
    final hasPads = products.contains(MenstrualProduct.sanitaryPads);
    final updated = _settings.copyWith(
      selectedProducts: products,
      padIntervalHours: hasPads
          ? _settings.padFlowPace.suggestedHours
          : _settings.padIntervalHours,
    );
    _settings = updated;
    await _repository.saveSettings(_settings);
    notifyListeners();
  }

  Future<void> toggleProduct(MenstrualProduct product) async {
    final next = List<MenstrualProduct>.from(_settings.selectedProducts);
    if (next.contains(product)) {
      next.remove(product);
    } else {
      next.add(product);
    }
    var updated = _settings.copyWith(selectedProducts: next);
    if (!updated.hasSanitaryPads) {
      updated = updated.copyWith(
        padReminderEnabled: false,
        nextPadCheckAt: null,
      );
    }
    if (updated.otherSelectedProducts.isEmpty) {
      updated = updated.copyWith(
        otherProductReminderEnabled: false,
        nextOtherProductCheckAt: null,
      );
    }
    await applySettings(updated, requestPermissionIfEnabling: false);
  }

  Future<void> setPadFlowPace(PadFlowPace pace) async {
    final updated = _settings.copyWith(
      padFlowPace: pace,
      padIntervalHours: pace.suggestedHours,
    );
    await applySettings(updated, requestPermissionIfEnabling: false);
  }

  Future<void> startOrResetPadTimer({DateTime? now}) async {
    final current = now ?? DateTime.now();
    final next = current.add(Duration(hours: _settings.padIntervalHours));
    final todayKey = DailyLogEntry.formatDateKey(current);
    final updated = _settings.copyWith(
      padReminderEnabled: true,
      lastPadChangedAt: current,
      nextPadCheckAt: next,
      completedTodayDateKey: todayKey,
    );
    await applySettings(updated, requestPermissionIfEnabling: true);
  }

  Future<void> markPadChanged({DateTime? now}) async {
    final current = now ?? DateTime.now();
    final todayKey = DailyLogEntry.formatDateKey(current);
    final newCount = _settings.completedTodayDateKey == todayKey
        ? _settings.completedTodayCount + 1
        : 1;
    final next = current.add(Duration(hours: _settings.padIntervalHours));

    final updated = _settings.copyWith(
      padReminderEnabled: true,
      lastPadChangedAt: current,
      nextPadCheckAt: next,
      completedTodayCount: newCount,
      completedTodayDateKey: todayKey,
    );
    await applySettings(updated, requestPermissionIfEnabling: true);
  }

  Future<void> snoozePadReminder({int? minutes, DateTime? now}) async {
    final current = now ?? DateTime.now();
    final snooze = minutes ?? _settings.snoozeMinutes;
    final next = current.add(Duration(minutes: snooze));
    final updated = _settings.copyWith(
      padReminderEnabled: true,
      nextPadCheckAt: next,
    );
    await applySettings(updated, requestPermissionIfEnabling: true);
  }

  Future<void> skipPadReminder({DateTime? now}) async {
    final current = now ?? DateTime.now();
    final next = current.add(Duration(hours: _settings.padIntervalHours));
    final updated = _settings.copyWith(
      nextPadCheckAt: next,
    );
    await applySettings(updated, requestPermissionIfEnabling: false);
  }

  Future<void> stopPadReminder() async {
    final updated = _settings.copyWith(
      padReminderEnabled: false,
      nextPadCheckAt: null,
    );
    await applySettings(updated, requestPermissionIfEnabling: false);
  }

  Future<void> startOrResetOtherProductTimer({DateTime? now}) async {
    final current = now ?? DateTime.now();
    final next =
        current.add(Duration(hours: _settings.otherProductIntervalHours));
    final updated = _settings.copyWith(
      otherProductReminderEnabled: true,
      nextOtherProductCheckAt: next,
    );
    await applySettings(updated, requestPermissionIfEnabling: true);
  }

  Future<void> stopOtherProductReminder() async {
    final updated = _settings.copyWith(
      otherProductReminderEnabled: false,
      nextOtherProductCheckAt: null,
    );
    await applySettings(updated, requestPermissionIfEnabling: false);
  }

  Future<void> _handleNotificationAction(
    String? payload,
    String? actionId,
  ) async {
    if (payload == 'pad_check') {
      if (actionId == NotificationActionIds.markDone) {
        await markPadChanged();
      } else if (actionId == NotificationActionIds.snooze) {
        await snoozePadReminder();
      }
    } else if (payload == 'other_product_check') {
      if (actionId == NotificationActionIds.markDone) {
        await startOrResetOtherProductTimer();
      } else if (actionId == NotificationActionIds.snooze) {
        final next = DateTime.now().add(Duration(minutes: _settings.snoozeMinutes));
        await applySettings(
          _settings.copyWith(
            otherProductReminderEnabled: true,
            nextOtherProductCheckAt: next,
          ),
          requestPermissionIfEnabling: false,
        );
      }
    } else if (actionId == NotificationActionIds.markDone) {
      final todayKey = DailyLogEntry.formatDateKey(DateTime.now());
      final newCount = _settings.completedTodayDateKey == todayKey
          ? _settings.completedTodayCount + 1
          : 1;
      _settings = _settings.copyWith(
        completedTodayCount: newCount,
        completedTodayDateKey: todayKey,
      );
      await _repository.saveSettings(_settings);
      notifyListeners();
    }
  }

  Future<void> _syncAndPersist({required bool requestPermission}) async {
    _isSyncing = true;
    notifyListeners();

    final report = await _scheduler.syncAll(
      settings: _settings,
      cycleSummary: _latestCycleSummary,
      now: _clock(),
      requestPermissionIfNeeded: requestPermission,
    );

    _permissionGranted = report.permissionGranted;
    _lastReport = report;
    _settings = _settings.copyWith(
      nextPadCheckAt: report.effectivePadCheckAt,
      nextOtherProductCheckAt: report.effectiveOtherCheckAt,
    );
    await _repository.saveSettings(_settings);

    _isSyncing = false;
    notifyListeners();
  }
}
