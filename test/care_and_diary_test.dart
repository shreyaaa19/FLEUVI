import 'package:fleuvi/app.dart';
import 'package:fleuvi/data/models/daily_log_entry.dart';
import 'package:fleuvi/data/models/diary_entry.dart';
import 'package:fleuvi/data/models/user_profile.dart';
import 'package:fleuvi/data/repositories/cycle_repository.dart';
import 'package:fleuvi/data/repositories/diary_repository.dart';
import 'package:fleuvi/data/repositories/profile_repository.dart';
import 'package:fleuvi/data/repositories/reminder_repository.dart';
import 'package:fleuvi/data/repositories/security_repository.dart';
import 'package:fleuvi/data/repositories/tracking_repository.dart';
import 'package:fleuvi/data/services/biometric_auth_client.dart';
import 'package:fleuvi/data/services/notification_client.dart';
import 'package:fleuvi/features/care/data/care_content.dart';
import 'package:fleuvi/features/diary/diary_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  group('CareContent completeness and safety checks', () {
    test('includes all required hygiene, product, myth, food & pain sections', () {
      expect(CareContent.periodHygieneArticles.length, 6);
      expect(CareContent.productSafetyGuides.length, 5);
      expect(CareContent.doAndDontTopics.length, 6);
      expect(CareContent.commonMyths.length, 6);
      expect(CareContent.foodAndHydrationArticles.length, 5);
      expect(CareContent.painAndSelfCareArticles.length, 5);

      for (final guide in CareContent.productSafetyGuides) {
        expect(guide.usageSteps, isNotEmpty);
        expect(guide.cleaningAndDisposal, isNotEmpty);
        expect(guide.safetyNotes, isNotEmpty);
      }

      // Ensure no cure promises in Food & Hydration text
      final allFoodText = CareContent.foodAndHydrationArticles
          .expand((a) => [a.title, a.summary, ...a.bullets, a.safetyTip ?? ''])
          .join(' ')
          .toLowerCase();
      expect(allFoodText.contains('will cure'), false);
      expect(allFoodText.contains('guarantees relief'), false);

      // Ensure warning guidance exists
      expect(
        CareContent.painAndSelfCareArticles.any((a) => a.isWarning),
        true,
      );
    });
  });

  test('DiaryEntry round-trips cleanly through JSON', () {
    final original = DiaryEntry(
      id: 'd1',
      date: DateTime(2026, 12, 31, 20, 0),
      title: 'Cozy evening',
      physicalChanges: 'Mild lower back ache',
      emotionalChanges: 'Calm after resting',
      observations: 'Warm shower helped',
      notes: 'Remember to pack extra water tomorrow.',
      moodTags: const [MoodType.calm, MoodType.tired],
    );

    final restored = DiaryEntry.fromJson(original.toJson());
    expect(restored.id, 'd1');
    expect(restored.title, 'Cozy evening');
    expect(restored.physicalChanges, 'Mild lower back ache');
    expect(restored.emotionalChanges, 'Calm after resting');
    expect(restored.observations, 'Warm shower helped');
    expect(restored.notes, 'Remember to pack extra water tomorrow.');
    expect(restored.moodTags, original.moodTags);
  });

  test('DiaryController supports save, edit, delete, search, and mood filter', () async {
    final repo = InMemoryDiaryRepository();
    final controller = DiaryController(repository: repo);
    await controller.load();

    final e1 = DiaryEntry(
      id: 'd1',
      date: DateTime(2026, 12, 30),
      title: 'Tea and rest',
      physicalChanges: 'Bloated',
      observations: 'Ginger tea felt soothing',
      notes: 'Slept early.',
      moodTags: const [MoodType.calm],
    );
    final e2 = DiaryEntry(
      id: 'd2',
      date: DateTime(2026, 12, 31),
      title: 'Busy morning',
      emotionalChanges: 'A bit anxious before meeting',
      notes: 'Short walk helped.',
      moodTags: const [MoodType.anxious],
    );

    await controller.saveEntry(e1);
    await controller.saveEntry(e2);
    expect(controller.entries.length, 2);

    // Search by keyword
    controller.setSearchQuery('ginger');
    expect(controller.filteredEntries.length, 1);
    expect(controller.filteredEntries.first.id, 'd1');

    // Clear search and filter by mood
    controller.clearFilters();
    controller.setMoodFilter(MoodType.anxious);
    expect(controller.filteredEntries.length, 1);
    expect(controller.filteredEntries.first.id, 'd2');

    // Filter by observations
    controller.clearFilters();
    controller.setOnlyWithObservations(true);
    expect(controller.filteredEntries.length, 1);
    expect(controller.filteredEntries.first.id, 'd1');

    // Edit entry
    controller.clearFilters();
    await controller.saveEntry(e2.copyWith(title: 'Calm afternoon'));
    expect(controller.entries.first.title, 'Calm afternoon');

    // Delete entry
    await controller.deleteEntry('d1');
    expect(controller.entries.length, 1);
    expect((await repo.loadEntries()).length, 1);
  });

  testWidgets('Care Hub navigates through guides and separate product safety pages', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(412, 915);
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

    await tester.tap(find.text('Care'));
    await tester.pumpAndSettle();

    // 1. Period Hygiene Guide
    await tester.ensureVisible(find.text('Period Hygiene Guide'));
    await tester.tap(find.text('Period Hygiene Guide'));
    await tester.pumpAndSettle();
    expect(find.text('Proper sanitary pad usage'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.arrow_back_rounded));
    await tester.pumpAndSettle();

    // 2. Menstrual Product Safety -> Tampons detail
    await tester.ensureVisible(find.text('Menstrual Product Safety'));
    await tester.tap(find.text('Menstrual Product Safety'));
    await tester.pumpAndSettle();
    expect(find.text('Tampons'), findsOneWidget);
    await tester.tap(find.text('Tampons'));
    await tester.pumpAndSettle();
    expect(find.text('How to use safely'), findsOneWidget);
    expect(find.text('Cleaning & disposal'), findsOneWidget);
    expect(find.text('Important safety notes'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.arrow_back_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.arrow_back_rounded));
    await tester.pumpAndSettle();

    // 3. Do's, Don'ts & Myths
    await tester.ensureVisible(find.text("Do's, Don'ts & Myths"));
    await tester.tap(find.text("Do's, Don'ts & Myths"));
    await tester.pumpAndSettle();
    expect(find.text('Menstrual hygiene'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.arrow_back_rounded));
    await tester.pumpAndSettle();

    // 4. Pain & Self-Care
    await tester.ensureVisible(find.text('Pain & Self-Care'));
    await tester.tap(find.text('Pain & Self-Care'));
    await tester.pumpAndSettle();
    expect(find.text('Warm compress and heating pad guidance'), findsOneWidget);
    expect(find.text('When to seek medical advice'), findsOneWidget);
  });

  testWidgets('Personal Health Diary saves, searches, edits, and deletes entries', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final diaryRepo = InMemoryDiaryRepository();

    await tester.pumpWidget(
      FleuviApp(
        profileRepository: InMemoryProfileRepository(
          const UserProfile(onboardingCompleted: true, preferredName: 'Maya'),
        ),
        trackingRepository: InMemoryTrackingRepository(),
        cycleRepository: InMemoryCycleRepository(),
        reminderRepository: InMemoryReminderRepository(),
        diaryRepository: diaryRepo,
        securityRepository: InMemorySecurityRepository(),
        notificationClient: FakeNotificationClient(permissionGranted: false),
        biometricAuthClient: FakeBiometricAuthClient(available: false),
        enablePlatformPrivacyChannel: false,
        splashDuration: Duration.zero,
      ),
    );
    await tester.pumpAndSettle();

    // Open dedicated diary from Care tab
    await tester.tap(find.text('Care'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Personal Health Diary'));
    await tester.pumpAndSettle();

    expect(find.text('Your private diary is empty'), findsOneWidget);

    // Write first entry
    await tester.tap(find.text('Write First Entry'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), 'Quiet Sunday');
    await tester.tap(find.text('Calm'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(1), 'Light cramps');
    await tester.enterText(find.byType(TextField).at(4), 'Chamomile tea helped.');
    await tester.tap(find.text('Save Diary Entry'));
    await tester.pumpAndSettle();

    expect(find.text('Quiet Sunday'), findsOneWidget);

    // Search entry (non-matching then matching)
    await tester.enterText(find.byType(TextField).first, 'unrelatedword');
    await tester.pumpAndSettle();
    expect(find.text('No matching diary entries'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, 'Chamomile');
    await tester.pumpAndSettle();
    expect(find.text('Quiet Sunday'), findsOneWidget);

    // Edit entry
    await tester.tap(find.byTooltip('Edit diary'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(0), 'Peaceful Sunday');
    await tester.tap(find.text('Update Entry'));
    await tester.pumpAndSettle();

    // Clear search and verify updated title
    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Peaceful Sunday'), findsOneWidget);

    // Delete entry
    await tester.tap(find.byTooltip('Delete diary'));
    await tester.pumpAndSettle();
    expect(find.text('Delete diary entry?'), findsOneWidget);
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    expect(find.text('Your private diary is empty'), findsOneWidget);
    expect(await diaryRepo.loadEntries(), isEmpty);
  });
}
