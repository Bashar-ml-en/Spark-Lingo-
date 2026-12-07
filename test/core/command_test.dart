// Result and Command: one async action at a time, with its outcome kept.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:spark_lingo/core/command.dart';
import 'package:spark_lingo/core/result.dart';

void main() {
  test('Result.guard turns a throw into an error and a value into ok', () async {
    expect(await Result.guard(() async => 3), isA<Ok<int>>().having((r) => r.value, 'value', 3));
    expect(await Result.guard<int>(() async => throw StateError('no')), isA<Err<int>>());
  });

  test('a second tap while running does nothing, and listeners see start and end', () async {
    final gate = Completer<void>();
    var runs = 0;
    final c = Command<int>(() async {
      runs++;
      await gate.future;
      return const Result.ok(1);
    });
    addTearDown(c.dispose);
    final states = <bool>[];
    c.addListener(() => states.add(c.running));
    final first = c.execute();
    final second = c.execute();
    expect(c.running, isTrue);
    gate.complete();
    await Future.wait([first, second]);
    expect(runs, 1);
    expect(states, [true, false]);
    expect(c.completed, isTrue);
  });

  test('a throwing action ends as failed and can run again', () async {
    var fail = true;
    final c = Command<int>(() async => fail ? throw StateError('offline') : const Result.ok(2));
    addTearDown(c.dispose);
    await c.execute();
    expect((c.failed, c.running), (true, false));
    fail = false;
    await c.execute();
    expect(c.completed, isTrue);
    c.clearResult();
    expect(c.result, isNull);
  });
}
