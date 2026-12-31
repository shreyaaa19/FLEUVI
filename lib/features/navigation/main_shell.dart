import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../data/models/daily_log_entry.dart';
import '../../data/models/user_profile.dart';
import '../../data/repositories/cycle_repository.dart';
import '../../data/repositories/diary_repository.dart';
import '../../data/repositories/profile_repository.dart';
import '../../data/repositories/reminder_repository.dart';
import '../../data/repositories/tracking_repository.dart';
import '../../data/services/data_export_service.dart';
import '../../data/services/notification_client.dart';
import '../care/care_screen.dart';
import '../cycle/cycle_calculator.dart';
import '../cycle/cycle_controller.dart';
import '../cycle/cycle_screen.dart';
import '../diary/diary_controller.dart';
import '../diary/health_diary_screen.dart';
import '../home/home_screen.dart';
import '../onboarding/onboarding_flow_screen.dart';
import '../profile/profile_screen.dart';
import '../reminders/reminders_controller.dart';
import '../reminders/reminders_screen.dart';
import '../security/app_lock_settings_screen.dart';
import '../security/data_management_screen.dart';
import '../security/privacy_security_screen.dart';
import '../security/security_controller.dart';
import '../subscription/subscription_info_screen.dart';
import '../tracking/daily_tracking_screen.dart';
import '../tracking/tracking_controller.dart';

/// Main app shell with FLEUVI's 4 bottom navigation tabs:
/// Home, Cycle, Care, and Profile.
class MainShell extends StatefulWidget {
  const MainShell({
    super.key,
    required this.repository,
    required this.trackingRepository,
    required this.cycleRepository,
    required this.reminderRepository,
    required this.diaryRepository,
    required this.securityController,
    required this.notificationClient,
    required this.profile,
    required this.onProfileUpdated,
    required this.onDeleteAllData,
  });

