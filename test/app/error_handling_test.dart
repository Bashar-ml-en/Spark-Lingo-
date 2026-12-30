// A provider that fails is written to the local log.
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spark_lingo/app/error_handling.dart';
import 'package:spark_lingo/data/services/learner_database.dart';
import 'package:spark_lingo/platform/error_log.dart';

void main() {
  test('a failing provider is logged', () async {
    final dir = Directory.systemTemp.createTempSync('spark_errors');
    addTearDown(() => dir.deleteSync(recursive: true));
    final log = ErrorLog(directory: dir.path);
    final broken = FutureProvider<int>((ref) async => throw StateError('secret'));
    final container = ProviderContainer(retry: (_, _) => null, observers: [ErrorLogObserver(log)]);
    addTearDown(container.dispose);
    final sub = container.listen(broken, (_, _) {}, onError: (_, _) {});
    addTearDown(sub.close);
    await expectLater(container.read(broken.future), throwsA(anything));
    // Entries are written in order, so this one completing means ours has.
    await log.record(ArgumentError('after'), null);
    final written = File('${dir.path}/$errorLogName').readAsStringSync();
    expect(written, contains('StateError'));
    expect(written, isNot(contains('secret')));
  });

  test('progress that cannot be opened is logged with its real cause', () async {
    final dir = Directory.systemTemp.createTempSync('spark_errors');
    addTearDown(() => dir.deleteSync(recursive: true));
    final log = ErrorLog(directory: dir.path);
    final broken = FutureProvider<int>((ref) async => throw const UnreadableProgress(FormatException('secret')));
    final container = ProviderContainer(retry: (_, _) => null, observers: [ErrorLogObserver(log)]);
    addTearDown(container.dispose);
    final sub = container.listen(broken, (_, _) {}, onError: (_, _) {});
    addTearDown(sub.close);
    await expectLater(container.read(broken.future), throwsA(anything));
    await log.record(ArgumentError('after'), null);
    final written = File('${dir.path}/$errorLogName').readAsStringSync();
    expect(written, contains('FormatException'));
    expect(written, isNot(contains('secret')));
  });
}
