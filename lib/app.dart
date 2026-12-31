import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'core/constants/app_constants.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/web_demo_banner.dart';
import 'data/models/user_profile.dart';
import 'data/repositories/cycle_repository.dart';
import 'data/repositories/diary_repository.dart';
import 'data/repositories/profile_repository.dart';
import 'data/repositories/reminder_repository.dart';
import 'data/repositories/security_repository.dart';
import 'data/repositories/tracking_repository.dart';
import 'data/services/biometric_auth_client.dart';
import 'data/services/notification_client.dart';
import 'features/navigation/main_shell.dart';
import 'features/onboarding/onboarding_flow_screen.dart';
import 'features/security/app_lock_screen.dart';
import 'features/security/security_controller.dart';
import 'features/splash/splash_screen.dart';

/// Root widget for FLEUVI.
/// Handles animated launch splash, startup profile loading, optional App Lock
/// (PIN & biometrics) with automatic background-lock, and full local data wipe.
class FleuviApp extends StatefulWidget {
  const FleuviApp({
    super.key,
    this.profileRepository,
    this.trackingRepository,
    this.cycleRepository,
    this.reminderRepository,
    this.diaryRepository,
    this.securityRepository,
    this.notificationClient,
    this.biometricAuthClient,
    this.enablePlatformPrivacyChannel = true,
    this.splashDuration = const Duration(milliseconds: 1100),
    this.showWebDemoBanner = kIsWeb,
  });

  final ProfileRepository? profileRepository;
  final TrackingRepository? trackingRepository;
  final CycleRepository? cycleRepository;
  final ReminderRepository? reminderRepository;
  final DiaryRepository? diaryRepository;
  final SecurityRepository? securityRepository;
  final NotificationClient? notificationClient;
  final BiometricAuthClient? biometricAuthClient;
  final bool enablePlatformPrivacyChannel;
  final Duration splashDuration;
  final bool showWebDemoBanner;

  @override
  State<FleuviApp> createState() => _FleuviAppState();
}

class _FleuviAppState extends State<FleuviApp> with WidgetsBindingObserver {
  late final ProfileRepository _repository;
  late final TrackingRepository _trackingRepository;
  late final CycleRepository _cycleRepository;
  late final ReminderRepository _reminderRepository;
  late final DiaryRepository _diaryRepository;
  late final SecurityRepository _securityRepository;
  late final NotificationClient _notificationClient;
  late final BiometricAuthClient _biometricClient;
  late final SecurityController _securityController;
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();

  bool _isLoading = true;
  UserProfile? _profile;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _repository = widget.profileRepository ?? SecureProfileRepository();
    _trackingRepository =
        widget.trackingRepository ?? SecureTrackingRepository();
    _cycleRepository = widget.cycleRepository ?? SecureCycleRepository();
    _reminderRepository =
        widget.reminderRepository ?? SecureReminderRepository();
    _diaryRepository = widget.diaryRepository ?? SecureDiaryRepository();
    _securityRepository =
        widget.securityRepository ?? SecureSecurityRepository();
    _notificationClient = widget.notificationClient ??
        (kIsWeb ? WebDemoNotificationClient() : FlutterLocalNotificationClient());
    _biometricClient =
        widget.biometricAuthClient ?? LocalAuthBiometricClient();
    _securityController = SecurityController(
      repository: _securityRepository,
      biometricClient: _biometricClient,
      enablePlatformPrivacyChannel: widget.enablePlatformPrivacyChannel,
    );
    _loadInitialState();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _securityController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      _securityController.lockIfEnabled();
    }
  }

  Future<void> _loadInitialState() async {
    final futures = <Future<Object?>>[
      _repository.loadProfile(),
      _securityController.load(),
    ];
    if (widget.splashDuration > Duration.zero) {
      futures.add(Future<void>.delayed(widget.splashDuration));
    }
    final results = await Future.wait(futures);
    if (!mounted) return;
    setState(() {
      _profile = results[0] as UserProfile?;
      _isLoading = false;
    });
  }

  void _handleOnboardingCompleted(UserProfile profile) {
    setState(() => _profile = profile);
  }

  void _handleProfileUpdated(UserProfile profile) {
    setState(() => _profile = profile);
  }

  Future<void> _handleDeleteAllData() async {
    try {
      await _notificationClient.cancelAll();
    } catch (_) {}
    await Future.wait([
      _repository.clearProfile(),
      _trackingRepository.clearAll(),
      _cycleRepository.clearAll(),
      _reminderRepository.clearAll(),
      _diaryRepository.clearAll(),
      _securityController.resetAllSecurity(),
    ]);
    if (!mounted) return;
    setState(() => _profile = null);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: _navigatorKey,
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      builder: (context, child) {
        final content = child ?? const SizedBox.shrink();
        if (widget.showWebDemoBanner) {
          return WebDemoFrame(
            navigatorKey: _navigatorKey,
            child: content,
          );
        }
        return content;
      },
      home: ListenableBuilder(
        listenable: _securityController,
        builder: (context, _) => AnimatedSwitcher(
          duration: const Duration(milliseconds: 350),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          child: _buildHome(),
        ),
      ),
    );
  }

  Widget _buildHome() {
    if (_isLoading) {
      return const FleuviSplashScreen(key: ValueKey('splash'));
    }

    if (_securityController.isLocked) {
      return AppLockScreen(
        key: const ValueKey('app_lock'),
        controller: _securityController,
      );
    }

    final profile = _profile;
    if (profile == null || !profile.onboardingCompleted) {
      return OnboardingFlowScreen(
        key: const ValueKey('onboarding'),
        repository: _repository,
        initialProfile: profile,
        onCompleted: _handleOnboardingCompleted,
      );
    }

    return MainShell(
      key: const ValueKey('main_shell'),
      repository: _repository,
      trackingRepository: _trackingRepository,
      cycleRepository: _cycleRepository,
      reminderRepository: _reminderRepository,
      diaryRepository: _diaryRepository,
      securityController: _securityController,
      notificationClient: _notificationClient,
      profile: profile,
      onProfileUpdated: _handleProfileUpdated,
      onDeleteAllData: _handleDeleteAllData,
    );
  }
}