  final ProfileRepository repository;
  final TrackingRepository trackingRepository;
  final CycleRepository cycleRepository;
  final ReminderRepository reminderRepository;
  final DiaryRepository diaryRepository;
  final SecurityController securityController;
  final NotificationClient notificationClient;
  final UserProfile profile;
  final ValueChanged<UserProfile> onProfileUpdated;
  final Future<void> Function() onDeleteAllData;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  late final TrackingController _trackingController;
  late final CycleController _cycleController;
  late final RemindersController _remindersController;
  late final DiaryController _diaryController;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _trackingController = TrackingController(
      repository: widget.trackingRepository,
    );
    _cycleController = CycleController(
      repository: widget.cycleRepository,
    );
    _diaryController = DiaryController(
      repository: widget.diaryRepository,
    );
    _remindersController = RemindersController(
      repository: widget.reminderRepository,
      notificationClient: widget.notificationClient,
      initialProfile: widget.profile,
    );
    _initControllers();
  }

  Future<void> _initControllers() async {
    await Future.wait([
      _trackingController.load(),
      _cycleController.load(),
      _diaryController.load(),
    ]);
    if (!mounted) return;
    final summary = CycleCalculator.calculate(
      cycles: _cycleController.cycles,
      profile: widget.profile,
    );
    await _remindersController.load(cycleSummary: summary);
    _cycleController.addListener(_syncRemindersWithCycle);
  }

  void _syncRemindersWithCycle() {
    final summary = CycleCalculator.calculate(
      cycles: _cycleController.cycles,
      profile: widget.profile,
    );
    _remindersController.updateCycleSummary(summary);
  }

  @override
  void dispose() {
    _cycleController.removeListener(_syncRemindersWithCycle);
    _trackingController.dispose();
    _cycleController.dispose();
    _diaryController.dispose();
    _remindersController.dispose();
    super.dispose();
  }

  void _selectTab(int index) {
    if (_selectedIndex == index) return;
    setState(() => _selectedIndex = index);
  }

  void _showSnack(String message) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 2),
        backgroundColor: AppColors.plumText,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    );
  }

  Future<void> _openPreferencesEditor({int startAtStep = 1}) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (routeContext) => OnboardingFlowScreen(
          repository: widget.repository,
          initialProfile: widget.profile,
          isEditing: true,
          startAtStep: startAtStep,
          onCompleted: (updated) {
            widget.onProfileUpdated(updated);
            Navigator.of(routeContext).pop();
            _showSnack('Preferences saved privately on your phone.');
          },
        ),
      ),
    );
  }

  Future<void> _openDailyTracking({
    DateTime? date,
    bool focusDiary = false,
  }) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => DailyTrackingScreen(
          controller: _trackingController,
          initialDate: date ?? DateTime.now(),
          focusDiary: focusDiary,
        ),
      ),
    );
    if (saved == true && mounted) {
      _showSnack('Daily entry updated privately on your phone.');
    }
  }

  Future<void> _openRemindersScreen() async {
    final summary = CycleCalculator.calculate(
      cycles: _cycleController.cycles,
      profile: widget.profile,
    );
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => RemindersScreen(
          controller: _remindersController,
          cycleSummary: summary,
        ),
      ),
    );
  }

  Future<void> _openHealthDiary() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => HealthDiaryScreen(controller: _diaryController),
      ),
    );
  }

  Future<void> _openAppLockSettings() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => AppLockSettingsScreen(
          controller: widget.securityController,
        ),
      ),
    );
  }

  Future<void> _openDataManagement() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (routeContext) => DataManagementScreen(
          cycleCount: _cycleController.cycles.length,
          dailyLogCount: _trackingController.entries.length,
          diaryCount: _diaryController.entries.length,
          buildFullExportJson: () => DataExportService.buildFullExportJson(
            profile: widget.profile,
            dailyLogs: _trackingController.entries,
            cycles: _cycleController.cycles,
            diaryEntries: _diaryController.entries,
            reminderSettings: _remindersController.settings,
          ),
          buildCycleAndDiaryExportJson: () =>
              DataExportService.buildCycleAndDiaryExportJson(
            cycles: _cycleController.cycles,
            diaryEntries: _diaryController.entries,
          ),
          onManageDiaryEntries: _openHealthDiary,
          onDeleteAllData: () async {
            Navigator.of(routeContext).popUntil((r) => r.isFirst);
            await widget.onDeleteAllData();
          },
        ),
      ),
    );
  }

  Future<void> _openPrivacySecurity() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => PrivacySecurityScreen(
          securityController: widget.securityController,
          remindersController: _remindersController,
          onOpenAppLock: _openAppLockSettings,
          onOpenDataManagement: _openDataManagement,
        ),
      ),
    );
  }

  Future<void> _openSubscriptionInfo() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => SubscriptionInfoScreen(
          info: widget.securityController.subscriptionInfo,
        ),
      ),
    );
  }

  Future<void> _deleteEntry(DailyLogEntry entry) async {
    final ok = await _trackingController.deleteEntry(entry.dateKey);
    if (ok && mounted) {
      _showSnack('Tracking record deleted.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([
        _trackingController,
        _cycleController,
        _remindersController,
        _diaryController,
        widget.securityController,
      ]),
      builder: (context, _) {
        final summary = CycleCalculator.calculate(
          cycles: _cycleController.cycles,
          profile: widget.profile,
        );

        final pages = <Widget>[
          HomeScreen(
            profile: widget.profile,
            todayEntry: _trackingController.todayEntry,
            cycleSummary: summary,
            remindersController: _remindersController,
            onNavigateToTab: _selectTab,
            onEditPreferences: () => _openPreferencesEditor(startAtStep: 1),
            onOpenTracking: ({bool focusDiary = false}) =>
                _openDailyTracking(focusDiary: focusDiary),
            onOpenReminders: _openRemindersScreen,
            onOpenDiary: _openHealthDiary,
          ),
          CycleScreen(
            cycleController: _cycleController,
            summary: summary,
            entries: _trackingController.entries,
            onAddToday: () => _openDailyTracking(),
            onOpenDailyForDate: (date) => _openDailyTracking(date: date),
            onEditEntry: (entry) => _openDailyTracking(date: entry.date),
            onDeleteEntry: _deleteEntry,
            onCycleChangedMessage: _showSnack,
            onProductsSelected: (products) =>
                _remindersController.setProductsFromPeriod(products),
          ),
          CareScreen(
            diaryEntryCount: _diaryController.entries.length,
            onOpenDiary: _openHealthDiary,
          ),
          ProfileScreen(
            profile: widget.profile,
            entryCount: _diaryController.entries.length,
            activeReminderCount:
                _remindersController.lastReport?.scheduledCount ?? 0,
            isAppLockEnabled: widget.securityController.settings.isLockActive,
            subscriptionInfo: widget.securityController.subscriptionInfo,
            onEditPreferences: () => _openPreferencesEditor(startAtStep: 1),
            onEditCycleInfo: () => _openPreferencesEditor(startAtStep: 2),
            onReplayWelcome: () => _openPreferencesEditor(startAtStep: 0),
            onOpenDiary: _openHealthDiary,
            onOpenReminders: _openRemindersScreen,
            onOpenPrivacy: _openPrivacySecurity,
            onOpenAppLock: _openAppLockSettings,
            onOpenDataManagement: _openDataManagement,
            onOpenSubscription: _openSubscriptionInfo,
          ),
        ];

        return Container(
          decoration: const BoxDecoration(
            gradient: AppColors.backgroundGradient,
          ),
          child: Scaffold(
            backgroundColor: Colors.transparent,
            body: SafeArea(
              bottom: false,
              child: IndexedStack(
                index: _selectedIndex,
                children: List.generate(
                  pages.length,
                  (index) => AnimatedOpacity(
                    opacity: _selectedIndex == index ? 1.0 : 0.0,
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOutCubic,
                    child: pages[index],
                  ),
                ),
              ),
            ),
            bottomNavigationBar: _FleuviBottomNavBar(
              selectedIndex: _selectedIndex,
              onSelect: _selectTab,
            ),
          ),
        );
      },
    );
  }
}

