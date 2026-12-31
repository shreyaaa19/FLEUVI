import 'package:flutter/material.dart';

import '../../core/widgets/fleuvi_section_header.dart';
import '../../data/models/daily_log_entry.dart';
import '../../data/models/menstrual_product.dart';
import '../../data/models/period_cycle.dart';
import '../tracking/widgets/tracking_history_list.dart';
import 'cycle_calculator.dart';
import 'cycle_controller.dart';
import 'widgets/cycle_overview_card.dart';
import 'widgets/day_detail_sheet.dart';
import 'widgets/period_calendar_widget.dart';
import 'widgets/period_entry_sheet.dart';
import 'widgets/period_history_list.dart';

/// Phase 4 interactive Cycle tab:
/// - Monthly calendar with color-coded highlights & legend
/// - Honest cycle stats & estimated windows (only from real saved data)
/// - Previous cycle history (edit/delete)
/// - Previous daily tracking records (edit/delete)
class CycleScreen extends StatefulWidget {
  const CycleScreen({
    super.key,
    required this.cycleController,
    required this.summary,
    required this.entries,
    required this.onAddToday,
    required this.onOpenDailyForDate,
    required this.onEditEntry,
    required this.onDeleteEntry,
    required this.onCycleChangedMessage,
    this.onProductsSelected,
  });

  final CycleController cycleController;
  final CycleSummary summary;
  final List<DailyLogEntry> entries;
  final VoidCallback onAddToday;
  final ValueChanged<DateTime> onOpenDailyForDate;
  final ValueChanged<DailyLogEntry> onEditEntry;
  final ValueChanged<DailyLogEntry> onDeleteEntry;
  final ValueChanged<String> onCycleChangedMessage;
  final ValueChanged<List<MenstrualProduct>>? onProductsSelected;

  @override
  State<CycleScreen> createState() => _CycleScreenState();
}

class _CycleScreenState extends State<CycleScreen> {
  late DateTime _displayedMonth;
  late DateTime _selectedDate;

  @override
  void initState() {
    super.initState();
    final today = DailyLogEntry.normalizeDate(DateTime.now());
    _displayedMonth = DateTime(today.year, today.month, 1);
    _selectedDate = today;
  }

  void _previousMonth() {
    setState(() {
      _displayedMonth = DateTime(
        _displayedMonth.year,
        _displayedMonth.month - 1,
        1,
      );
    });
  }

  void _nextMonth() {
    setState(() {
      _displayedMonth = DateTime(
        _displayedMonth.year,
        _displayedMonth.month + 1,
        1,
      );
    });
  }

  void _jumpToToday() {
    final today = DailyLogEntry.normalizeDate(DateTime.now());
    setState(() {
      _displayedMonth = DateTime(today.year, today.month, 1);
      _selectedDate = today;
    });
  }

  DailyLogEntry? _entryFor(DateTime date) {
    final key = DailyLogEntry.formatDateKey(date);
    for (final entry in widget.entries) {
      if (entry.dateKey == key) return entry;
    }
    return null;
  }

  Future<void> _openPeriodSheet({
    PeriodCycle? existingCycle,
    DateTime? suggestedStartDate,
  }) async {
    final savedCycle = await showPeriodEntrySheet(
      context,
      controller: widget.cycleController,
      existingCycle: existingCycle,
      suggestedStartDate: suggestedStartDate,
    );
    if (savedCycle != null && mounted) {
      if (savedCycle.products.isNotEmpty) {
        widget.onProductsSelected?.call(savedCycle.products);
      }
      widget.onCycleChangedMessage('Cycle history updated privately.');
    }
  }

  Future<void> _handleDeleteCycle(PeriodCycle cycle) async {
    final ok = await widget.cycleController.deleteCycle(cycle.id);
    if (ok && mounted) {
      widget.onCycleChangedMessage('Period record deleted.');
    }
  }

  void _handleSelectDate(DateTime date) {
    setState(() => _selectedDate = date);
    final matchingCycle = widget.cycleController.cycleContaining(date);
    final dailyLog = _entryFor(date);

    showDayDetailSheet(
      context,
      date: date,
      matchingCycle: matchingCycle,
      dailyLog: dailyLog,
      summary: widget.summary,
      onLogOrEditPeriod: () => _openPeriodSheet(
        existingCycle: matchingCycle,
        suggestedStartDate: date,
      ),
      onLogOrEditDaily: () => widget.onOpenDailyForDate(date),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final cycles = widget.cycleController.cycles;

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Cycle', style: textTheme.displaySmall),
              const SizedBox(height: 4),
              Text(
                'Your interactive calendar, cycle history, and daily logs.',
                style: textTheme.bodyMedium,
              ),
              const SizedBox(height: 18),

              // 1. Cycle overview & honest estimates
              CycleOverviewCard(
                summary: widget.summary,
                onLogPeriod: () => _openPeriodSheet(),
                onLogToday: widget.onAddToday,
              ),

              const SizedBox(height: 20),

              // 2. Interactive Monthly Period Calendar + Legend
              PeriodCalendarWidget(
                displayedMonth: _displayedMonth,
                cycles: cycles,
                entries: widget.entries,
                summary: widget.summary,
                selectedDate: _selectedDate,
                onPreviousMonth: _previousMonth,
                onNextMonth: _nextMonth,
                onJumpToToday: _jumpToToday,
                onSelectDate: _handleSelectDate,
              ),

              const SizedBox(height: 24),

              // 3. Previous Cycle History
              FleuviSectionHeader(
                title: 'Previous cycle history',
                subtitle: cycles.isEmpty
                    ? 'Record your periods to see history and averages'
                    : '${cycles.length} ${cycles.length == 1 ? "period" : "periods"} recorded',
                actionLabel: '+ Log period',
                onActionTap: () => _openPeriodSheet(),
              ),
              const SizedBox(height: 12),
              PeriodHistoryList(
                cycles: cycles,
                onEdit: (cycle) => _openPeriodSheet(existingCycle: cycle),
                onDelete: _handleDeleteCycle,
              ),

              const SizedBox(height: 24),

              // 4. Previous Daily Tracking Records (Phase 3 preserved)
              FleuviSectionHeader(
                title: 'Previous tracking records',
                subtitle: widget.entries.isEmpty
                    ? 'Tap "Log Today" to save your first check-in'
                    : '${widget.entries.length} ${widget.entries.length == 1 ? "entry" : "entries"} saved privately',
                actionLabel: widget.entries.isEmpty ? null : '+ Add',
                onActionTap: widget.entries.isEmpty ? null : widget.onAddToday,
              ),
              const SizedBox(height: 12),
              TrackingHistoryList(
                entries: widget.entries,
                onEdit: widget.onEditEntry,
                onDelete: widget.onDeleteEntry,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
