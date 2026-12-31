import 'package:flutter/foundation.dart';

import '../../data/models/daily_log_entry.dart';
import '../../data/models/period_cycle.dart';
import '../../data/repositories/cycle_repository.dart';

/// Manages recorded menstrual period start/end ranges privately on-device.
class CycleController extends ChangeNotifier {
  CycleController({required this._repository});

  final CycleRepository _repository;

  List<PeriodCycle> _cycles = const [];
  bool _isLoading = true;
  String? _errorMessage;

  List<PeriodCycle> get cycles => _cycles;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  PeriodCycle? cycleContaining(DateTime date) {
    for (final cycle in _cycles) {
      if (cycle.containsDate(date)) return cycle;
    }
    return null;
  }

  Future<void> load() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _cycles = await _repository.loadCycles();
      _isLoading = false;
      notifyListeners();
    } catch (_) {
      _isLoading = false;
      _errorMessage = 'Could not load your saved period history.';
      notifyListeners();
    }
  }

  /// Validates and saves a new or updated period cycle record.
  /// Returns null on success, or a gentle error message string on failure.
  Future<String?> saveCycle(PeriodCycle cycle) async {
    final today = DailyLogEntry.normalizeDate(DateTime.now());
    if (cycle.startDate.isAfter(today)) {
      return 'Start date cannot be in the future.';
    }
    if (cycle.endDate != null) {
      if (cycle.endDate!.isBefore(cycle.startDate)) {
        return 'End date cannot be earlier than the start date.';
      }
      if (cycle.endDate!.isAfter(today)) {
        return 'End date cannot be in the future.';
      }
    }

    // Prevent exact overlapping ranges with other records
    for (final other in _cycles) {
      if (other.id == cycle.id) continue;
      final aStart = cycle.startDate;
      final aEnd = cycle.endDate ?? cycle.startDate;
      final bStart = other.startDate;
      final bEnd = other.endDate ?? other.startDate;

      final overlaps = !aEnd.isBefore(bStart) && !aStart.isAfter(bEnd);
      if (overlaps) {
        return 'These dates overlap with an existing period record (${PeriodCycle.formatRange(other)}).';
      }
    }

    try {
      final updated = List<PeriodCycle>.from(_cycles)
        ..removeWhere((c) => c.id == cycle.id)
        ..add(cycle.copyWith(updatedAt: DateTime.now()))
        ..sort((a, b) => b.startDate.compareTo(a.startDate));
      await _repository.saveCycles(updated);
      _cycles = updated;
      _errorMessage = null;
      notifyListeners();
      return null;
    } catch (_) {
      return 'Could not save this period record. Please try again.';
    }
  }

  Future<bool> deleteCycle(String id) async {
    try {
      final updated = List<PeriodCycle>.from(_cycles)
        ..removeWhere((c) => c.id == id);
      await _repository.saveCycles(updated);
      _cycles = updated;
      _errorMessage = null;
      notifyListeners();
      return true;
    } catch (_) {
      _errorMessage = 'Could not delete this period record.';
      notifyListeners();
      return false;
    }
  }
}
