// Where a shipped course file is opened read-only: copied into the app's own
// folder on Android and iOS, a hash-named database in browsers (spec 9). The
// data layer checks the file's hash first; this only stores and opens it.
import 'package:drift/drift.dart';

import 'content_storage_io.dart'
    if (dart.library.js_interop) 'content_storage_web.dart'
    as host;

/// Opens the content file [name] whose SHA-256 is [sha]. [bytes] is read only
/// when no good stored copy exists; [directory] replaces the app folder in tests.
Future<QueryExecutor> openShippedStorage(
  String name,
  String sha,
  Future<Uint8List> Function() bytes, {
  String? directory,
}) => host.openShipped(name, sha, bytes, directory: directory);
