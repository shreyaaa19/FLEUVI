import 'dart:convert';

import '../models/daily_log_entry.dart';
import '../models/diary_entry.dart';
import '../models/period_cycle.dart';
import '../models/reminder_settings.dart';
import '../models/user_profile.dart';
import 'data_export_platform_io.dart'
    if (dart.library.js_interop) 'data_export_platform_web.dart';

/// Builds clean, human-readable JSON exports of the user's private records.
/// Never includes sensitive security fields such as PIN hashes or recovery hashes.
class DataExportService {
  DataExportService._();

  static String buildFullExportJson({
    required UserProfile profile,
    required List<DailyLogEntry> dailyLogs,
    required List<PeriodCycle> cycles,
    required List<DiaryEntry> diaryEntries,
    required ReminderSettings reminderSettings,
  }) {
    final payload = <String, dynamic>{
      'app': 'FLEUVI',
      'exportType': 'all_personal_records',
      'exportedAt': DateTime.now().toIso8601String(),
      'privacyNote':
          'Contains personal health records exported at your request. '
          'App Lock PIN hashes and recovery codes are intentionally excluded.',
      'preferences': profile.toMap(),
      'dailyTrackingRecords': dailyLogs.map((e) => e.toMap()).toList(),
      'cycleHistory': cycles.map((c) => c.toMap()).toList(),
      'diaryEntries': diaryEntries.map((d) => d.toMap()).toList(),
      'reminderPreferences': reminderSettings.toMap(),
    };
    return const JsonEncoder.withIndent('  ').convert(payload);
  }

  static String buildCycleAndDiaryExportJson({
    required List<PeriodCycle> cycles,
    required List<DiaryEntry> diaryEntries,
  }) {
    final payload = <String, dynamic>{
      'app': 'FLEUVI',
      'exportType': 'cycle_history_and_diary',
      'exportedAt': DateTime.now().toIso8601String(),
      'cycleHistory': cycles.map((c) => c.toMap()).toList(),
      'diaryEntries': diaryEntries.map((d) => d.toMap()).toList(),
    };
    return const JsonEncoder.withIndent('  ').convert(payload);
  }

  /// Exports the JSON backup using Android's file share sheet on mobile
  /// and in-memory `XFile.fromData` on Web (with clipboard fallback).
  static Future<bool> shareJsonBackup({
    required String fileName,
    required String jsonContent,
    required String subject,
  }) {
    return shareJsonBackupPlatform(
      fileName: fileName,
      jsonContent: jsonContent,
      subject: subject,
    );
  }
}
