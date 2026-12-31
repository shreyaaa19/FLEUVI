import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

/// Action callback IDs attached to real Android notifications.
class NotificationActionIds {
  NotificationActionIds._();

  static const String markDone = 'fleuvi_action_mark_done';
  static const String snooze = 'fleuvi_action_snooze';
}

/// Callback invoked when the user taps a notification or one of its actions.
typedef NotificationActionHandler = void Function(
  String? payload,
  String? actionId,
);

/// Abstraction over platform notifications so scheduling logic can be tested cleanly.
abstract class NotificationClient {
  Future<void> initialize({NotificationActionHandler? onAction});
  Future<bool> areNotificationsAllowed();
  Future<bool> requestPermission();
  Future<void> scheduleOnce({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledAt,
    required String channelId,
    required String channelName,
    String? payload,
    bool includeCheckActions = false,
  });
  Future<void> scheduleDaily({
    required int id,
    required String title,
    required String body,
    required int hour,
    required int minute,
    required String channelId,
    required String channelName,
    String? payload,
    bool includeCheckActions = false,
  });
  Future<void> cancel(int id);
  Future<void> cancelAll();
}

/// Real Android local notification client powered by `flutter_local_notifications` 21.0.0.
class FlutterLocalNotificationClient implements NotificationClient {
  FlutterLocalNotificationClient({
    FlutterLocalNotificationsPlugin? plugin,
  }) : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;
  bool _initialized = false;

  @override
  Future<void> initialize({NotificationActionHandler? onAction}) async {
    if (kIsWeb || _initialized) return;

    tz_data.initializeTimeZones();
    _configureLocalTimezone();

    const androidSettings =
        AndroidInitializationSettings('@drawable/ic_stat_fleuvi');
    const settings = InitializationSettings(android: androidSettings);

    await _plugin.initialize(
      settings: settings,
      onDidReceiveNotificationResponse: (response) {
        onAction?.call(response.payload, response.actionId);
      },
    );

    _initialized = true;
  }

  void _configureLocalTimezone() {
    // Use the device's current UTC offset to find a matching IANA timezone
    // without needing extra native timezone plugins.
    final nowOffset = DateTime.now().timeZoneOffset;
    try {
      for (final entry in tz.timeZoneDatabase.locations.entries) {
        final locNow = tz.TZDateTime.now(entry.value);
        if (locNow.timeZoneOffset == nowOffset) {
          tz.setLocalLocation(entry.value);
          return;
        }
      }
    } catch (_) {
      // Fallback safely to UTC if lookup fails.
    }
    tz.setLocalLocation(tz.UTC);
  }

  AndroidFlutterLocalNotificationsPlugin? get _androidPlugin =>
      _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();

