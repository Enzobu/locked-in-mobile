import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

final fileSharerProvider = Provider<FileSharer>((ref) {
  return const FileSharer();
});

/// Hands a generated file (invoice PDF, data export) to the system share
/// sheet, from which the user saves, prints or sends it. Overridden in tests.
class FileSharer {
  const FileSharer();

  Future<void> shareBytes({
    required List<int> bytes,
    required String fileName,
    required String mimeType,
    String? subject,
  }) async {
    await SharePlus.instance.share(
      ShareParams(
        files: [
          XFile.fromData(
            Uint8List.fromList(bytes),
            name: fileName,
            mimeType: mimeType,
          ),
        ],
        fileNameOverrides: [fileName],
        subject: subject,
      ),
    );
  }
}
