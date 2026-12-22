import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart';

import 'content_database.dart' show UnreadableContent;
import 'content_files_io.dart' if (dart.library.js_interop) 'content_files_web.dart' as host;

/// A content file the app ships in its assets (spec 2026-12-15): a course or
/// its glosses, with the SHA-256 the content build recorded for it.
class ShippedFile {
  const ShippedFile({required this.name, required this.sha256, required this.load});

  /// The file's name without `.db`, such as `tr-en` or `tr-en-glosses`.
  final String name;

  /// The SHA-256 of the file, from `assets/content/SHA256SUMS`.
  final String sha256;

  /// Reads the asset's bytes.
  final Future<Uint8List> Function() load;
}

/// Opens [file] read-only. On a phone it is copied once into the app's own
/// folder (under [directory] in tests) and a copy from an earlier build is
/// removed; in a browser it seeds a database named after its hash. A missing
/// asset or one whose bytes do not match [ShippedFile.sha256] is
/// [UnreadableContent], and nothing is left behind.
Future<QueryExecutor> openShippedContent(ShippedFile file, {String? directory}) {
  if (!RegExp(r'^[a-z]{2,3}(-[a-z]+)*$').hasMatch(file.name)) {
    throw ArgumentError.value(file.name, 'name', 'must be a plain content file name');
  }
  if (!RegExp(r'^[0-9a-f]{64}$').hasMatch(file.sha256)) {
    throw ArgumentError.value(file.sha256, 'sha256', 'must be a SHA-256 in hex');
  }
  return host.openShipped(file.name, file.sha256, () => checkedBytes(file), directory: directory);
}

/// The asset's bytes, after checking them against the recorded hash.
Future<Uint8List> checkedBytes(ShippedFile file) async {
  final Uint8List bytes;
  try {
    bytes = await file.load();
  } on Object catch (e) {
    throw UnreadableContent('${file.name} is missing from the app: $e');
  }
  if (sha256.convert(bytes).toString() != file.sha256) {
    throw UnreadableContent('${file.name} is damaged: its bytes do not match the build');
  }
  return bytes;
}

/// The hashes in `assets/content/SHA256SUMS` (`sha256sum` format), by file name.
Map<String, String> parseSha256Sums(String text) => {
  for (final line in text.split('\n').map((l) => l.trim()).where((l) => l.isNotEmpty))
    if (line.split(RegExp(r'\s+')) case [final sha, final name]) name.replaceFirst('*', ''): sha,
};
