import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:spark_lingo/app/version.dart';

void main() {
  test('the version on You is the one in pubspec.yaml', () {
    final version = RegExp(r'^version: ([^+\s]+)', multiLine: true).firstMatch(File('pubspec.yaml').readAsStringSync())![1];
    expect(appVersion, version);
    expect(appVersionLabel, appVersion);
  });

  test('a trial build is told its own name', () {
    expect(File('.github/workflows/trial-apk.yml').readAsStringSync(), contains(r'--dart-define=TRIAL="$GITHUB_REF_NAME"'));
  });
}
