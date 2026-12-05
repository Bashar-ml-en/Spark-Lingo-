import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:spark_lingo/engine/store.dart';

import 'fixtures.dart';

void main() {
  final f = fixture('store.json');
  final now = f['now']! as int;

  test('the save key and empty shapes are the web app\'s', () {
    expect(storageKey, f['key']);
    expect(sameJson(defaultState(), f['defaultState']), isTrue);
    expect(sameJson(emptyProgress(now), f['emptyProgress']), isTrue);
  });

  test('every save, old, odd or broken, is read as the web app reads it', () {
    for (final c in (f['validate']! as List).cast<Map<String, Object?>>()) {
      final got = validate(c['raw'], now);
      expect(sameJson(got, c['out']), isTrue, reason: '${jsonEncode(c['raw'])}\n got ${jsonEncode(got)}\nwant ${jsonEncode(c['out'])}');
    }
  });

  test('day keys and streaks match (UTC dates)', () {
    for (final d in (f['days']! as List).cast<List>()) {
      expect(dayKey(DateTime.fromMillisecondsSinceEpoch(d[0] as int, isUtc: true)), d[1]);
    }
    for (final s in (f['streaks']! as List).cast<List>()) {
      expect(streak(s[0], DateTime.fromMillisecondsSinceEpoch(s[1] as int, isUtc: true)), s[2], reason: '${s[1]}');
    }
  });

  test('a backup from the web app restores unchanged and exports the same file', () {
    final backup = f['backup']! as String;
    final store = ProgressStore(MemorySlot(), clock: () => now);
    store.importJson(backup);
    expect(sameJson(store.state, jsonDecode(backup)), isTrue);
    expect(store.exportJson(), backup);
  });

  test('the save survives a restart, and xp adds up per day', () {
    final slot = MemorySlot();
    final a = ProgressStore(slot, clock: () => now)..addXp(20, DateTime.utc(2026, 1, 15, 9))..addXp(5, DateTime.utc(2026, 1, 15, 22));
    a.update((s) => s..['lang'] = 'es');
    final b = ProgressStore(slot, clock: () => now);
    expect((b.state['activity']! as Map)['2026-01-15'], 25);
    expect(b.state['lang'], 'es');
    expect(sameJson(b.progress('es'), emptyProgress(now)), isTrue);
  });

  test('a file that is not a backup is refused and changes nothing', () {
    final store = ProgressStore(MemorySlot(), clock: () => now)..update((s) => s..['lang'] = 'fr');
    for (final bad in ['not json', '{"v":1}', '[]', 'null']) {
      expect(() => store.importJson(bad), throwsA(isA<NotABackup>()));
    }
    expect(store.state['lang'], 'fr');
    expect(ProgressStore(MemorySlot('{broken'), clock: () => now).state['v'], 2);
  });

  test('NaN or Infinity in the state is saved as null, as the web app does', () {
    final slot = MemorySlot();
    final store = ProgressStore(slot, clock: () => now)
      ..update((s) => s..['courses'] = {'es': {'cards': {'a': {'s': double.nan, 'd': double.infinity}}}});
    store.update((s) => s..['lang'] = 'es');
    final card = (((store.state['courses']! as Map)['es'] as Map)['cards'] as Map)['a'] as Map;
    expect([card['s'], card['d']], [null, null]);
    expect(slot.text, contains('"s":null'));
    expect(store.exportJson(), contains('"s": null'));
  });

  test('storage that cannot be read starts a fresh state', () {
    expect(ProgressStore(_BrokenSlot(), clock: () => now).state['v'], 2);
  });

  test('xp saved as text in a hand-edited backup still counts', () {
    final at = DateTime.utc(2026, 1, 15, 12);
    expect(streak({'2026-01-15': '5', '2026-01-14': ' 3 '}, at), 2);
    expect(streak({'2026-01-15': 'x'}, at), 0);
    final store = ProgressStore(MemorySlot(), clock: () => now)..update((s) => s..['activity'] = {'2026-01-15': '5'});
    store.addXp(20, at);
    expect((store.state['activity']! as Map)['2026-01-15'], 25);
  });
}

class _BrokenSlot implements SaveSlot {
  @override
  String? read() => throw StateError('storage unavailable');
  @override
  void write(String text) {}
}
