import 'package:flutter/foundation.dart';

import '../../data/models/daily_log_entry.dart';
import '../../data/repositories/tracking_repository.dart';

/// Manages daily period, pain, symptom, mood, and diary records on-device.
class TrackingController extends ChangeNotifier {
  TrackingController({required this._repository});

  final TrackingRepository _repository;

  List<DailyLogEntry> _entries = const [];
  bool _isLoading = true;
  String? _errorMessage;

  List<DailyLogEntry> get entries => _entries;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  DailyLogEntry? get todayEntry => entryForDate(DateTime.now());

  DailyLogEntry? entryForDate(DateTime date) {
    final key = DailyLogEntry.formatDateKey(date);
    for (final entry in _entries) {
      if (entry.dateKey == key) return entry;
    }
    return null;
  }

  Future<void> load() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _entries = await _repository.loadAllEntries();
      _isLoading = false;
      notifyListeners();
    } catch (_) {
      _isLoading = false;
      _errorMessage = 'Could not load your saved entries on this device.';
      notifyListeners();
    }
  }

  Future<bool> saveEntry(DailyLogEntry entry) async {
    _errorMessage = null;
    try {
      final stamped = entry.copyWith(updatedAt: DateTime.now());
      await _repository.saveEntry(stamped);
      _entries = await _repository.loadAllEntries();
      notifyListeners();
      return true;
    } catch (_) {
      _errorMessage = 'Could not save this entry. Please try again.';
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteEntry(String dateKey) async {
    _errorMessage = null;
    try {
      await _repository.deleteEntry(dateKey);
      _entries = await _repository.loadAllEntries();
      notifyListeners();
      return true;
    } catch (_) {
      _errorMessage = 'Could not delete this entry. Please try again.';
      notifyListeners();
      return false;
    }
  }
}
