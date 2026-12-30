// Android, iOS and desktop: the asset is copied once into the app's support
// folder and opened read-only with SQLite.
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/sqlite3.dart';

Future<QueryExecutor> openShipped(
  String name,
  String sha,
  Future<Uint8List> Function() bytes, {
  String? directory,
}) async {
  final folder = Directory('${directory ?? (await getApplicationSupportDirectory()).path}/content');
  final file = File('${folder.path}/$name-$sha.db');
  // A copy damaged on the phone is written again from the app's own.
  if (!file.existsSync() || (await sha256.bind(file.openRead()).first).toString() != sha) {
    final data = await bytes(); // checked before anything is written
    await folder.create(recursive: true);
    final part = File('${file.path}.part');
    await part.writeAsBytes(data, flush: true);
    await part.rename(file.path);
  }
  // Copies of this file from earlier builds.
  final earlier = RegExp('^${RegExp.escape(name)}-[0-9a-f]{64}\\.db\$');
  for (final f in folder.listSync().whereType<File>()) {
    final base = f.uri.pathSegments.last;
    if (f.path != file.path && earlier.hasMatch(base)) f.deleteSync();
  }
  return NativeDatabase.opened(sqlite3.open(file.path, mode: OpenMode.readOnly));
}
