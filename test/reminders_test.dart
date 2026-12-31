import 'package:fleuvi/app.dart';
import 'package:fleuvi/data/models/menstrual_product.dart';
import 'package:fleuvi/data/models/period_cycle.dart';
import 'package:fleuvi/data/models/reminder_settings.dart';
import 'package:fleuvi/data/models/user_profile.dart';
import 'package:fleuvi/data/repositories/cycle_repository.dart';
import 'package:fleuvi/data/repositories/diary_repository.dart';
import 'package:fleuvi/data/repositories/profile_repository.dart';
import 'package:fleuvi/data/repositories/reminder_repository.dart';
import 'package:fleuvi/data/repositories/security_repository.dart';
import 'package:fleuvi/data/repositories/tracking_repository.dart';
import 'package:fleuvi/data/services/biometric_auth_client.dart';
import 'package:fleuvi/data/services/notification_client.dart';
import 'package:fleuvi/data/services/quiet_hours_helper.dart';
import 'package:fleuvi/data/services/reminder_scheduler.dart';
import 'package:fleuvi/features/cycle/cycle_calculator.dart';
import 'package:fleuvi/features/reminders/reminders_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  test('ReminderSettings round-trips through JSON cleanly', () {
    final original = ReminderSettings(
      periodBeforeEnabled: true,
      periodDaysBefore: 3,
      periodOnDayEnabled: true,
      selectedProducts: const [
        MenstrualProduct.sanitaryPads,
        MenstrualProduct.menstrualCups,
      ],
      padFlowPace: PadFlowPace.heavy,
      padReminderEnabled: true,
      padIntervalHours: 3,
      nextPadCheckAt: DateTime(2026, 12, 31, 15, 0),
      waterReminderEnabled: true,
      morningHygieneEnabled: true,
      mealReminderEnabled: true,
      nightHygieneEnabled: true,
      sleepReminderEnabled: true,
      quietHoursEnabled: true,
      discreetMode: false,
      snoozeMinutes: 15,
    );

    final restored = ReminderSettings.fromJson(original.toJson());
    expect(restored.periodBeforeEnabled, true);
    expect(restored.periodDaysBefore, 3);
    expect(restored.selectedProducts, original.selectedProducts);
    expect(restored.padFlowPace, PadFlowPace.heavy);
    expect(restored.padIntervalHours, 3);
    expect(restored.waterReminderEnabled, true);
    expect(restored.mealReminderEnabled, true);
    expect(restored.sleepReminderEnabled, true);
    expect(restored.discreetMode, false);
    expect(restored.snoozeMinutes, 15);
  });

  group('QuietHoursHelper', () {
    const overnight = ReminderSettings(
      quietHoursEnabled: true,
      quietStartHour: 22,
      quietStartMinute: 30,
      quietEndHour: 7,
      quietEndMinute: 0,
    );

    test('shifts late night timestamp to next morning end of quiet hours', () {
      final result = QuietHoursHelper.adjustIfNeeded(
        DateTime(2026, 12, 31, 23, 15),
        overnight,
      );
      expect(result.wasAdjusted, true);
      expect(result.scheduledAt, DateTime(2027, 1, 1, 7, 0));
    });

    test('shifts early morning timestamp to same morning end of quiet hours', () {
      final result = QuietHoursHelper.adjustIfNeeded(
        DateTime(2026, 12, 31, 3, 20),
        overnight,
      );
      expect(result.wasAdjusted, true);
      expect(result.scheduledAt, DateTime(2026, 12, 31, 7, 0));
    });

    test('leaves daytime timestamp unchanged', () {
      final candidate = DateTime(2026, 12, 31, 14, 0);
      final result = QuietHoursHelper.adjustIfNeeded(candidate, overnight);
      expect(result.wasAdjusted, false);
      expect(result.scheduledAt, candidate);
    });

    test('supports same-day quiet window', () {
      const afternoon = ReminderSettings(
        quietHoursEnabled: true,
        quietStartHour: 13,
        quietStartMinute: 0,
        quietEndHour: 15,
        quietEndMinute: 0,
      );
      final result = QuietHoursHelper.adjustIfNeeded(
        DateTime(2026, 12, 31, 14, 10),
        afternoon,
      );
      expect(result.wasAdjusted, true);
      expect(result.scheduledAt, DateTime(2026, 12, 31, 15, 0));
    });
  });

  group('ReminderScheduler', () {
    test('never claims scheduled when notification permission is denied', () async {
      final client = FakeNotificationClient(permissionGranted: false);
      final scheduler = ReminderScheduler(client: client);

      final report = await scheduler.syncAll(
        settings: const ReminderSettings(waterReminderEnabled: true),
        cycleSummary: const CycleSummary(),
        now: DateTime(2026, 12, 31, 9, 0),
      );

      expect(report.permissionGranted, false);
      expect(report.scheduledCount, 0);
      expect(client.scheduled, isEmpty);
    });

    test('does not schedule period alerts without an estimated period date', () async {
      final client = FakeNotificationClient(permissionGranted: true);
      final scheduler = ReminderScheduler(client: client);

      final report = await scheduler.syncAll(
        settings: const ReminderSettings(
          periodBeforeEnabled: true,
          periodOnDayEnabled: true,
        ),
        cycleSummary: const CycleSummary(),
        now: DateTime(2026, 12, 31, 9, 0),
      );

      expect(report.scheduledIds.contains(ReminderIds.periodBefore), false);
      expect(report.scheduledIds.contains(ReminderIds.periodOnDay), false);
      expect(report.notes.join(' '), contains('log a period first'));
    });

    test('schedules period, pad, and daily care reminders with quiet shift & discreet text', () async {
      final client = FakeNotificationClient(permissionGranted: true);
      final scheduler = ReminderScheduler(client: client);

      final summary = CycleCalculator.calculate(
        cycles: [
          PeriodCycle(id: 'c1', startDate: DateTime(2026, 12, 20)),
        ],
        profile: const UserProfile(averageCycleLengthDays: 28),
        referenceDate: DateTime(2026, 12, 31),
      );

      final report = await scheduler.syncAll(
        settings: ReminderSettings(
          periodBeforeEnabled: true,
          periodDaysBefore: 2,
          periodOnDayEnabled: true,
          selectedProducts: const [MenstrualProduct.sanitaryPads],
          padReminderEnabled: true,
          nextPadCheckAt: DateTime(2026, 12, 31, 23, 30), // inside quiet hours!
          waterReminderEnabled: true,
          morningHygieneEnabled: true,
          mealReminderEnabled: true,
          nightHygieneEnabled: true,
          sleepReminderEnabled: true,
          quietHoursEnabled: true,
          quietStartHour: 22,
          quietStartMinute: 30,
          quietEndHour: 7,
          quietEndMinute: 0,
          discreetMode: true,
        ),
        cycleSummary: summary,
        now: DateTime(2026, 12, 31, 20, 0),
      );

      expect(report.adjustedForQuietHours, true);
      expect(report.effectivePadCheckAt, DateTime(2027, 1, 1, 7, 0));
      expect(report.scheduledCount, 8);

      // Discreet wording hides sensitive terms on lock screen
      final padNotif = client.scheduled[ReminderIds.padCheck]!;
      expect(padNotif.title.toLowerCase().contains('pad'), false);
      expect(padNotif.body.toLowerCase().contains('pad'), false);
      expect(padNotif.hasActions, true);
    });

    test('explicit wording mentions estimates and pad saturation guidance', () async {
      final client = FakeNotificationClient(permissionGranted: true);
      final scheduler = ReminderScheduler(client: client);

      final summary = CycleCalculator.calculate(
        cycles: [
          PeriodCycle(id: 'c1', startDate: DateTime(2026, 12, 20)),
        ],
        profile: const UserProfile(averageCycleLengthDays: 28),
        referenceDate: DateTime(2026, 12, 31),
      );

      await scheduler.syncAll(
        settings: ReminderSettings(
          periodBeforeEnabled: true,
          selectedProducts: const [MenstrualProduct.sanitaryPads],
          padReminderEnabled: true,
          nextPadCheckAt: DateTime(2026, 12, 31, 14, 0),
          discreetMode: false,
        ),
        cycleSummary: summary,
        now: DateTime(2026, 12, 31, 10, 0),
      );

      final periodNotif = client.scheduled[ReminderIds.periodBefore]!;
      final padNotif = client.scheduled[ReminderIds.padCheck]!;
      expect(periodNotif.body.toLowerCase(), contains('estimate'));
      expect(padNotif.body.toLowerCase(), contains('saturated'));
    });
  });

  test('RemindersController snoozes, marks changed, stops, and persists', () async {
    final repo = InMemoryReminderRepository();
    final client = FakeNotificationClient(permissionGranted: true);
    final start = DateTime(2026, 12, 31, 10, 0);
    final controller = RemindersController(
      repository: repo,
      notificationClient: client,
      clock: () => start,
    );
    await controller.load(cycleSummary: const CycleSummary());

    await controller.toggleProduct(MenstrualProduct.sanitaryPads);
    await controller.setPadFlowPace(PadFlowPace.heavy);
    expect(controller.settings.padIntervalHours, 3);

    await controller.startOrResetPadTimer(now: start);
    expect(controller.settings.nextPadCheckAt, DateTime(2026, 12, 31, 13, 0));
    expect(client.scheduled.containsKey(ReminderIds.padCheck), true);

    await controller.snoozePadReminder(minutes: 30, now: start);
    expect(controller.settings.nextPadCheckAt, DateTime(2026, 12, 31, 10, 30));

    await controller.markPadChanged(now: start);
    expect(controller.settings.completedTodayCount, 1);

    await controller.stopPadReminder();
    expect(controller.settings.padReminderEnabled, false);
    expect(client.scheduled.containsKey(ReminderIds.padCheck), false);

    // Persisted across reload
    final reloaded = await repo.loadSettings();
    expect(reloaded, isNotNull);
    expect(reloaded!.completedTodayCount, 1);
    expect(reloaded.selectedProducts, contains(MenstrualProduct.sanitaryPads));
  });

  testWidgets('Reminders screen shows product guidance, pad controls, and honest permission banner', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final client = FakeNotificationClient(permissionGranted: true);
    final reminderRepo = InMemoryReminderRepository();

    await tester.pumpWidget(
      FleuviApp(
        profileRepository: InMemoryProfileRepository(
          const UserProfile(onboardingCompleted: true, preferredName: 'Maya'),
        ),
        trackingRepository: InMemoryTrackingRepository(),
        cycleRepository: InMemoryCycleRepository(),
        reminderRepository: reminderRepo,
        diaryRepository: InMemoryDiaryRepository(),
        securityRepository: InMemorySecurityRepository(),
        notificationClient: client,
        biometricAuthClient: FakeBiometricAuthClient(available: false),
        enablePlatformPrivacyChannel: false,
        splashDuration: Duration.zero,
      ),
    );
    await tester.pumpAndSettle();

    // Open Reminders from Home bell icon
    await tester.tap(find.byTooltip('Reminders'));
    await tester.pumpAndSettle();

    expect(find.text('Reminders & Care'), findsOneWidget);
    expect(find.text('Sanitary pads'), findsOneWidget);
    expect(find.text('Tampons'), findsOneWidget);
    expect(find.text('Menstrual cups'), findsOneWidget);

    // Select Sanitary pads -> shows flow pace & timer button
    await tester.ensureVisible(find.text('Sanitary pads'));
    await tester.tap(find.text('Sanitary pads'));
    await tester.pumpAndSettle();
    expect(find.text('Sanitary pad check reminders'), findsOneWidget);

    // Select Tampons -> shows safety guidance
    await tester.ensureVisible(find.text('Tampons'));
    await tester.tap(find.text('Tampons'));
    await tester.pumpAndSettle();
    expect(find.text('Tampon safety'), findsOneWidget);

    // Start pad check timer
    await tester.ensureVisible(find.text('Start Pad Check Timer'));
    await tester.tap(find.text('Start Pad Check Timer'));
    await tester.pumpAndSettle();
    expect(find.text('I changed it'), findsOneWidget);
    expect(find.textContaining('1 reminder scheduled'), findsOneWidget);
  });
}
