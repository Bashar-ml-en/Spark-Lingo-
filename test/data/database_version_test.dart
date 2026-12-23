// Spec 7: a change to the data model ships a migration. Until one exists, a
// database from another version is refused and left exactly as it was.
import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spark_lingo/data/services/learner_database.dart';
import 'package:sqlite3/sqlite3.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test('a database from a newer app is refused, not changed', () async {
    final dir = Directory.systemTemp.createTempSync('spark_version');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File('${dir.path}/learner.db');
    sqlite3.open(file.path)
      ..execute('CREATE TABLE review_logs (id TEXT PRIMARY KEY, from_the_future TEXT)')
      ..execute("INSERT INTO review_logs VALUES ('l1', 'keep')")
      ..userVersion = 2
      ..close();

    final db = LearnerDatabase(NativeDatabase(file));
    await expectLater(db.select(db.reviewLogs).get(), throwsA(anything));
    await db.close();

    final raw = sqlite3.open(file.path);
    addTearDown(raw.close);
    expect(raw.userVersion, 2);
    expect(raw.select('SELECT from_the_future FROM review_logs').single.values, ['keep']);
  });
}
