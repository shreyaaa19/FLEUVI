import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// Native Android/IO implementation for exporting JSON via a temporary file
/// and Android's share sheet. Identical to the verified Android Phase 7 flow.
Future<bool> shareJsonBackupPlatform({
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
