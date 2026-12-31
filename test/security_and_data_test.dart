import 'dart:convert';

import 'package:fleuvi/app.dart';
import 'package:fleuvi/data/models/daily_log_entry.dart';
import 'package:fleuvi/data/models/diary_entry.dart';
import 'package:fleuvi/data/models/period_cycle.dart';
import 'package:fleuvi/data/models/reminder_settings.dart';
import 'package:fleuvi/data/models/security_settings.dart';
import 'package:fleuvi/data/models/subscription_info.dart';
import 'package:fleuvi/data/models/user_profile.dart';
import 'package:fleuvi/data/repositories/cycle_repository.dart';
import 'package:fleuvi/data/repositories/diary_repository.dart';
import 'package:fleuvi/data/repositories/profile_repository.dart';
import 'package:fleuvi/data/repositories/reminder_repository.dart';
import 'package:fleuvi/data/repositories/security_repository.dart';
import 'package:fleuvi/data/repositories/tracking_repository.dart';
import 'package:fleuvi/data/services/biometric_auth_client.dart';
import 'package:fleuvi/data/services/data_export_service.dart';
import 'package:fleuvi/data/services/notification_client.dart';
import 'package:fleuvi/data/services/pin_hasher.dart';
import 'package:fleuvi/features/security/security_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  test('PinHasher creates salted SHA-256 hashes and verifies safely', () {
    final saltA = PinHasher.generateSalt();
    final saltB = PinHasher.generateSalt();
    final hashA = PinHasher.hashSecret('2468', saltA);
    final hashB = PinHasher.hashSecret('2468', saltB);

    expect(hashA, isNot(equals('2468')));
    expect(hashA, isNot(equals(hashB)));
    expect(
      PinHasher.verifySecret(
        input: '2468',
        salt: saltA,
        expectedHash: hashA,
      ),
      true,
    );
    expect(
      PinHasher.verifySecret(
        input: '9999',
        salt: saltA,
        expectedHash: hashA,
      ),
      false,
    );

    final code = PinHasher.generateRecoveryCode();
    expect(code.length, 9);
    expect(code[4], '-');
  });

  test('SecurityController handles PIN, recovery code, biometrics & persistence', () async {
    final repo = InMemorySecurityRepository();
    final bio = FakeBiometricAuthClient(available: true, succeeds: true);
    final controller = SecurityController(
      repository: repo,
      biometricClient: bio,
      enablePlatformPrivacyChannel: false,
    );
    await controller.load();

    expect(controller.settings.isLockActive, false);
    expect(controller.biometricAvailable, true);
    expect(controller.subscriptionInfo.isFreePeriodActive, true);

    // Enable PIN -> returns one-time recovery code
    final recoveryCode = await controller.setupOrChangePin('1357');
    expect(controller.settings.isLockActive, true);
    expect(controller.settings.pinHash, isNot('1357'));

    // Lock & test wrong vs right PIN
    controller.lockIfEnabled();
    expect(controller.isLocked, true);
    expect(controller.unlockWithPin('0000'), false);
    expect(controller.isLocked, true);
    expect(controller.unlockWithPin('1357'), true);
    expect(controller.isLocked, false);

    // Enable & test biometrics
    expect(await controller.setBiometricEnabled(true), true);
    controller.lockIfEnabled();
    expect(await controller.unlockWithBiometrics(), true);
    expect(controller.isLocked, false);

    // Recover PIN with wrong vs valid code
    expect(
      await controller.recoverPin(
        recoveryCodeInput: 'WRONG-CODE',
        newPin: '2222',
      ),
      isNull,
    );
    final freshCode = await controller.recoverPin(
      recoveryCodeInput: recoveryCode.toLowerCase().replaceAll('-', ''),
      newPin: '2222',
    );
    expect(freshCode, isNotNull);
    expect(controller.verifyPin('2222'), true);
    expect(controller.verifyPin('1357'), false);

    // Disable requires current PIN
    expect(await controller.disableAppLock('1357'), false);
    expect(await controller.disableAppLock('2222'), true);
    expect(controller.settings.isLockActive, false);
  });

  test('DataExportService exports clean JSON without PIN or recovery hashes', () {
    final fullJson = DataExportService.buildFullExportJson(
      profile: const UserProfile(preferredName: 'Maya', onboardingCompleted: true),
      dailyLogs: [
        DailyLogEntry(date: DateTime(2026, 12, 31), flowLevel: FlowLevel.light),
      ],
      cycles: [
        PeriodCycle(
          id: 'c1',
          startDate: DateTime(2026, 12, 28),
          endDate: DateTime(2027, 1, 1),
        ),
      ],
      diaryEntries: [
        DiaryEntry(
          id: 'd1',
          date: DateTime(2026, 12, 31),
          title: 'Calm day',
          notes: 'Slept well.',
        ),
      ],
      reminderSettings: const ReminderSettings(discreetMode: true),
    );

    final decoded = jsonDecode(fullJson) as Map<String, dynamic>;
    expect(decoded['exportType'], 'all_personal_records');
    expect((decoded['cycleHistory'] as List).length, 1);
    expect((decoded['diaryEntries'] as List).length, 1);
    expect(fullJson.contains('pinHash'), false);
    expect(fullJson.contains('recoveryCodeHash'), false);

    final partial = DataExportService.buildCycleAndDiaryExportJson(
      cycles: [
        PeriodCycle(id: 'c1', startDate: DateTime(2026, 12, 28)),
      ],
      diaryEntries: [
        DiaryEntry(id: 'd1', date: DateTime(2026, 12, 31), title: 'Note'),
      ],
    );
    final partialDecoded = jsonDecode(partial) as Map<String, dynamic>;
    expect(partialDecoded['exportType'], 'cycle_history_and_diary');
    expect(partialDecoded.containsKey('preferences'), false);
  });

  test('SubscriptionInfo calculates 12-month free window accurately', () {
    final info = SubscriptionInfo.fromStartDate(
      DateTime(2027, 1, 1),
      referenceDate: DateTime(2027, 1, 1),
    );
    expect(info.freeEndDate, DateTime(2028, 1, 1));
    expect(info.daysRemaining, 365);
    expect(info.isFreePeriodActive, true);

    final expired = SubscriptionInfo.fromStartDate(
      DateTime(2025, 1, 1),
      referenceDate: DateTime(2027, 1, 1),
    );
    expect(expired.daysRemaining, 0);
    expect(expired.isFreePeriodActive, false);
  });

  testWidgets('App Lock protects app on startup and unlocks with correct PIN', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final salt = PinHasher.generateSalt();
    final hash = PinHasher.hashSecret('4321', salt);

    final securityRepo = InMemorySecurityRepository(
      SecuritySettings(
        appLockEnabled: true,
        pinHash: hash,
        pinSalt: salt,
        freePeriodStartDate: DateTime(2027, 1, 1),
      ),
    );

    await tester.pumpWidget(
      FleuviApp(
        profileRepository: InMemoryProfileRepository(
          const UserProfile(onboardingCompleted: true, preferredName: 'Maya'),
        ),
        trackingRepository: InMemoryTrackingRepository(),
        cycleRepository: InMemoryCycleRepository(),
        reminderRepository: InMemoryReminderRepository(),
        diaryRepository: InMemoryDiaryRepository(),
        securityRepository: securityRepo,
        notificationClient: FakeNotificationClient(permissionGranted: false),
        biometricAuthClient: FakeBiometricAuthClient(available: false),
        enablePlatformPrivacyChannel: false,
        splashDuration: Duration.zero,
      ),
    );
    await tester.pumpAndSettle();

    // Locked on startup
    expect(find.text('Enter your PIN to unlock'), findsOneWidget);

    // Wrong PIN stays locked
    for (final d in ['1', '1', '1', '1']) {
      await tester.tap(find.text(d));
      await tester.pump();
    }
    await tester.pumpAndSettle();
    expect(find.text('Incorrect PIN. Please try again.'), findsOneWidget);

    // Correct PIN unlocks Home
    for (final d in ['4', '3', '2', '1']) {
      await tester.tap(find.text(d));
      await tester.pump();
    }
    await tester.pumpAndSettle();
    expect(find.text('Hi, Maya!\nWelcome back.'), findsOneWidget);
  });

  testWidgets('Profile navigates to Subscription info & Delete All Data confirmation', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final profileRepo = InMemoryProfileRepository(
      const UserProfile(onboardingCompleted: true, preferredName: 'Maya'),
    );
    final diaryRepo = InMemoryDiaryRepository([
      DiaryEntry(id: 'd1', date: DateTime(2026, 12, 31), title: 'Entry 1'),
    ]);
    final notifClient = FakeNotificationClient(permissionGranted: true);

    await tester.pumpWidget(
      FleuviApp(
        profileRepository: profileRepo,
        trackingRepository: InMemoryTrackingRepository(),
        cycleRepository: InMemoryCycleRepository(),
        reminderRepository: InMemoryReminderRepository(),
        diaryRepository: diaryRepo,
        securityRepository: InMemorySecurityRepository(),
        notificationClient: notifClient,
        biometricAuthClient: FakeBiometricAuthClient(available: false),
        enablePlatformPrivacyChannel: false,
        splashDuration: Duration.zero,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();

    // Subscription information screen (zero payment buttons)
    await tester.ensureVisible(find.text('Subscription information'));
    await tester.tap(find.text('Subscription information'));
    await tester.pumpAndSettle();
    expect(find.text('First 12 Months Free • No Charge'), findsOneWidget);
    expect(find.textContaining('No payments, billing'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.arrow_back_rounded));
    await tester.pumpAndSettle();

    // Data management -> 2-step Delete All Data confirmation -> returns to Welcome
    await tester.ensureVisible(find.text('Data management'));
    await tester.tap(find.text('Data management'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Delete All Data'));
    await tester.tap(find.text('Delete All Data'));
    await tester.pumpAndSettle();
    expect(find.text('Permanently delete all data?'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'DELETE');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Permanently Delete All'));
    await tester.pumpAndSettle();

    expect(find.text('Get Started'), findsOneWidget);
    expect(await profileRepo.loadProfile(), isNull);
    expect(await diaryRepo.loadEntries(), isEmpty);
    expect(notifClient.cancelAllCalled, true);
  });
}