  @override
  Future<bool> areNotificationsAllowed() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return false;
    await initialize();
    final enabled = await _androidPlugin?.areNotificationsEnabled();
    return enabled ?? false;
  }

  @override
  Future<bool> requestPermission() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return false;
    await initialize();
    final granted = await _androidPlugin?.requestNotificationsPermission();
    return granted ?? false;
  }

  NotificationDetails _buildDetails({
    required String channelId,
    required String channelName,
    required bool includeCheckActions,
  }) {
    final actions = includeCheckActions
        ? const <AndroidNotificationAction>[
            AndroidNotificationAction(
              NotificationActionIds.markDone,
              'Mark done',
              showsUserInterface: true,
              cancelNotification: true,
            ),
            AndroidNotificationAction(
              NotificationActionIds.snooze,
              'Snooze 30m',
              showsUserInterface: true,
              cancelNotification: true,
            ),
          ]
        : const <AndroidNotificationAction>[];

    return NotificationDetails(
      android: AndroidNotificationDetails(
        channelId,
        channelName,
        channelDescription: 'Gentle offline reminders from FLEUVI',
        importance: Importance.high,
        priority: Priority.high,
        actions: actions,
      ),
    );
  }

  @override
  Future<void> scheduleOnce({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledAt,
    required String channelId,
    required String channelName,
    String? payload,
    bool includeCheckActions = false,
  }) async {
    if (kIsWeb) return;
    await initialize();
    final tzDate = tz.TZDateTime.from(scheduledAt, tz.local);
    await _plugin.zonedSchedule(
      id: id,
      title: title,
      body: body,
      scheduledDate: tzDate,
      notificationDetails: _buildDetails(
        channelId: channelId,
        channelName: channelName,
        includeCheckActions: includeCheckActions,
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      payload: payload,
    );
  }

  @override
  Future<void> scheduleDaily({
    required int id,
    required String title,
    required String body,
    required int hour,
    required int minute,
    required String channelId,
    required String channelName,
    String? payload,
    bool includeCheckActions = false,
  }) async {
    if (kIsWeb) return;
    await initialize();
    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );
    if (!scheduled.isAfter(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }

    await _plugin.zonedSchedule(
      id: id,
      title: title,
      body: body,
      scheduledDate: scheduled,
      notificationDetails: _buildDetails(
        channelId: channelId,
        channelName: channelName,
        includeCheckActions: includeCheckActions,
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
      payload: payload,
    );
  }

  @override
  Future<void> cancel(int id) async {
    if (kIsWeb) return;
    await initialize();
    await _plugin.cancel(id: id);
  }

  @override
  Future<void> cancelAll() async {
    if (kIsWeb) return;
    await initialize();
    await _plugin.cancelAll();
  }
}

/// Honest browser-demo notification client for Flutter Web.
/// Prevents crashes while clearly reporting that OS-level background alarms
/// require the Android app.
class WebDemoNotificationClient implements NotificationClient {
  @override
  Future<void> initialize({NotificationActionHandler? onAction}) async {}

  @override
  Future<bool> areNotificationsAllowed() async => false;

  @override
  Future<bool> requestPermission() async => false;

  @override
  Future<void> scheduleOnce({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledAt,
    required String channelId,
    required String channelName,
    String? payload,
    bool includeCheckActions = false,
  }) async {}

  @override
  Future<void> scheduleDaily({
    required int id,
    required String title,
    required String body,
    required int hour,
    required int minute,
    required String channelId,
    required String channelName,
    String? payload,
    bool includeCheckActions = false,
  }) async {}

  @override
  Future<void> cancel(int id) async {}

  @override
  Future<void> cancelAll() async {}
}

/// Safe in-memory fake client for automated unit & widget tests.
class FakeNotificationClient implements NotificationClient {
  FakeNotificationClient({this.permissionGranted = true});

  bool permissionGranted;
  final Map<int, ScheduledFakeNotification> scheduled = {};
  bool cancelAllCalled = false;

  @override
  Future<void> initialize({NotificationActionHandler? onAction}) async {}

  @override
  Future<bool> areNotificationsAllowed() async => permissionGranted;

  @override
  Future<bool> requestPermission() async => permissionGranted;

  @override
  Future<void> scheduleOnce({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledAt,
    required String channelId,
    required String channelName,
    String? payload,
    bool includeCheckActions = false,
  }) async {
    if (!permissionGranted) {
      throw StateError('Notification permission denied');
    }
    scheduled[id] = ScheduledFakeNotification(
      id: id,
      title: title,
      body: body,
      scheduledAt: scheduledAt,
      isDaily: false,
      payload: payload,
      hasActions: includeCheckActions,
    );
  }

  @override
  Future<void> scheduleDaily({
    required int id,
    required String title,
    required String body,
    required int hour,
    required int minute,
    required String channelId,
    required String channelName,
    String? payload,
    bool includeCheckActions = false,
  }) async {
    if (!permissionGranted) {
      throw StateError('Notification permission denied');
    }
    scheduled[id] = ScheduledFakeNotification(
      id: id,
      title: title,
      body: body,
      hour: hour,
      minute: minute,
      isDaily: true,
      payload: payload,
      hasActions: includeCheckActions,
    );
  }

  @override
  Future<void> cancel(int id) async {
    scheduled.remove(id);
  }

  @override
  Future<void> cancelAll() async {
    cancelAllCalled = true;
    scheduled.clear();
  }
}

class ScheduledFakeNotification {
  const ScheduledFakeNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.isDaily,
    this.scheduledAt,
    this.hour,
    this.minute,
    this.payload,
    this.hasActions = false,
  });

  final int id;
  final String title;
  final String body;
  final bool isDaily;
  final DateTime? scheduledAt;
  final int? hour;
  final int? minute;
  final String? payload;
  final bool hasActions;
}
