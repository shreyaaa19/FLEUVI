import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../models/daily_log_entry.dart';

/// Contract for storing private daily period, symptom, mood, and diary records.
abstract class TrackingRepository {
  Future<List<DailyLogEntry>> loadAllEntries();
  Future<void> saveEntry(DailyLogEntry entry);
  Future<void> deleteEntry(String dateKey);
  Future<void> clearAll();
}

/// Encrypted on-device repository backed by Android Keystore via
/// `flutter_secure_storage`. Zero data leaves the user's phone.
class SecureTrackingRepository implements TrackingRepository {
  SecureTrackingRepository({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  static const String _entriesKey = 'fleuvi_daily_logs_v1';

  final FlutterSecureStorage _storage;

  Future<Map<String, dynamic>> _readRawMap() async {
    try {
      final raw = await _storage.read(key: _entriesKey);
      if (raw == null || raw.trim().isEmpty) return <String, dynamic>{};
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) return decoded;
      return <String, dynamic>{};
    } catch (_) {
      return <String, dynamic>{};
    }
  }

  Future<void> _writeRawMap(Map<String, dynamic> map) async {
    await _storage.write(key: _entriesKey, value: jsonEncode(map));
  }

  @override
  Future<List<DailyLogEntry>> loadAllEntries() async {
    final rawMap = await _readRawMap();
    final entries = <DailyLogEntry>[];
    for (final value in rawMap.values) {
      if (value is Map<String, dynamic>) {
        entries.add(DailyLogEntry.fromMap(value));
      }
    }
    entries.sort((a, b) => b.date.compareTo(a.date));
    return entries;
  }

  @override
  Future<void> saveEntry(DailyLogEntry entry) async {
    final rawMap = await _readRawMap();
    rawMap[entry.dateKey] = entry.toMap();
    await _writeRawMap(rawMap);
  }

  @override
  Future<void> deleteEntry(String dateKey) async {
    final rawMap = await _readRawMap();
    rawMap.remove(dateKey);
    await _writeRawMap(rawMap);
  }

  @override
  Future<void> clearAll() async {
    await _storage.delete(key: _entriesKey);
  }
}

/// Simple in-memory tracking repository for automated tests.
class InMemoryTrackingRepository implements TrackingRepository {
  InMemoryTrackingRepository([List<DailyLogEntry>? initialEntries]) {
    if (initialEntries != null) {
      for (final entry in initialEntries) {
        _entries[entry.dateKey] = entry;
      }
    }
  }

  final Map<String, DailyLogEntry> _entries = {};

  @override
  Future<List<DailyLogEntry>> loadAllEntries() async {
    final list = _entries.values.toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  @override
  Future<void> saveEntry(DailyLogEntry entry) async {
    _entries[entry.dateKey] = entry;
  }

  @override
  Future<void> deleteEntry(String dateKey) async {
    _entries.remove(dateKey);
  }

  @override
  Future<void> clearAll() async {
    _entries.clear();
  }
}
