import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/fleuvi_button.dart';
import '../../core/widgets/fleuvi_icon_badge.dart';
import '../../core/widgets/fleuvi_tag_pill.dart';
import '../../data/models/user_profile.dart';
import '../../data/repositories/profile_repository.dart';
import 'onboarding_controller.dart';
import 'steps/cycle_info_step.dart';
import 'steps/period_goals_step.dart';
import 'steps/personalisation_step.dart';
import 'steps/privacy_step.dart';
import 'steps/reminders_step.dart';
import 'steps/welcome_step.dart';

/// Smooth 6-step onboarding flow (also reusable to edit saved preferences later).
class OnboardingFlowScreen extends StatefulWidget {
  const OnboardingFlowScreen({
    super.key,
    required this.repository,
    required this.onCompleted,
    this.initialProfile,
    this.isEditing = false,
    this.startAtStep = 0,
  });

  final ProfileRepository repository;
  final ValueChanged<UserProfile> onCompleted;
  final UserProfile? initialProfile;
  final bool isEditing;
  final int startAtStep;

  @override
  State<OnboardingFlowScreen> createState() => _OnboardingFlowScreenState();
}

class _OnboardingFlowScreenState extends State<OnboardingFlowScreen> {
  late final OnboardingController _controller;
  late final PageController _pageController;

  @override
  void initState() {
    super.initState();
    _controller = OnboardingController(
      repository: widget.repository,
      initialProfile: widget.initialProfile,
      isEditing: widget.isEditing,
    );
    _controller.setStep(widget.startAtStep);
    _pageController = PageController(initialPage: widget.startAtStep);
  }

  @override
  void dispose() {
    _pageController.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _goToStep(int index) {
    final target = index.clamp(0, OnboardingController.totalSteps - 1);
    _controller.setStep(target);
    _pageController.animateToPage(
      target,
      duration: const Duration(milliseconds: 340),
      curve: Curves.easeOutCubic,
    );
  }

  void _handleBack() {
    if (_controller.currentStep > 0) {
      if (widget.isEditing && _controller.currentStep == widget.startAtStep) {
        Navigator.of(context).maybePop();
        return;
      }
      _goToStep(_controller.currentStep - 1);
    } else if (widget.isEditing) {
      Navigator.of(context).maybePop();
    }
  }

  Future<void> _handleFinish() async {
    final saved = await _controller.completeAndSave();
    if (!mounted || saved == null) return;
    widget.onCompleted(saved);
  }

  void _showExistingAccountSheet() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      backgroundColor: AppColors.softWhite,
      builder: (sheetContext) {
        final textTheme = Theme.of(sheetContext).textTheme;

        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 6, 24, 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const FleuviIconBadge(
                  icon: Icons.cloud_off_rounded,
                  backgroundColor: AppColors.lavenderSoft,
                  iconColor: AppColors.lavenderDeep,
                  size: 60,
                  iconSize: 28,
                ),
                const SizedBox(height: 14),
                const FleuviTagPill(
                  label: 'Local-only privacy',
                  backgroundColor: AppColors.lavenderSoft,
                  textColor: AppColors.lavenderDeep,
                ),
                const SizedBox(height: 12),
                Text(
                  'No cloud account needed yet',
                  textAlign: TextAlign.center,
                  style: textTheme.headlineSmall,
                ),
                const SizedBox(height: 8),
                Text(
                  'Right now FLEUVI stores everything privately on this phone '
                  'so no login or email is required. Optional encrypted cloud '
                  'sync can be added later if you ever want it.',
                  textAlign: TextAlign.center,
                  style: textTheme.bodyMedium,
                ),
                const SizedBox(height: 22),
                FleuviButton(
                  label: 'Set up on this phone',
                  expand: true,
                  onPressed: () {
                    Navigator.of(sheetContext).pop();
                    _goToStep(1);
                  },
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () => Navigator.of(sheetContext).pop(),
                  child: Text(
                    'Close',
                    style: textTheme.bodyMedium?.copyWith(
                      color: AppColors.plumMuted,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFFFF0F5),
            Color(0xFFF6EEFC),
            Color(0xFFFFF8F1),
          ],
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: ListenableBuilder(
            listenable: _controller,
            builder: (context, _) {
              final profile = _controller.profile;

              return PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                onPageChanged: _controller.setStep,
                children: [
                  WelcomeStep(
                    isEditing: widget.isEditing,
                    onGetStarted: () => _goToStep(1),
                    onExistingAccount: _showExistingAccountSheet,
                  ),
                  PersonalisationStep(
                    initialName: profile.preferredName,
                    onNameChanged: _controller.setPreferredName,
                    onNext: () => _goToStep(2),
                    onSkip: () {
                      _controller.skipPreferredName();
                      _goToStep(2);
                    },
                    onBack: _handleBack,
                  ),
                  CycleInfoStep(
                    lastPeriodDate: profile.lastPeriodStartDate,
                    lastPeriodUnknown: _controller.lastPeriodUnknown,
                    cycleLengthDays: profile.averageCycleLengthDays,
                    cycleLengthUnknown: _controller.cycleLengthUnknown,
                    periodDurationDays: profile.averagePeriodDurationDays,
                    periodDurationUnknown: _controller.periodDurationUnknown,
                    onSelectLastPeriodDate: _controller.setLastPeriodDate,
                    onToggleLastPeriodUnknown: _controller.setLastPeriodUnknown,
                    onChangeCycleLength: _controller.setAverageCycleLength,
                    onToggleCycleLengthUnknown:
                        _controller.setCycleLengthUnknown,
                    onChangePeriodDuration:
                        _controller.setAveragePeriodDuration,
                    onTogglePeriodDurationUnknown:
                        _controller.setPeriodDurationUnknown,
                    onNext: () => _goToStep(3),
                    onSkip: () => _goToStep(3),
                    onBack: _handleBack,
                  ),
                  PeriodGoalsStep(
                    selectedGoals: profile.goals,
                    onToggleGoal: _controller.toggleGoal,
                    onNext: () => _goToStep(4),
                    onSkip: () => _goToStep(4),
                    onBack: _handleBack,
                  ),
                  RemindersStep(
                    reminders: profile.reminders,
                    onChanged: _controller.updateReminders,
                    onNext: () => _goToStep(5),
                    onSkip: () => _goToStep(5),
                    onBack: _handleBack,
                  ),
                  PrivacyStep(
                    isSaving: _controller.isSaving,
                    errorMessage: _controller.saveError,
                    isEditing: widget.isEditing,
                    onFinish: _handleFinish,
                    onBack: _handleBack,
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
