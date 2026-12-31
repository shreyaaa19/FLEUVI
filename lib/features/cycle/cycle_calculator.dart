import '../../data/models/daily_log_entry.dart';
import '../../data/models/period_cycle.dart';
import '../../data/models/user_profile.dart';

/// Represents an inclusive estimated date window.
class DateWindow {
  const DateWindow({
    required this.start,
    required this.end,
  });

  final DateTime start;
  final DateTime end;

  bool contains(DateTime date) {
    final d = DailyLogEntry.normalizeDate(date);
    return !d.isBefore(start) && !d.isAfter(end);
  }

  String formatShort() {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    if (start.year == end.year && start.month == end.month) {
      return '${start.day}–${end.day} ${months[start.month - 1]}';
    }
    return '${start.day} ${months[start.month - 1]} – ${end.day} ${months[end.month - 1]}';
  }
}

/// Complete, honest cycle overview computed strictly from real user records
/// (plus the user's own saved onboarding preference only when clearly labeled).
class CycleSummary {
  const CycleSummary({
    this.lastRecordedPeriod,
    this.observedCycleLengths = const [],
    this.averageCycleLengthDays,
    this.cycleLengthFromHistory = false,
    this.averagePeriodDurationDays,
    this.periodDurationFromHistory = false,
    this.currentCycleDay,
    this.estimatedNextPeriodWindow,
    this.estimatedNextPeriodDays,
    this.estimatedOvulationDay,
    this.estimatedFertileWindow,
    this.hasIrregularVariation = false,
    this.hasEnoughDataForFertility = false,
    this.predictionSourceNote,
  });

  final PeriodCycle? lastRecordedPeriod;
  final List<int> observedCycleLengths;
  final int? averageCycleLengthDays;
  final bool cycleLengthFromHistory;
  final int? averagePeriodDurationDays;
  final bool periodDurationFromHistory;
  final int? currentCycleDay;
  final DateWindow? estimatedNextPeriodWindow;
  final Set<String>? estimatedNextPeriodDays;
  final DateTime? estimatedOvulationDay;
  final DateWindow? estimatedFertileWindow;
  final bool hasIrregularVariation;
  final bool hasEnoughDataForFertility;
  final String? predictionSourceNote;

  bool get hasEstimatedPeriod => estimatedNextPeriodWindow != null;
  bool get hasEstimatedFertility =>
      estimatedOvulationDay != null && estimatedFertileWindow != null;

  bool isEstimatedPeriodDay(DateTime date) {
    final key = DailyLogEntry.formatDateKey(date);
    return estimatedNextPeriodDays?.contains(key) ?? false;
  }

  bool isEstimatedOvulationDay(DateTime date) {
    if (estimatedOvulationDay == null) return false;
    return DailyLogEntry.normalizeDate(date) == estimatedOvulationDay;
  }

  bool isEstimatedFertileDay(DateTime date) {
    if (estimatedFertileWindow == null) return false;
    return estimatedFertileWindow!.contains(date);
  }
}

/// Honest, transparent, data-driven cycle math helper.
/// Never invents fake data or claims guaranteed dates.
class CycleCalculator {
  CycleCalculator._();

  static const int _minValidCycleLength = 18;
  static const int _maxValidCycleLength = 60;
  static const int _minFertilityCycleLength = 21;
  static const int _maxFertilityCycleLength = 40;
  static const int _maxActiveCycleDay = 60;

