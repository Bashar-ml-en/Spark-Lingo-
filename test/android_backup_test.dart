// Android backs up the learner's progress only (spec 6, owner 2026-12-23).
// A real backup and restore needs a phone; this keeps the rules in step.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:spark_lingo/platform/error_log.dart';

void main() {
  String read(String path) => File('android/app/src/main/$path').readAsStringSync();

  test('the manifest names both rule files', () {
    final manifest = read('AndroidManifest.xml');
    expect(manifest, contains('android:fullBackupContent="@xml/backup_rules"'));
    expect(manifest, contains('android:dataExtractionRules="@xml/data_extraction_rules"'));
  });

  test('course copies and the error log are left out, in every kind of backup', () {
    for (final (file, times) in [('res/xml/backup_rules.xml', 1), ('res/xml/data_extraction_rules.xml', 2)]) {
      final rules = read(file);
      for (final path in ['content/', errorLogName]) {
        expect('<exclude domain="file" path="$path" />'.allMatches(rules), hasLength(times), reason: '$file $path');
      }
      expect(rules, isNot(contains('<include')), reason: 'everything else, so the learner database, is kept');
    }
  });
}
