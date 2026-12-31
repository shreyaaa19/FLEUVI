import 'package:fleuvi/app.dart';
import 'package:fleuvi/data/models/period_cycle.dart';
import 'package:fleuvi/data/models/user_profile.dart';
import 'package:fleuvi/data/repositories/cycle_repository.dart';
import 'package:fleuvi/data/repositories/diary_repository.dart';
import 'package:fleuvi/data/repositories/profile_repository.dart';
import 'package:fleuvi/data/repositories/reminder_repository.dart';
import 'package:fleuvi/data/repositories/security_repository.dart';
import 'package:fleuvi/data/repositories/tracking_repository.dart';
import 'package:fleuvi/data/services/biometric_auth_client.dart';
import 'package:fleuvi/data/services/notification_client.dart';
import 'package:fleuvi/features/cycle/cycle_calculator.dart';
import 'package:fleuvi/features/cycle/cycle_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  group('CycleCalculator', () {
    test('returns no fake predictions when history is empty', () {
      final summary = CycleCalculator.calculate(
        cycles: const [],
        profile: const UserProfile(),
        referenceDate: DateTime(2026, 12, 31),
      );

      expect(summary.lastRecordedPeriod, isNull);
      expect(summary.currentCycleDay, isNull);
      expect(summary.hasEstimatedPeriod, false);
      expect(summary.hasEstimatedFertility, false);
    });

    test('estimates period range only (no fertility) from 1 period + setup', () {
      final summary = CycleCalculator.calculate(
        cycles: [
          PeriodCycle(
            id: 'c1',
            startDate: DateTime(2026, 12, 10),
            endDate: DateTime(2026, 12, 14),
          ),
        ],
        profile: const UserProfile(averageCycleLengthDays: 28),
        referenceDate: DateTime(2026, 12, 20),
      );

      expect(summary.currentCycleDay, 11);
      expect(summary.averageCycleLengthDays, 28);
      expect(summary.cycleLengthFromHistory, false);
      expect(summary.averagePeriodDurationDays, 5);
      expect(summary.periodDurationFromHistory, true);
      expect(summary.hasEstimatedPeriod, true);
      expect(summary.hasEstimatedFertility, false);
    });

    test('calculates real averages, range, ovulation & fertile window from 2+ cycles', () {
      final summary = CycleCalculator.calculate(
        cycles: [
          PeriodCycle(
            id: 'c2',
            startDate: DateTime(2026, 12, 10),
            endDate: DateTime(2026, 12, 14),
          ),
          PeriodCycle(
            id: 'c1',
            startDate: DateTime(2026, 11, 12),
            endDate: DateTime(2026, 11, 16),
          ),
        ],
        profile: const UserProfile(),
        referenceDate: DateTime(2026, 12, 20),
      );

      expect(summary.currentCycleDay, 11);
      expect(summary.averageCycleLengthDays, 28);
      expect(summary.cycleLengthFromHistory, true);
      expect(summary.averagePeriodDurationDays, 5);
      expect(summary.hasEstimatedPeriod, true);
      expect(summary.hasEstimatedFertility, true);
      expect(summary.estimatedOvulationDay, DateTime(2026, 12, 24));
      expect(summary.estimatedFertileWindow!.start, DateTime(2026, 12, 20));
      expect(summary.estimatedFertileWindow!.end, DateTime(2026, 12, 25));
      expect(summary.hasIrregularVariation, false);
    });

    test('detects irregular cycle lengths and widens estimated range', () {
      final summary = CycleCalculator.calculate(
        cycles: [
          PeriodCycle(id: 'c3', startDate: DateTime(2026, 12, 20)),
          PeriodCycle(id: 'c2', startDate: DateTime(2026, 11, 14)), // 36 days
          PeriodCycle(id: 'c1', startDate: DateTime(2026, 10, 20)), // 25 days
        ],
        profile: const UserProfile(),
        referenceDate: DateTime(2026, 12, 25),
      );

      expect(summary.hasIrregularVariation, true);
      expect(summary.averageCycleLengthDays, 31);
      final span = summary.estimatedNextPeriodWindow!.end
          .difference(summary.estimatedNextPeriodWindow!.start)
          .inDays;
      expect(span, greaterThanOrEqualTo(10));
    });
  });

  test('CycleController validates dates, overlaps, edits, and deletes', () async {
    final repo = InMemoryCycleRepository();
    final controller = CycleController(repository: repo);
    await controller.load();

    final today = DateTime.now();
    final d10 = DateTime(today.year, today.month, today.day)
        .subtract(const Duration(days: 10));
    final d6 = d10.add(const Duration(days: 4));

    // Reject end date before start date
    final badOrder = await controller.saveCycle(
      PeriodCycle(id: 'bad', startDate: d6, endDate: d10),
    );
    expect(badOrder, isNotNull);

    // Save valid cycle
    expect(
      await controller.saveCycle(
        PeriodCycle(id: 'c1', startDate: d10, endDate: d6),
      ),
      isNull,
    );
    expect(controller.cycles.length, 1);

    // Reject overlapping cycle
    final overlap = await controller.saveCycle(
      PeriodCycle(id: 'c2', startDate: d10.add(const Duration(days: 2))),
    );
    expect(overlap, isNotNull);

    // Edit existing cycle
    expect(
      await controller.saveCycle(
        PeriodCycle(
          id: 'c1',
          startDate: d10,
          endDate: d6.add(const Duration(days: 1)),
        ),
      ),
      isNull,
    );
    expect(controller.cycles.first.durationDays, 6);

    // Delete cycle
    expect(await controller.deleteCycle('c1'), true);
    expect(controller.cycles, isEmpty);
  });

  testWidgets('Cycle tab navigates months, logs/deletes period, updates Home', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final today = DateTime.now();
    final prevStart = DateTime(today.year, today.month, today.day)
        .subtract(const Duration(days: 38));
    final prevEnd = prevStart.add(const Duration(days: 4));
    final currStart = DateTime(today.year, today.month, today.day)
        .subtract(const Duration(days: 10));
    final currEnd = currStart.add(const Duration(days: 4));

    final profileRepo = InMemoryProfileRepository(
      const UserProfile(onboardingCompleted: true, preferredName: 'Maya'),
    );
    final trackingRepo = InMemoryTrackingRepository();
    final cycleRepo = InMemoryCycleRepository([
      PeriodCycle(id: 'c1', startDate: prevStart, endDate: prevEnd),
      PeriodCycle(id: 'c2', startDate: currStart, endDate: currEnd),
    ]);

    await tester.pumpWidget(
      FleuviApp(
        profileRepository: profileRepo,
        trackingRepository: trackingRepo,
        cycleRepository: cycleRepo,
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

    // Home dashboard shows real cycle day & estimated next period window
    expect(find.textContaining('Cycle Day 11'), findsOneWidget);
    expect(find.textContaining('Est. next period:'), findsOneWidget);

    // Navigate to Cycle tab
    await tester.tap(find.text('Cycle'));
    await tester.pumpAndSettle();

    // Verify legend items exist
    expect(find.text('Actual period'), findsOneWidget);
    expect(find.text('Est. period'), findsOneWidget);
    expect(find.text('Logged symptoms'), findsOneWidget);
    expect(find.text('Est. fertile'), findsOneWidget);
    expect(find.text('Est. ovulation'), findsOneWidget);

    // Navigate to previous and next months
    await tester.ensureVisible(find.byTooltip('Previous month'));
    await tester.tap(find.byTooltip('Previous month'));
    await tester.pumpAndSettle();
    expect(find.text('Back to today'), findsOneWidget);

    await tester.tap(find.text('Back to today'));
    await tester.pumpAndSettle();
    expect(find.text('Back to today'), findsNothing);

    // Delete one period record from history
    final deleteButtons = find.byTooltip('Delete period');
    await tester.ensureVisible(deleteButtons.first);
    await tester.tap(deleteButtons.first);
    await tester.pumpAndSettle();
    expect(find.text('Delete period record?'), findsOneWidget);
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    expect(find.text('1 period recorded'), findsOneWidget);
  });
}
