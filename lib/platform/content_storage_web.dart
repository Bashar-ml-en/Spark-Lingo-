// Browsers: the asset seeds a database named after its hash, through the same
// sqlite3.wasm and drift worker as the learner database (web/index.html).

import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

Future<QueryExecutor> openShipped(
  String name,
  String sha,
  Future<Uint8List> Function() bytes, {
  String? directory,
}) async {
  // Read and check the asset first, so a damaged one fails here and never
  // leaves an empty database behind.
  final data = await bytes();
  return driftDatabase(
    name: 'content-$name-${sha.substring(0, 16)}',
    web: DriftWebOptions(
      sqlite3Wasm: Uri.parse('sqlite3.wasm'),
      driftWorker: Uri.parse('drift_worker.js'),
      initializeDatabase: () => data,
    ),
  );
}
