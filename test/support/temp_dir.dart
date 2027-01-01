import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// A folder of its own for this test, removed afterwards.
String tempDir() {
  final dir = Directory.systemTemp.createTempSync('spark_test');
  addTearDown(() => dir.deleteSync(recursive: true));
  return dir.path;
}