  static CycleSummary calculate({
    required List<PeriodCycle> cycles,
    required UserProfile profile,
    DateTime? referenceDate,
  }) {
    final today = DailyLogEntry.normalizeDate(referenceDate ?? DateTime.now());
    final sorted = List<PeriodCycle>.from(cycles)
      ..sort((a, b) => b.startDate.compareTo(a.startDate));

    final PeriodCycle? lastPeriod = sorted.isNotEmpty ? sorted.first : null;

    // 1. Compute real observed cycle lengths (gaps between consecutive starts)
    final observedLengths = <int>[];
    for (int i = 0; i < sorted.length - 1; i++) {
      final newer = sorted[i];
      final older = sorted[i + 1];
      final diff = newer.startDate.difference(older.startDate).inDays;
      if (diff >= _minValidCycleLength && diff <= _maxValidCycleLength) {
        observedLengths.add(diff);
      }
    }

    int? avgCycleLength;
    bool cycleFromHistory = false;
    bool hasIrregularVariation = false;

    if (observedLengths.isNotEmpty) {
      final total = observedLengths.reduce((a, b) => a + b);
      avgCycleLength = (total / observedLengths.length).round();
      cycleFromHistory = true;

      if (observedLengths.length >= 2) {
        final minLen = observedLengths.reduce((a, b) => a < b ? a : b);
        final maxLen = observedLengths.reduce((a, b) => a > b ? a : b);
        hasIrregularVariation = (maxLen - minLen) >= 7;
      }
    } else if (profile.averageCycleLengthDays != null) {
      avgCycleLength = profile.averageCycleLengthDays;
      cycleFromHistory = false;
    }

    // 2. Compute real observed period durations (from completed cycles)
    final completedDurations = sorted
        .map((c) => c.durationDays)
        .whereType<int>()
        .where((d) => d >= 1 && d <= 15)
        .toList();

    int? avgPeriodDuration;
    bool durationFromHistory = false;

    if (completedDurations.isNotEmpty) {
      final total = completedDurations.reduce((a, b) => a + b);
      avgPeriodDuration = (total / completedDurations.length).round();
      durationFromHistory = true;
    } else if (profile.averagePeriodDurationDays != null) {
      avgPeriodDuration = profile.averagePeriodDurationDays;
      durationFromHistory = false;
    }

    // 3. Determine anchor date for estimates (prefer real logged cycle; fall
    //    back to onboarding lastPeriodStartDate only if explicitly entered).
    final DateTime? anchorStart =
        lastPeriod?.startDate ?? profile.lastPeriodStartDate;

    int? currentCycleDay;
    if (anchorStart != null && !today.isBefore(anchorStart)) {
      final day = today.difference(anchorStart).inDays + 1;
      if (day <= _maxActiveCycleDay) {
        currentCycleDay = day;
      }
    }

    // 4. Compute honest estimated next period RANGE (never a guaranteed date)
    DateWindow? estPeriodWindow;
    Set<String>? estPeriodDayKeys;
    DateTime? estOvulationDay;
    DateWindow? estFertileWindow;
    bool hasEnoughForFertility = false;
    String? sourceNote;

    if (anchorStart != null && avgCycleLength != null) {
      final estCenter = anchorStart.add(Duration(days: avgCycleLength));

      // Widen window honestly when variation is high or data is limited
      int spreadDays;
      if (observedLengths.length >= 2) {
        final minLen = observedLengths.reduce((a, b) => a < b ? a : b);
        final maxLen = observedLengths.reduce((a, b) => a > b ? a : b);
        spreadDays = ((maxLen - minLen) / 2).ceil().clamp(2, 5);
      } else {
        spreadDays = 3;
      }

      estPeriodWindow = DateWindow(
        start: estCenter.subtract(Duration(days: spreadDays)),
        end: estCenter.add(Duration(days: spreadDays)),
      );

      // Highlight the estimated bleeding days on the calendar
      final estDuration = (avgPeriodDuration ?? 5).clamp(2, 10);
      estPeriodDayKeys = <String>{};
      for (int i = 0; i < estDuration; i++) {
        estPeriodDayKeys.add(
          DailyLogEntry.formatDateKey(estCenter.add(Duration(days: i))),
        );
      }

      // 5. Estimated ovulation & fertile window ONLY with real cycle history
      //    (at least 2 recorded periods => 1+ observed cycle length in range).
      if (cycleFromHistory &&
          lastPeriod != null &&
          avgCycleLength >= _minFertilityCycleLength &&
          avgCycleLength <= _maxFertilityCycleLength) {
        hasEnoughForFertility = true;
        estOvulationDay = estCenter.subtract(const Duration(days: 14));
        estFertileWindow = DateWindow(
          start: estOvulationDay.subtract(const Duration(days: 4)),
          end: estOvulationDay.add(const Duration(days: 1)),
        );
      }

      if (cycleFromHistory) {
        sourceNote = hasIrregularVariation
            ? 'Based on your recorded cycles (your cycle lengths vary, so a wider range is shown).'
            : 'Based on ${observedLengths.length} observed ${observedLengths.length == 1 ? "cycle interval" : "cycle intervals"} from your logs.';
      } else {
        sourceNote =
            'Based on your saved setup length. Log more periods to refine this estimate.';
      }
    } else if (anchorStart != null && avgCycleLength == null) {
      sourceNote =
          'Add an average cycle length or log another period to see an estimated window.';
    } else {
      sourceNote =
          'Log at least one period to see an estimated next period window.';
    }

    return CycleSummary(
      lastRecordedPeriod: lastPeriod,
      observedCycleLengths: observedLengths,
      averageCycleLengthDays: avgCycleLength,
      cycleLengthFromHistory: cycleFromHistory,
      averagePeriodDurationDays: avgPeriodDuration,
      periodDurationFromHistory: durationFromHistory,
      currentCycleDay: currentCycleDay,
      estimatedNextPeriodWindow: estPeriodWindow,
      estimatedNextPeriodDays: estPeriodDayKeys,
      estimatedOvulationDay: estOvulationDay,
      estimatedFertileWindow: estFertileWindow,
      hasIrregularVariation: hasIrregularVariation,
      hasEnoughDataForFertility: hasEnoughForFertility,
      predictionSourceNote: sourceNote,
    );
  }

  /// Calculates the gap in days between a cycle and the one immediately before it.
  static int? cycleLengthFor(List<PeriodCycle> sortedNewestFirst, int index) {
    if (index < 0 || index >= sortedNewestFirst.length - 1) return null;
    final newer = sortedNewestFirst[index];
    final older = sortedNewestFirst[index + 1];
    final diff = newer.startDate.difference(older.startDate).inDays;
    if (diff < _minValidCycleLength || diff > _maxValidCycleLength) return null;
    return diff;
  }
}
