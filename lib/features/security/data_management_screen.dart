import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/fleuvi_button.dart';
import '../../core/widgets/fleuvi_card.dart';
import '../../core/widgets/fleuvi_icon_badge.dart';
import '../../data/services/data_export_service.dart';

/// Allows exporting personal health records, cycle history & diary entries,
/// deleting individual diary entries, and permanently deleting all app data.
class DataManagementScreen extends StatelessWidget {
  const DataManagementScreen({
    super.key,
    required this.cycleCount,
    required this.dailyLogCount,
    required this.diaryCount,
    required this.buildFullExportJson,
    required this.buildCycleAndDiaryExportJson,
    required this.onManageDiaryEntries,
    required this.onDeleteAllData,
  });

  final int cycleCount;
  final int dailyLogCount;
  final int diaryCount;
  final String Function() buildFullExportJson;
  final String Function() buildCycleAndDiaryExportJson;
  final VoidCallback onManageDiaryEntries;
  final Future<void> Function() onDeleteAllData;

  Future<void> _exportJson(
    BuildContext context, {
    required String title,
    required String fileName,
    required String jsonContent,
  }) async {
    final shared = await DataExportService.shareJsonBackup(
      fileName: fileName,
      jsonContent: jsonContent,
      subject: title,
    );

    if (!context.mounted) return;
    if (!shared) {
      await Clipboard.setData(ClipboardData(text: jsonContent));
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Export JSON copied to clipboard (share sheet unavailable).',
          ),
        ),
      );
    }
  }

  Future<void> _confirmDeleteAll(BuildContext context) async {
    bool matches = false;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: AppColors.softWhite,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          title: const Text('Permanently delete all data?'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'This will permanently erase your preferences, cycle history, '
                  'daily logs, diary entries, reminders, and App Lock settings '
                  'from this phone. This cannot be undone.',
                ),
                const SizedBox(height: 12),
                Text(
                  'Type DELETE to confirm:',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 8),
                TextField(
                  textCapitalization: TextCapitalization.characters,
                  onChanged: (v) => setDialogState(
                    () => matches = v.trim().toUpperCase() == 'DELETE',
                  ),
                  decoration: InputDecoration(
                    hintText: 'DELETE',
                    filled: true,
                    fillColor: AppColors.blushMist,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: matches
                  ? () => Navigator.of(dialogContext).pop(true)
                  : null,
              style: TextButton.styleFrom(foregroundColor: AppColors.blushRose),
              child: const Text('Permanently Delete All'),
            ),
          ],
        ),
      ),
    );

    if (confirmed == true && context.mounted) {
      await onDeleteAllData();
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      decoration: const BoxDecoration(gradient: AppColors.backgroundGradient),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
                child: Row(
                  children: [
                    Material(
                      color: AppColors.pureWhite,
                      shape: const CircleBorder(
                        side: BorderSide(color: AppColors.hairline),
                      ),
                      child: InkWell(
                        onTap: () => Navigator.of(context).maybePop(),
                        customBorder: const CircleBorder(),
                        child: const SizedBox(
                          width: 44,
                          height: 44,
                          child: Icon(
                            Icons.arrow_back_rounded,
                            color: AppColors.plumText,
                            size: 20,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Data Management',
                        style: textTheme.headlineSmall,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 560),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          FleuviCard(
                            gradient: AppColors.heroGradient,
                            padding: const EdgeInsets.all(18),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Saved on this phone',
                                  style: textTheme.titleMedium,
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  '$cycleCount periods • $dailyLogCount daily logs • $diaryCount diary entries',
                                  style: textTheme.bodyMedium?.copyWith(
                                    color: AppColors.plumText,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Exports never include PIN or Recovery Code hashes.',
                                  style: textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                          FleuviCard(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              children: [
                                ListTile(
                                  contentPadding: EdgeInsets.zero,
                                  leading: const FleuviIconBadge(
                                    icon: Icons.download_rounded,
                                    backgroundColor: AppColors.skySoft,
                                    iconColor: AppColors.skyAccent,
                                    size: 42,
                                  ),
                                  title: Text(
                                    'Export all personal records',
                                    style: textTheme.titleSmall,
                                  ),
                                  subtitle: Text(
                                    'Preferences, tracking, cycles, reminders & diary (JSON)',
                                    style: textTheme.bodySmall,
                                  ),
                                  onTap: () => _exportJson(
                                    context,
                                    title: 'FLEUVI Full Backup',
                                    fileName: 'fleuvi_full_backup.json',
                                    jsonContent: buildFullExportJson(),
                                  ),
                                ),
                                const Divider(height: 16),
                                ListTile(
                                  contentPadding: EdgeInsets.zero,
                                  leading: const FleuviIconBadge(
                                    icon: Icons.calendar_month_outlined,
                                    backgroundColor: AppColors.lavenderSoft,
                                    iconColor: AppColors.lavenderDeep,
                                    size: 42,
                                  ),
                                  title: Text(
                                    'Export cycle history & diary',
                                    style: textTheme.titleSmall,
                                  ),
                                  subtitle: Text(
                                    'Convenient JSON export for personal records or doctor visits',
                                    style: textTheme.bodySmall,
                                  ),
                                  onTap: () => _exportJson(
                                    context,
                                    title: 'FLEUVI Cycle & Diary Export',
                                    fileName: 'fleuvi_cycle_and_diary.json',
                                    jsonContent: buildCycleAndDiaryExportJson(),
                                  ),
                                ),
                                const Divider(height: 16),
                                ListTile(
                                  contentPadding: EdgeInsets.zero,
                                  leading: const FleuviIconBadge(
                                    icon: Icons.edit_note_rounded,
                                    backgroundColor: AppColors.cream,
                                    iconColor: AppColors.peachAccent,
                                    size: 42,
                                  ),
                                  title: Text(
                                    'Delete individual diary entries',
                                    style: textTheme.titleSmall,
                                  ),
                                  subtitle: Text(
                                    'Open your Personal Health Diary to review or delete entries',
                                    style: textTheme.bodySmall,
                                  ),
                                  trailing:
                                      const Icon(Icons.chevron_right_rounded),
                                  onTap: onManageDiaryEntries,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),
                          FleuviCard(
                            color: AppColors.blushMist,
                            borderColor:
                                AppColors.blushRose.withValues(alpha: 0.6),
                            showShadow: false,
                            padding: const EdgeInsets.all(18),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Delete all personal app data',
                                  style: textTheme.titleMedium?.copyWith(
                                    color: AppColors.blushRose,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Erases every saved preference, log, cycle, '
                                  'diary entry, reminder, and App Lock setting '
                                  'from this device permanently.',
                                  style: textTheme.bodySmall,
                                ),
                                const SizedBox(height: 14),
                                FleuviButton(
                                  label: 'Delete All Data',
                                  icon: Icons.delete_forever_outlined,
                                  variant: FleuviButtonVariant.secondary,
                                  expand: true,
                                  onPressed: () => _confirmDeleteAll(context),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
