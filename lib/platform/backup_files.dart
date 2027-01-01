import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

/// How saving a file ended, as far as the app can know.
enum FileSave {
  saved,
  cancelled,

  /// The browser took it as a download and says no more.
  handedToBrowser,
}

/// Saves and opens the learner's backup through the phone's own file screens,
/// so the learner chooses the place and the app needs no permission.
class BackupFiles {
  const BackupFiles();

  /// Far above any real backup; a film picked by mistake is not read.
  static const maxBytes = 64 * 1024 * 1024;

  Future<FileSave> save(String name, Uint8List bytes) async {
    final saved = await FilePicker.saveFile(fileName: name, bytes: bytes, mimeType: 'application/json');
    if (kIsWeb) return FileSave.handedToBrowser;
    return saved == null ? FileSave.cancelled : FileSave.saved;
  }

  /// The chosen file, or null when the learner cancelled. A [FormatException]
  /// when it is far too large to be a backup.
  Future<Uint8List?> open() async {
    // Any file: some storage apps do not know a JSON file by its type.
    final file = await FilePicker.pickFile();
    if (file == null) return null;
    try {
      if ((await file.length() ?? 0) > maxBytes) throw const FormatException('too large');
      return await file.readAsBytes();
    } finally {
      // Android leaves a copy in the app's temporary folder; it holds the
      // learner's answers. Where there is none, this may be unsupported.
      try {
        await FilePicker.clearTemporaryFiles();
      } on Object catch (_) {}
    }
  }
}
