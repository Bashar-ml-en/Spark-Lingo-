// The local error log (spec 6, owner 2026-12-23): when, the error's type and
// where in the code, never its message; capped in size.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:spark_lingo/platform/error_log.dart';

void main() {
  final at = DateTime.utc(2026, 12, 23, 10);

  test('an entry holds the time, type and code frames, never the message', () {
    final stack = StackTrace.fromString(
      'FormatException: the learner typed merhaba\n'
      '#0      submit (package:spark_lingo/app/lesson_flow.dart:10:3)\n'
      'merhaba\n'
      '    at Object.submit (http://localhost/main.dart.js:1:2)\n',
    );
    final entry = errorEntry(const FormatException('the learner typed merhaba'), stack, at);
    expect(entry, startsWith('2026-12-23T10:00:00.000Z FormatException\n'));
    expect(entry, contains('lesson_flow.dart:10:3'));
    expect(entry, contains('main.dart.js:1:2'));
    expect(entry, isNot(contains('merhaba')));
  });

  test('entries are appended to one file, the oldest cut at the cap', () async {
    final dir = Directory.systemTemp.createTempSync('spark_errors');
    addTearDown(() => dir.deleteSync(recursive: true));
    final log = ErrorLog(directory: dir.path);
    await log.record(StateError('a'), null, at: at);
    await log.record(ArgumentError('b'), null, at: at);
    final file = File('${dir.path}/$errorLogName');
    expect(file.readAsStringSync(), '2026-12-23T10:00:00.000Z StateError\n2026-12-23T10:00:00.000Z ArgumentError\n');

    file.writeAsStringSync('x' * errorLogCap);
    await log.record(StateError('c'), null, at: at);
    expect(file.lengthSync(), errorLogCap);
    expect(file.readAsStringSync(), endsWith('StateError\n'));
  });

  test('a log that cannot be written never throws', () async {
    final log = ErrorLog(directory: '/dev/null/nowhere');
    await expectLater(log.record(StateError('a'), null), completes);
  });
}
