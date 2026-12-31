import 'dart:convert';

import 'daily_log_entry.dart';
import 'menstrual_product.dart';

/// Represents one recorded menstrual period (start date, optional end date,
/// and optional menstrual product selections).
class PeriodCycle {
  PeriodCycle({
    required this.id,
    required DateTime startDate,
    DateTime? endDate,
    this.products = const [],
    this.note,
    DateTime? updatedAt,
  })  : startDate = DailyLogEntry.normalizeDate(startDate),
        endDate = endDate != null ? DailyLogEntry.normalizeDate(endDate) : null,
        updatedAt = updatedAt ?? DateTime.now();

  final String id;
  final DateTime startDate;
  final DateTime? endDate;
  final List<MenstrualProduct> products;
  final String? note;
  final DateTime updatedAt;

  /// Inclusive duration in days when an end date has been logged.
  int? get durationDays {
    if (endDate == null) return null;
    return endDate!.difference(startDate).inDays + 1;
  }

  bool containsDate(DateTime date) {
    final target = DailyLogEntry.normalizeDate(date);
    if (endDate == null) {
      return target == startDate;
    }
    return !target.isBefore(startDate) && !target.isAfter(endDate!);
  }

  PeriodCycle copyWith({
    String? id,
    DateTime? startDate,
    Object? endDate = _unset,
    List<MenstrualProduct>? products,
    Object? note = _unset,
    DateTime? updatedAt,
  }) {
    return PeriodCycle(
      id: id ?? this.id,
      startDate: startDate ?? this.startDate,
      endDate:
          identical(endDate, _unset) ? this.endDate : endDate as DateTime?,
      products: products ?? this.products,
      note: identical(note, _unset) ? this.note : note as String?,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'startDate': DailyLogEntry.formatDateKey(startDate),
      'endDate': endDate != null ? DailyLogEntry.formatDateKey(endDate!) : null,
      'products': products.map((p) => p.id).toList(),
      'note': note?.trim(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  String toJson() => jsonEncode(toMap());

  factory PeriodCycle.fromMap(Map<String, dynamic> map) {
    final rawStart = map['startDate'] as String?;
    final rawEnd = map['endDate'] as String?;
    final rawUpdated = map['updatedAt'] as String?;
    final rawProducts = (map['products'] as List<dynamic>?) ?? const [];
    final start =
        (rawStart != null ? DateTime.tryParse(rawStart) : null) ?? DateTime.now();
    final end = rawEnd != null ? DateTime.tryParse(rawEnd) : null;

    return PeriodCycle(
      id: (map['id'] as String?) ?? DailyLogEntry.formatDateKey(start),
      startDate: start,
      endDate: end,
      products: rawProducts
          .map((e) => MenstrualProduct.fromId(e.toString()))
          .whereType<MenstrualProduct>()
          .toList(),
      note: map['note'] as String?,
      updatedAt: rawUpdated != null ? DateTime.tryParse(rawUpdated) : null,
    );
  }

  factory PeriodCycle.fromJson(String source) {
    final decoded = jsonDecode(source);
    if (decoded is Map<String, dynamic>) {
      return PeriodCycle.fromMap(decoded);
    }
    return PeriodCycle(
      id: DailyLogEntry.formatDateKey(DateTime.now()),
      startDate: DateTime.now(),
    );
  }

  static String formatRange(PeriodCycle cycle) {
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
    final s = cycle.startDate;
    final startText = '${s.day} ${months[s.month - 1]} ${s.year}';
    if (cycle.endDate == null) {
      return '$startText (ongoing)';
    }
    final e = cycle.endDate!;
    if (s.year == e.year && s.month == e.month) {
      return '${s.day}–${e.day} ${months[s.month - 1]} ${s.year}';
    }
    if (s.year == e.year) {
      return '${s.day} ${months[s.month - 1]} – ${e.day} ${months[e.month - 1]} ${s.year}';
    }
    return '$startText – ${e.day} ${months[e.month - 1]} ${e.year}';
  }
}

const Object _unset = Object();
