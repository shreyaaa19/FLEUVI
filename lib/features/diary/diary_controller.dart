import 'package:flutter/foundation.dart';

import '../../data/models/daily_log_entry.dart';
import '../../data/models/diary_entry.dart';
import '../../data/repositories/diary_repository.dart';

/// Manages the dedicated private Personal Health Diary:
/// loading, saving, editing, deleting, keyword search, and mood/section filtering.
class DiaryController extends ChangeNotifier {
  DiaryController({required this._repository});

  final DiaryRepository _repository;

  List<DiaryEntry> _entries = const [];
  bool _isLoading = true;
  String? _errorMessage;
  String _searchQuery = '';
  MoodType? _selectedMoodFilter;
  bool _onlyWithObservations = false;

  List<DiaryEntry> get entries => _entries;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;
  MoodType? get selectedMoodFilter => _selectedMoodFilter;
  bool get onlyWithObservations => _onlyWithObservations;

  bool get hasActiveFilters =>
      _searchQuery.trim().isNotEmpty ||
      _selectedMoodFilter != null ||
      _onlyWithObservations;

  List<DiaryEntry> get filteredEntries {
    return _entries.where((entry) {
      if (!entry.matchesQuery(_searchQuery)) return false;
      if (_selectedMoodFilter != null &&
          !entry.moodTags.contains(_selectedMoodFilter)) {
        return false;
      }
      if (_onlyWithObservations && entry.observations.trim().isEmpty) {
        return false;
      }
      return true;
    }).toList();
  }

  Future<void> load() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _entries = await _repository.loadEntries();
      _isLoading = false;
      notifyListeners();
    } catch (_) {
      _isLoading = false;
      _errorMessage = 'Could not load your diary entries on this device.';
      notifyListeners();
    }
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setMoodFilter(MoodType? mood) {
    _selectedMoodFilter = _selectedMoodFilter == mood ? null : mood;
    notifyListeners();
  }

  void setOnlyWithObservations(bool value) {
    _onlyWithObservations = value;
    notifyListeners();
  }

  void clearFilters() {
    _searchQuery = '';
    _selectedMoodFilter = null;
    _onlyWithObservations = false;
    notifyListeners();
  }

  Future<bool> saveEntry(DiaryEntry entry) async {
    _errorMessage = null;
    try {
      final stamped = entry.copyWith(updatedAt: DateTime.now());
      final updated = List<DiaryEntry>.from(_entries)
        ..removeWhere((e) => e.id == stamped.id)
        ..add(stamped)
        ..sort((a, b) {
          final cmp = b.date.compareTo(a.date);
          return cmp != 0 ? cmp : b.updatedAt.compareTo(a.updatedAt);
        });
      await _repository.saveEntries(updated);
      _entries = updated;
      notifyListeners();
      return true;
    } catch (_) {
      _errorMessage = 'Could not save your diary entry. Please try again.';
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteEntry(String id) async {
    _errorMessage = null;
    try {
      final updated = List<DiaryEntry>.from(_entries)
        ..removeWhere((e) => e.id == id);
      await _repository.saveEntries(updated);
      _entries = updated;
      notifyListeners();
      return true;
    } catch (_) {
      _errorMessage = 'Could not delete this diary entry. Please try again.';
      notifyListeners();
      return false;
    }
  }
}
