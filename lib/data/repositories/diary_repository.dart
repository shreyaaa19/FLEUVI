import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../models/diary_entry.dart';

/// Contract for storing private Personal Health Diary entries locally.
abstract class DiaryRepository {
  Future<List<DiaryEntry>> loadEntries();
  Future<void> saveEntries(List<DiaryEntry> entries);
  Future<void> clearAll();
}

/// Encrypted on-device repository backed by Android Keystore.
class SecureDiaryRepository implements DiaryRepository {
  SecureDiaryRepository({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  static const String _key = 'fleuvi_health_diary_v1';
  final FlutterSecureStorage _storage;

  @override
  Future<List<DiaryEntry>> loadEntries() async {
    try {
      final raw = await _storage.read(key: _key);
      if (raw == null || raw.trim().isEmpty) return const [];
      final decoded = jsonDecode(raw);
      if (decoded is! List<dynamic>) return const [];
      final entries = <DiaryEntry>[];
      for (final item in decoded) {
        if (item is Map<String, dynamic>) {
          entries.add(DiaryEntry.fromMap(item));
        }
      }
      entries.sort((a, b) {
        final cmp = b.date.compareTo(a.date);
        return cmp != 0 ? cmp : b.updatedAt.compareTo(a.updatedAt);
      });
      return entries;
    } catch (_) {
      return const [];
    }
  }

  @override
  Future<void> saveEntries(List<DiaryEntry> entries) async {
    final sorted = List<DiaryEntry>.from(entries)
      ..sort((a, b) {
        final cmp = b.date.compareTo(a.date);
        return cmp != 0 ? cmp : b.updatedAt.compareTo(a.updatedAt);
      });
    await _storage.write(
      key: _key,
      value: jsonEncode(sorted.map((e) => e.toMap()).toList()),
    );
  }

  @override
  Future<void> clearAll() async {
    await _storage.delete(key: _key);
  }
}

/// Simple in-memory repository for automated tests.
class InMemoryDiaryRepository implements DiaryRepository {
  InMemoryDiaryRepository([List<DiaryEntry>? initial])
      : _entries = List<DiaryEntry>.from(initial ?? const []);

  List<DiaryEntry> _entries;

  @override
  Future<List<DiaryEntry>> loadEntries() async {
    final sorted = List<DiaryEntry>.from(_entries)
      ..sort((a, b) {
        final cmp = b.date.compareTo(a.date);
        return cmp != 0 ? cmp : b.updatedAt.compareTo(a.updatedAt);
      });
    return sorted;
  }

  @override
  Future<void> saveEntries(List<DiaryEntry> entries) async {
    _entries = List<DiaryEntry>.from(entries)
      ..sort((a, b) {
        final cmp = b.date.compareTo(a.date);
        return cmp != 0 ? cmp : b.updatedAt.compareTo(a.updatedAt);
      });
  }

  @override
  Future<void> clearAll() async {
    _entries.clear();
  }
}
