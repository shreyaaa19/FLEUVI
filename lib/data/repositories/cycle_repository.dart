import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../models/period_cycle.dart';

/// Contract for storing recorded menstrual period start/end ranges privately.
abstract class CycleRepository {
  Future<List<PeriodCycle>> loadCycles();
  Future<void> saveCycles(List<PeriodCycle> cycles);
  Future<void> clearAll();
}

/// Encrypted on-device storage backed by Android Keystore via
/// `flutter_secure_storage`. Zero data leaves the user's phone.
class SecureCycleRepository implements CycleRepository {
  SecureCycleRepository({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  static const String _cyclesKey = 'fleuvi_period_cycles_v1';

  final FlutterSecureStorage _storage;

  @override
  Future<List<PeriodCycle>> loadCycles() async {
    try {
      final raw = await _storage.read(key: _cyclesKey);
      if (raw == null || raw.trim().isEmpty) return const [];
      final decoded = jsonDecode(raw);
      if (decoded is! List<dynamic>) return const [];
      final list = <PeriodCycle>[];
      for (final item in decoded) {
        if (item is Map<String, dynamic>) {
          list.add(PeriodCycle.fromMap(item));
        }
      }
      list.sort((a, b) => b.startDate.compareTo(a.startDate));
      return list;
    } catch (_) {
      return const [];
    }
  }

  @override
  Future<void> saveCycles(List<PeriodCycle> cycles) async {
    final sorted = List<PeriodCycle>.from(cycles)
      ..sort((a, b) => b.startDate.compareTo(a.startDate));
    final encoded = jsonEncode(sorted.map((c) => c.toMap()).toList());
    await _storage.write(key: _cyclesKey, value: encoded);
  }

  @override
  Future<void> clearAll() async {
    await _storage.delete(key: _cyclesKey);
  }
}

/// Simple in-memory repository for automated unit & widget tests.
class InMemoryCycleRepository implements CycleRepository {
  InMemoryCycleRepository([List<PeriodCycle>? initialCycles])
      : _cycles = List<PeriodCycle>.from(initialCycles ?? const []);

  List<PeriodCycle> _cycles;

  @override
  Future<List<PeriodCycle>> loadCycles() async {
    final sorted = List<PeriodCycle>.from(_cycles)
      ..sort((a, b) => b.startDate.compareTo(a.startDate));
    return sorted;
  }

  @override
  Future<void> saveCycles(List<PeriodCycle> cycles) async {
    _cycles = List<PeriodCycle>.from(cycles)
      ..sort((a, b) => b.startDate.compareTo(a.startDate));
  }

  @override
  Future<void> clearAll() async {
    _cycles.clear();
  }
}
