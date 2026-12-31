import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../models/daily_log_entry.dart';
import '../models/diary_entry.dart';
import '../models/period_cycle.dart';
import '../models/reminder_settings.dart';
import '../models/user_profile.dart';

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

  /// Writes the export JSON to a temporary file and opens Android's share sheet
  /// so the user can save or send it wherever they choose.
  static Future<bool> shareJsonBackup({
    required String fileName,
    required String jsonContent,
    required String subject,
  }) async {
    try {
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/$fileName');
      await file.writeAsString(jsonContent, flush: true);
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path, mimeType: 'application/json')],
          subject: subject,
        ),
      );
      return true;
    } catch (_) {
      return false;
    }
  }
}
