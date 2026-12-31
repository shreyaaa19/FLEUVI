import 'dart:convert';

import 'package:share_plus/share_plus.dart';

/// Web-safe implementation for exporting JSON without `dart:io` or filesystem paths.
/// Uses `XFile.fromData` via `share_plus`; returns false on unsupported browsers
/// so DataManagementScreen automatically copies the JSON to the clipboard.
Future<bool> shareJsonBackupPlatform({
  required String fileName,
  required String jsonContent,
  required String subject,
}) async {
  try {
    final bytes = utf8.encode(jsonContent);
    final file = XFile.fromData(
      bytes,
      name: fileName,
      mimeType: 'application/json',
    );
    await SharePlus.instance.share(
      ShareParams(
        files: [file],
        subject: subject,
      ),
    );
    return true;
  } catch (_) {
    return false;
  }
}
