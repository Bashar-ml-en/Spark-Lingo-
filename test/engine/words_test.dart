import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:spark_lingo/engine/random.dart';
import 'package:spark_lingo/engine/session.dart';
import 'package:spark_lingo/engine/words.dart';

import 'fixtures.dart';
import 'lessons_test.dart' show cutterOf, expectJson, m;

// Lower case differs from the web app only for Turkish-style i (see words.dart);
// no course has it, and these fixtures cover every word of five courses.

Map<String, Object?> _read(String path) => jsonDecode(File(path).readAsStringSync()) as Map<String, Object?>;
List<Map<String, Object?>> _list(Object? v) => (v! as List).cast<Map<String, Object?>>();

void main() {
  final f = fixture('words.json');
  final lists = <String, WordList>{};
  for (final l in _list(f['lists'])) {
    final target = l['target']! as String;
    lists[l['name']! as String] = composeWords(_read('content/words/$target.json'), _read('content/words/${l['native']}.json'), _read(l['file']! as String), cutterOf(target));
  }

  test('word lists get the web app\'s meanings and example sentences', () {
    for (final l in _list(f['lists'])) {
      expectJson(lists[l['name']]!.toJson(), l['out'], '${l['name']} words');
    }
  });

  test('word sessions are planned, run and saved as on the web', () {
    Map<String, Object?> progress = {};
    var run = 0;
    for (final r in _list(f['runs'])) {
      final name = r['name']! as String;
      final list = lists[name]!;
      final why = '$name step ${r['step']}';
      if (r['step'] == 0) progress = m(r['progress']);
      final caps = m(r['caps']);
      final group = r['group'] == null ? null : list.groups[r['group']! as int];
      final s = buildWordSession(
        words: list,
        progress: progress,
        group: group,
        caps: Caps(tts: caps['tts'] == true, typing: caps['typing'] == true),
        now: r['now']! as int,
        seed: r['seed']! as int,
      );
      expectJson(s?.toJson(), r['session'], '$why: plan');
      if (s == null) continue;
      final runner = WordRunner(s);
      for (final a in (r['answers']! as List).cast<String>()) {
        runner.answer(a);
      }
      expectJson(runner.snapshot(), r['end'], '$why: run');
      progress = runner.commit(progress, (r['now']! as int) + 4 * 60000);
      expectJson(progress, r['committed'], '$why: saved');
      expect(runner.xp, r['xp'], reason: '$why: xp');
      run++;
    }
    expect(run, greaterThan(40));
    // With nothing due, there is no review (words.js returns null).
    expect(buildWordSession(words: lists.values.first, progress: {}, caps: const Caps(), now: 0), isNull);
  });

  test('choices, progress and the word index match the web', () {
    for (final o in _list(f['options'])) {
      final list = lists[o['name']]!;
      final item = allWords(list).firstWhere((i) => i.id == o['id']);
      expect([for (final x in wordOptions(item, list, o['field']! as String, rng(o['seed']! as int))) x.id], o['out'], reason: '${o['name']} ${o['id']} ${o['field']}');
    }
    for (final e in _list(f['ends'])) {
      final list = lists[e['name']]!;
      final progress = m(e['progress']);
      final why = e['name']! as String;
      expectJson(
        [
          for (final i in allWords(list)) [i.id, wordState(progress, i), understood(progress, i), canProduce(progress, i)],
        ],
        e['states'],
        '$why states',
      );
      expectJson(
        [
          for (final g in list.groups)
            (() {
              final d = groupDone(g, progress);
              return {'met': d.met, 'total': d.total, 'done': d.done};
            })(),
        ],
        e['groups'],
        '$why groups',
      );
      final next = nextWordGroup(list, progress);
      expect(next == null ? null : list.groups.indexOf(next), e['next'], reason: why);
      expectJson(
        [
          for (final x in dueWords(list, progress, e['now']! as int)) [x.id, x.produce],
        ],
        e['due'],
        '$why due',
      );
      final index = wordIndex(list).values.toList();
      expectJson(
        [
          for (final (i, c) in index.indexed)
            if (i % 7 == 0) {'id': c.id, 't': c.t, 'g': c.g, 'say': c.say, 'word': c.word.id},
        ],
        e['index'],
        '$why index',
      );
    }
  });

  test('reviews come in the web app\'s order, even from odd saved due times', () {
    for (final d in _list(f['dueOrder'])) {
      expect([for (final x in dueWords(lists[d['name']]!, m(d['progress']), d['now']! as int)) x.id], d['out']);
    }
  });

  test('every one of the 210 pairs has every word with a meaning in the learner\'s own language', () {
    // As tests/words.test.mjs checks on the web, without example sentences.
    const codes = ['es', 'fr', 'de', 'it', 'pt', 'ar', 'ja', 'zh', 'ko', 'ru', 'hi', 'th', 'ms', 'tl', 'en'];
    final raw = {for (final c in codes) c: _read('content/words/$c.json')};
    var pairs = 0;
    for (final target in codes) {
      for (final native in codes) {
        if (native == target) continue;
        pairs++;
        final w = composeWords(raw[target]!, raw[native]!, const {'units': <Object?>[]}, cutterOf(target));
        final meanings = {
          for (final i in allWords(WordList.fromJson({'code': native, ...raw[native]!}))) i.id: i.t,
        };
        expect(allWords(w).length, 102, reason: '$native-$target');
        for (final i in allWords(w)) {
          expect(i.g, meanings[i.id], reason: '$native-$target ${i.id}');
          for (final field in ['t', 'g']) {
            expect({for (final x in wordOptions(i, w, field, rng(1))) x.field(field)}.length, 4, reason: '$native-$target ${i.id} $field');
          }
        }
      }
    }
    expect(pairs, 210);
  });

  test('a word session is never resumed as a plain lesson', () {
    final s = buildWordSession(words: lists.values.first, progress: {}, group: lists.values.first.groups.first, caps: const Caps(), now: 0)!;
    expect(() => SessionRunner.restore(s, WordRunner(s).snapshot()), throwsArgumentError);
  });

  test('typed words and word borders are graded as on the web', () {
    for (final g in _list(f['grades'])) {
      final code = g['code']! as String;
      final answer = g['answer']! as String;
      expect(bareWord(answer, code), g['bare'], reason: '$code "$answer"');
      expect(gradeWord(answer, WordItem(m(g['item'])), code), g['out'], reason: '$code "$answer" for ${g['item']}');
    }
    for (final a in _list(f['at'])) {
      expect(wordAt(a['text']! as String, a['word']! as String, a['code']! as String), a['out'], reason: '$a');
    }
  });
}
