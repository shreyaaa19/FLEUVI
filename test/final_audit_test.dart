import 'package:fleuvi/app.dart';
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
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  test('Privacy default keeps notifications discreet out of the box', () {
    expect(const ReminderPreferences().discreetMode, true);
    expect(const ReminderSettings().discreetMode, true);
  });

  testWidgets('Animated launch splash shows FLEUVI tagline then opens Welcome', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      FleuviApp(
        profileRepository: InMemoryProfileRepository(),
        trackingRepository: InMemoryTrackingRepository(),
        cycleRepository: InMemoryCycleRepository(),
        reminderRepository: InMemoryReminderRepository(),
        diaryRepository: InMemoryDiaryRepository(),
        securityRepository: InMemorySecurityRepository(),
        notificationClient: FakeNotificationClient(permissionGranted: false),
        biometricAuthClient: FakeBiometricAuthClient(available: false),
        enablePlatformPrivacyChannel: false,
        splashDuration: const Duration(milliseconds: 500),
      ),
    );

    // During splash
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('FLEUVI'), findsOneWidget);
    expect(find.text('Your flow, your glow.'), findsOneWidget);

    // After splash transitions smoothly to onboarding Welcome screen
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pumpAndSettle();
    expect(find.text('Get Started'), findsOneWidget);
  });

  testWidgets('All 4 main tabs render cleanly on compact 360x740 Android phone', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      FleuviApp(
        profileRepository: InMemoryProfileRepository(
          const UserProfile(onboardingCompleted: true, preferredName: 'Maya'),
        ),
        trackingRepository: InMemoryTrackingRepository(),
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

    expect(find.text('Quick actions'), findsOneWidget);

    await tester.tap(find.text('Cycle'));
    await tester.pumpAndSettle();
    expect(find.text('Previous cycle history'), findsOneWidget);

    await tester.tap(find.text('Care'));
    await tester.pumpAndSettle();
    expect(find.text('Period Hygiene Guide'), findsOneWidget);

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('App lock settings'), findsOneWidget);
  });
}