class _FleuviBottomNavBar extends StatelessWidget {
  const _FleuviBottomNavBar({
    required this.selectedIndex,
    required this.onSelect,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelect;

  static const List<_NavTabItem> _items = [
    _NavTabItem(
      label: 'Home',
      icon: Icons.home_outlined,
      activeIcon: Icons.home_rounded,
    ),
    _NavTabItem(
      label: 'Cycle',
      icon: Icons.calendar_today_outlined,
      activeIcon: Icons.calendar_month_rounded,
    ),
    _NavTabItem(
      label: 'Care',
      icon: Icons.spa_outlined,
      activeIcon: Icons.spa_rounded,
    ),
    _NavTabItem(
      label: 'Profile',
      icon: Icons.person_outline_rounded,
      activeIcon: Icons.person_rounded,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.pureWhite,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        border: const Border(
          top: BorderSide(color: AppColors.hairline, width: 1),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.blushRose.withValues(alpha: 0.08),
            blurRadius: 20,
            offset: const Offset(0, -6),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          child: Row(
            children: List.generate(_items.length, (index) {
              final item = _items[index];
              final isSelected = index == selectedIndex;

              return Expanded(
                child: Semantics(
                  button: true,
                  selected: isSelected,
                  label: item.label,
                  child: InkWell(
                    onTap: () => onSelect(index),
                    borderRadius: BorderRadius.circular(20),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeOutCubic,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.blushSoft
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            isSelected ? item.activeIcon : item.icon,
                            size: 22,
                            color: isSelected
                                ? AppColors.blushRose
                                : AppColors.plumLight,
                          ),
                          const SizedBox(height: 3),
                          Text(
                            item.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.labelMedium?.copyWith(
                              fontSize: 11.5,
                              fontWeight: isSelected
                                  ? FontWeight.w800
                                  : FontWeight.w600,
                              color: isSelected
                                  ? AppColors.blushRose
                                  : AppColors.plumLight,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

class _NavTabItem {
  const _NavTabItem({
    required this.label,
    required this.icon,
    required this.activeIcon,
  });

  final String label;
  final IconData icon;
  final IconData activeIcon;
}
