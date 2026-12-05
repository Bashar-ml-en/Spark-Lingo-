import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:spark_lingo/engine/letters.dart';
import 'package:spark_lingo/engine/pairs.dart';
import 'package:spark_lingo/engine/random.dart';
import 'package:spark_lingo/engine/session.dart';
import 'package:spark_lingo/engine/store.dart';

import 'fixtures.dart';
import 'lessons_test.dart' show expectJson, m;

Map<String, Object?> _read(String path) => jsonDecode(File(path).readAsStringSync()) as Map<String, Object?>;
List<Map<String, Object?>> _list(Object? v) => (v! as List).cast<Map<String, Object?>>();

void main() {
  final f = fixture('letters.json');
  final sets = <String, LetterSet>{};
  for (final e in m(f['sets']).entries) {
    final raw = lettersFor(_read('content/letters/${e.key}.json'), m(e.value)['native']! as String);
    sets[e.key] = LetterSet.fromJson(raw!);
  }

  test('letter sets for each speaker, and the parts of every letter and word', () {
    for (final e in m(f['sets']).entries) {
      expectJson(lettersFor(_read('content/letters/${e.key}.json'), m(e.value)['native']! as String), m(e.value)['out'], '${e.key} set');
    }
    var n = 0;
    for (final p in _list(f['parts'])) {
      final code = p['code']! as String;
      final texts = (p['texts']! as List).cast<String>();
      expect([for (final t in texts) partsOf(t, code)], p['out'], reason: code);
      n += texts.length;
    }
    expect(n, greaterThan(500));
  });

  test('letter sessions are planned, run and saved as on the web', () {
    Map<String, Object?> progress = {};
    var run = 0;
    for (final r in _list(f['runs'])) {
      final code = r['code']! as String;
      final set = sets[code]!;
      final why = '$code step ${r['step']}';
      if (r['step'] == 0) progress = m(r['progress']);
      final caps = m(r['caps']);
      final s = buildLetterSession(
        letters: set,
        progress: progress,
        group: r['group'] == null ? null : set.groups[r['group']! as int],
        caps: Caps(tts: caps['tts'] == true, typing: caps['typing'] == true),
        now: r['now']! as int,
        seed: r['seed']! as int,
      );
      expectJson(s?.toJson(), r['session'], '$why: plan');
      if (s == null) continue;
      final runner = LetterRunner(s);
      for (final a in (r['answers']! as List).cast<String>()) {
        runner.answer(a);
      }
      expectJson(runner.snapshot(), r['end'], '$why: run');
      progress = runner.commit(progress, (r['now']! as int) + 3 * 60000);
      expectJson(progress, r['committed'], '$why: saved');
      expect(runner.xp, r['xp'], reason: '$why: xp');
      run++;
    }
    expect(run, greaterThan(60));
  });

  test('reviews come in the web app\'s order, even from odd saved due times', () {
    for (final d in _list(f['dueOrder'])) {
      expect([for (final i in dueLetters(sets[d['code']]!, m(d['progress']), d['now']! as int)) i.l], d['out']);
    }
    final s = buildLetterSession(letters: sets['ko']!, progress: {}, group: sets['ko']!.groups.first, caps: const Caps(), now: 0)!;
    expect(() => SessionRunner.restore(s, LetterRunner(s).snapshot()), throwsArgumentError);
  });

  test('choices, sounds, readable words and the letter index match the web', () {
    for (final o in _list(f['options'])) {
      final code = o['code']! as String;
      final set = sets[code]!;
      final item = allItems(set).firstWhere((i) => i.l == o['l']);
      expect([for (final x in letterOptions(item, set, code, o['by']! as String, rng(o['seed']! as int))) x.l], o['out'], reason: '$code ${o['l']} ${o['by']}');
    }
    for (final a in _list(f['alike'])) {
      final code = a['code']! as String;
      final items = allItems(sets[code]!);
      final x = items.firstWhere((i) => i.l == a['a']), y = items.firstWhere((i) => i.l == a['b']);
      expect(soundsAlike(x, y, code), a['out'], reason: '$code ${a['a']} ${a['b']}');
    }
    for (final e in _list(f['ends'])) {
      final code = e['code']! as String;
      final set = sets[code]!;
      final progress = m(e['progress']);
      expectJson(
        [
          for (final g in set.groups)
            (() {
              final d = groupProgress(g, progress);
              return {'met': d.met, 'total': d.total, 'done': d.done};
            })(),
        ],
        e['groups'],
        '$code groups',
      );
      final next = nextGroup(set, progress);
      expect(next == null ? null : set.groups.indexOf(next), e['next'], reason: code);
      expect([for (final i in dueLetters(set, progress, e['now']! as int)) i.l], e['due'], reason: '$code due');
      expect([for (final i in allItems(set)) isMet(progress, i.l)], e['met'], reason: '$code met');
      expect([for (final w in readableWords(set, progress, code)) w.w], e['readable'], reason: '$code readable');
      final w = m(e['readableWith']);
      expect([for (final x in readableWords(set, emptyProgress(0), code, (w['extra']! as List).cast<String>())) x.w], w['out'], reason: '$code readable with new letters');
      final index = letterIndex(set).values.toList();
      expectJson(
        [
          for (final (i, c) in index.indexed)
            if (i % 5 == 0) {'id': c.id, 't': c.t, 'g': c.g, 'say': c.say},
        ],
        e['index'],
        '$code index',
      );
    }
  });
}
