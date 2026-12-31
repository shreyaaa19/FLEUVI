import 'package:flutter/material.dart';

import '../../data/models/user_profile.dart';
import '../../data/repositories/profile_repository.dart';

/// Manages state across FLEUVI's 6-step onboarding and preference editor flow.
class OnboardingController extends ChangeNotifier {
  OnboardingController({
    required this._repository,
    UserProfile? initialProfile,
    this.isEditing = false,
  })  : _profile = initialProfile ?? const UserProfile(),
        _lastPeriodUnknown = initialProfile == null
            ? false
            : initialProfile.lastPeriodStartDate == null,
        _cycleLengthUnknown = initialProfile == null
            ? false
            : initialProfile.averageCycleLengthDays == null,
        _periodDurationUnknown = initialProfile == null
            ? false
            : initialProfile.averagePeriodDurationDays == null;

  static const int totalSteps = 6;

  final ProfileRepository _repository;
  final bool isEditing;

  UserProfile _profile;
  int _currentStep = 0;
  bool _isSaving = false;
  String? _saveError;

  bool _lastPeriodUnknown;
  bool _cycleLengthUnknown;
  bool _periodDurationUnknown;

  UserProfile get profile => _profile;
  int get currentStep => _currentStep;
  bool get isSaving => _isSaving;
  String? get saveError => _saveError;

  bool get lastPeriodUnknown => _lastPeriodUnknown;
  bool get cycleLengthUnknown => _cycleLengthUnknown;
  bool get periodDurationUnknown => _periodDurationUnknown;

  void setStep(int index) {
    final clamped = index.clamp(0, totalSteps - 1);
    if (_currentStep == clamped) return;
    _currentStep = clamped;
    notifyListeners();
  }

  void setPreferredName(String? value) {
    final cleaned = value?.trim();
    _profile = _profile.copyWith(
      preferredName: (cleaned == null || cleaned.isEmpty) ? null : cleaned,
    );
    notifyListeners();
  }

  void skipPreferredName() {
    _profile = _profile.copyWith(preferredName: null);
    notifyListeners();
  }

  void setLastPeriodDate(DateTime date) {
    _lastPeriodUnknown = false;
    _profile = _profile.copyWith(
      lastPeriodStartDate: DateTime(date.year, date.month, date.day),
    );
    notifyListeners();
  }

  void setLastPeriodUnknown(bool unknown) {
    _lastPeriodUnknown = unknown;
    if (unknown) {
      _profile = _profile.copyWith(lastPeriodStartDate: null);
    }
    notifyListeners();
  }

  void setAverageCycleLength(int days) {
    _cycleLengthUnknown = false;
    _profile = _profile.copyWith(averageCycleLengthDays: days.clamp(21, 45));
    notifyListeners();
  }

  void setCycleLengthUnknown(bool unknown) {
    _cycleLengthUnknown = unknown;
    if (unknown) {
      _profile = _profile.copyWith(averageCycleLengthDays: null);
    } else if (_profile.averageCycleLengthDays == null) {
      _profile = _profile.copyWith(averageCycleLengthDays: 28);
    }
    notifyListeners();
  }

  void setAveragePeriodDuration(int days) {
    _periodDurationUnknown = false;
    _profile = _profile.copyWith(averagePeriodDurationDays: days.clamp(2, 10));
    notifyListeners();
  }

  void setPeriodDurationUnknown(bool unknown) {
    _periodDurationUnknown = unknown;
    if (unknown) {
      _profile = _profile.copyWith(averagePeriodDurationDays: null);
    } else if (_profile.averagePeriodDurationDays == null) {
      _profile = _profile.copyWith(averagePeriodDurationDays: 5);
    }
    notifyListeners();
  }

  void toggleGoal(PeriodGoal goal) {
    final updated = List<PeriodGoal>.from(_profile.goals);
    if (updated.contains(goal)) {
      updated.remove(goal);
    } else {
      updated.add(goal);
    }
    _profile = _profile.copyWith(goals: updated);
    notifyListeners();
  }

  void updateReminders(ReminderPreferences reminders) {
    _profile = _profile.copyWith(reminders: reminders);
    notifyListeners();
  }

  Future<UserProfile?> completeAndSave() async {
    _isSaving = true;
    _saveError = null;
    notifyListeners();

    try {
      final completedProfile = _profile.copyWith(onboardingCompleted: true);
      await _repository.saveProfile(completedProfile);
      _profile = completedProfile;
      _isSaving = false;
      notifyListeners();
      return completedProfile;
    } catch (_) {
      _isSaving = false;
      _saveError =
          'Could not save your preferences on this device. Please try again.';
      notifyListeners();
      return null;
    }
  }
}
