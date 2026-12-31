import 'package:fleuvi/app.dart';
import 'package:fleuvi/data/models/daily_log_entry.dart';
import 'package:fleuvi/data/models/user_profile.dart';
import 'package:fleuvi/data/repositories/cycle_repository.dart';
import 'package:fleuvi/data/repositories/diary_repository.dart';
import 'package:fleuvi/data/repositories/profile_repository.dart';
import 'package:fleuvi/data/repositories/reminder_repository.dart';
import 'package:fleuvi/data/repositories/security_repository.dart';
import 'package:fleuvi/data/services/biometric_auth_client.dart';
import 'package:fleuvi/data/services/notification_client.dart';
import 'package:fleuvi/data/repositories/tracking_repository.dart';
import 'package:fleuvi/features/tracking/tracking_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  test('UserProfile round-trips safely through JSON', () {
    final original = UserProfile(
      preferredName: 'Maya',
      lastPeriodStartDate: DateTime(2026, 12, 10),
      averageCycleLengthDays: 29,
      averagePeriodDurationDays: 5,
      goals: const [
        PeriodGoal.trackPeriods,
        PeriodGoal.improveHygiene,
      ],
      reminders: const ReminderPreferences(
        periodNotificationsEnabled: true,
        periodDaysBefore: 3,
        morningCareEnabled: true,
        morningCareHour: 8,
        morningCareMinute: 15,
        nightCareEnabled: false,
        discreetMode: true,
      ),
      onboardingCompleted: true,
    );

    final restored = UserProfile.fromJson(original.toJson());
    expect(restored.preferredName, 'Maya');
    expect(restored.lastPeriodStartDate, DateTime(2026, 12, 10));
    expect(restored.averageCycleLengthDays, 29);
    expect(restored.averagePeriodDurationDays, 5);
    expect(restored.goals, original.goals);
    expect(restored.reminders.periodNotificationsEnabled, true);
    expect(restored.reminders.periodDaysBefore, 3);
    expect(restored.onboardingCompleted, true);
  });

  test('DailyLogEntry round-trips through JSON and normalizes dates', () {
    final original = DailyLogEntry(
      date: DateTime(2026, 12, 31, 22, 15),
      flowLevel: FlowLevel.medium,
      painLevel: 6,
      painLocations: const [PainLocation.lowerAbdomen, PainLocation.back],
      painNotes: 'Warm heating pad helped',
      symptoms: const [SymptomType.cramps, SymptomType.fatigue, SymptomType.other],
      otherSymptomNote: 'Chills',
      moods: const [MoodType.calm, MoodType.tired],
      diaryNote: 'Rested early today.',
    );

    final restored = DailyLogEntry.fromJson(original.toJson());
    expect(restored.dateKey, '2026-12-31');
    expect(restored.flowLevel, FlowLevel.medium);
    expect(restored.painLevel, 6);
    expect(restored.painLocations, original.painLocations);
    expect(restored.painNotes, 'Warm heating pad helped');
    expect(restored.symptoms, original.symptoms);
    expect(restored.otherSymptomNote, 'Chills');
    expect(restored.moods, original.moods);
    expect(restored.diaryNote, 'Rested early today.');
  });

  test('TrackingController saves, edits, sorts, and deletes entries', () async {
    final repo = InMemoryTrackingRepository();
    final controller = TrackingController(repository: repo);
    await controller.load();
    expect(controller.entries, isEmpty);

    final older = DailyLogEntry(
      date: DateTime(2026, 12, 28),
      flowLevel: FlowLevel.light,
    );
    final newer = DailyLogEntry(
      date: DateTime(2026, 12, 30),
      flowLevel: FlowLevel.medium,
      moods: const [MoodType.happy],
    );

    expect(await controller.saveEntry(older), true);
    expect(await controller.saveEntry(newer), true);
    expect(controller.entries.length, 2);
    expect(controller.entries.first.dateKey, '2026-12-30');

    // Edit existing entry
    final edited = newer.copyWith(flowLevel: FlowLevel.heavy, painLevel: 7);
    expect(await controller.saveEntry(edited), true);
    expect(controller.entries.length, 2);
    expect(controller.entries.first.flowLevel, FlowLevel.heavy);
    expect(controller.entries.first.painLevel, 7);

    // Delete entry
    expect(await controller.deleteEntry('2026-12-30'), true);
    expect(controller.entries.length, 1);
    expect(controller.entries.first.dateKey, '2026-12-28');
  });

  testWidgets('First-time user completes full 6-step onboarding to Home', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final profileRepo = InMemoryProfileRepository();
    final trackingRepo = InMemoryTrackingRepository();

    await tester.pumpWidget(
      FleuviApp(
        profileRepository: profileRepo,
        trackingRepository: trackingRepo,
        cycleRepository: InMemoryCycleRepository(),
        reminderRepository: InMemoryReminderRepository(),
        diaryRepository: InMemoryDiaryRepository(),
        securityRepository: InMemorySecurityRepository(),
        notificationClient: FakeNotificationClient(permissionGranted: false),
        biometricAuthClient: FakeBiometricAuthClient(available: false),
        enablePlatformPrivacyChannel: false,
        splashDuration: Duration.zero,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('FLEUVI'), findsOneWidget);
    expect(find.text('Your flow, your glow.'), findsOneWidget);

    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'Aria');
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    final unknownChips = find.text("I don't know");
    await tester.ensureVisible(unknownChips.first);
    await tester.tap(unknownChips.first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Track my periods'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue (1 selected)'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Start using FLEUVI'));
    await tester.pumpAndSettle();

    expect(find.text('Hi, Aria!\nWelcome back.'), findsOneWidget);
    expect(find.text('Nothing recorded for today yet.'), findsOneWidget);
  });

  testWidgets('User can save, display on Home, edit, and delete daily entry', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final profileRepo = InMemoryProfileRepository(
      const UserProfile(onboardingCompleted: true, preferredName: 'Maya'),
    );
    final trackingRepo = InMemoryTrackingRepository();

    await tester.pumpWidget(
      FleuviApp(
        profileRepository: profileRepo,
        trackingRepository: trackingRepo,
        cycleRepository: InMemoryCycleRepository(),
        reminderRepository: InMemoryReminderRepository(),
        diaryRepository: InMemoryDiaryRepository(),
        securityRepository: InMemorySecurityRepository(),
        notificationClient: FakeNotificationClient(permissionGranted: false),
        biometricAuthClient: FakeBiometricAuthClient(available: false),
        enablePlatformPrivacyChannel: false,
        splashDuration: Duration.zero,
      ),
    );
    await tester.pumpAndSettle();

    // Open Daily Check-In from Home summary card
    expect(find.text('Nothing recorded for today yet.'), findsOneWidget);
    await tester.tap(find.text('Log').first);
    await tester.pumpAndSettle();

    // Select flow
    await tester.tap(find.text('Medium flow'));
    await tester.pumpAndSettle();

    // Select pain location
    await tester.ensureVisible(find.text('Lower abdomen'));
    await tester.tap(find.text('Lower abdomen'));
    await tester.pumpAndSettle();

    // Select symptoms
    await tester.ensureVisible(find.text('Cramps'));
    await tester.tap(find.text('Cramps'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Fatigue'));
    await tester.tap(find.text('Fatigue'));
    await tester.pumpAndSettle();

    // Select moods
    await tester.ensureVisible(find.text('Calm'));
    await tester.tap(find.text('Calm'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Tired'));
    await tester.tap(find.text('Tired'));
    await tester.pumpAndSettle();

    // Enter health diary note
    final diaryField = find.byType(TextField).last;
    await tester.ensureVisible(diaryField);
    await tester.enterText(diaryField, 'Drank warm tea and rested.');
    await tester.pumpAndSettle();

    // Save entry
    await tester.tap(find.text('Save Check-In'));
    await tester.pumpAndSettle();

    // Home dashboard reflects saved flow, mood, symptoms, and diary note
    expect(find.text('Medium flow'), findsOneWidget);
    expect(find.text('Calm'), findsOneWidget);
    expect(find.text('Cramps'), findsOneWidget);
    expect(find.text('Fatigue'), findsOneWidget);
    expect(find.text('Drank warm tea and rested.'), findsOneWidget);

    // Edit entry via Home "Edit" button
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit').first);
    await tester.pumpAndSettle();
    expect(find.text('Edit Check-In'), findsOneWidget);
    await tester.tap(find.text('Light flow'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Update Entry'));
    await tester.pumpAndSettle();

    expect(find.text('Light flow'), findsOneWidget);

    // Open Cycle tab to inspect previous tracking records and delete it
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cycle'));
    await tester.pumpAndSettle();
    expect(find.text('1 entry saved privately'), findsOneWidget);
    expect(find.text('Light flow'), findsWidgets);

    await tester.ensureVisible(find.byTooltip('Delete'));
    await tester.tap(find.byTooltip('Delete'));
    await tester.pumpAndSettle();
    expect(find.text('Delete this record?'), findsOneWidget);
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    // Back to honest empty state
    expect(find.text('No tracking records yet'), findsOneWidget);
    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    expect(find.text('Nothing recorded for today yet.'), findsOneWidget);
  });
}
