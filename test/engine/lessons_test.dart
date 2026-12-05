import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:spark_lingo/engine/random.dart';
import 'package:spark_lingo/engine/practice.dart';
import 'package:spark_lingo/engine/session.dart';
import 'package:spark_lingo/engine/stairs.dart';
import 'package:spark_lingo/engine/tokens.dart';

import 'fixtures.dart';

/// The four simulated courses: file, code and how its words are cut.
final courses = {
  'es': ('content/es.json', 'es'),
  'ja': ('content/ja.json', 'ja'),
  'ar': ('content/ar.json', 'ar'),
  'ar-ja': ('content/pairs/ar-ja.json', 'ja'),
};

Map<String, Object?> _read(String path) => jsonDecode(File(path).readAsStringSync()) as Map<String, Object?>;

final _indexes = <String, CourseIndex>{};
CourseIndex indexOf(String course) => _indexes[course] ??= indexCourse(_read(courses[course]!.$1));
String codeOf(String course) => courses[course]!.$2;
final _cutters = <String, WordCutter>{};
WordCutter cutterOf(String code) => _cutters[code] ??=
    const {'ja', 'zh', 'th'}.contains(code) ? WordCutter.fromJson(_read('assets/tokens/$code.json')) : WordCutter.spaced(code);

Map<String, Object?> m(Object? v) => (v! as Map).cast<String, Object?>();

void expectJson(Object? got, Object? want, String why) {
  expect(nearJson(asJson(got), want), isTrue, reason: '$why\n got ${jsonEncode(got)}\nwant ${jsonEncode(want)}');
}

void main() {
  final f = fixture('lessons.json');

  test('the seeded generator and shuffle give the web app\'s numbers', () {
    for (final r in (f['rngs']! as List).cast<Map>()) {
      final rand = rng((r['seed'] as num).toInt());
      expect([for (var i = 0; i < 50; i++) rand()], r['values'], reason: 'seed ${r['seed']}');
    }
    for (final s in (f['shuffles']! as List).cast<Map>()) {
      expect(shuffle(List.generate(20, (i) => i), rng(s['seed'] as int)), s['out']);
    }
  });

  test('saved sentences get the web app\'s ids', () {
    for (final x in (f['ids']! as List).cast<Map>()) {
      expect(customCardId(x['code'] as String, x['t'] as String), x['id']);
    }
  });

  test('every lesson and review is planned, run and saved as on the web', () {
    var sessions = 0;
    for (final rec in (f['lessons']! as List).cast<Map<String, Object?>>()) {
      final course = rec['course']! as String;
      final why = '$course step ${rec['step']}';
      final progress = m(rec['progress']);
      final s = buildSession(
        code: codeOf(course),
        index: indexOf(course),
        progress: progress,
        mode: rec['mode']! as String,
        now: rec['now']! as int,
        tts: rec['tts']! as bool,
        seed: rec['seed']! as int,
      );
      expectJson(s?.toJson(), rec['session'], '$why: plan');
      if (s == null) continue;
      sessions++;
      final runner = SessionRunner(s);
      final answers = (rec['answers']! as List).cast<String>();
      for (final (i, a) in answers.indexed) {
        runner.answer(a);
        if (i == 4) expectJson(runner.snapshot(), rec['mid'], '$why: after 5 answers');
      }
      expect(runner.done, isTrue, reason: why);
      expectJson(runner.ratings(), rec['ratings'], '$why: ratings');
      expectJson(runner.snapshot(), rec['end'], '$why: end');
      expectJson(runner.commit(progress, rec['at']! as int), rec['progressAfter'], '$why: saved');
      expect([runner.xp, runner.accuracy], [rec['xp'], rec['accuracy']], reason: why);
      // A session survives being saved and picked up again.
      final back = Session.fromJson(asJson(s.toJson())! as Map<String, Object?>);
      expectJson(back.toJson(), rec['session'], '$why: session JSON');
    }
    expect(sessions, greaterThan(40));
  });

  test('a saved place is offered again only when it still fits', () {
    final point = m(f['point']);
    final lesson = (f['lessons']! as List).cast<Map<String, Object?>>().firstWhere((l) => l['session'] != null && l['mode'] == 'lesson' && (l['answers']! as List).length > 6);
    final session = Session.fromJson(m(lesson['session']));
    final runner = SessionRunner.restore(session, m(lesson['mid']));
    expectJson(resumePoint('es', session, runner, point['at']! as int), point, 'resume point');
    for (final r in (f['resume']! as List).cast<Map<String, Object?>>()) {
      final gone = r['gone'] as String?;
      final got = resumableSave(r['saved'], r['key']! as String, r['mode']! as String, m(r['progress']), r['now']! as int, gone == null ? null : (id) => id != gone);
      expect(got != null, r['out'], reason: '${r['key']} ${r['mode']} at ${r['now']}');
    }
  });

  test('saving a corrected sentence works as on the web', () {
    for (final c in (f['custom']! as List).cast<Map<String, Object?>>()) {
      final card = m(c['card']);
      final got = addCustomCard(m(c['progress']), c['code']! as String, t: card['t'], g: card['g'], now: 1768469400000);
      expectJson({'id': got.id, 'added': got.added, 'progress': got.progress}, c['out'], '${card['t']}');
    }
  });

  test('deck figures, lesson practice and stairs match', () {
    for (final h in (f['helpers']! as List).cast<Map<String, Object?>>()) {
      final course = h['course']! as String;
      if (h['kind'] == 'deck') {
        final d = deckStats(m(h['progress']), DateTime.fromMillisecondsSinceEpoch(h['now']! as int, isUtc: true));
        expectJson({'counts': d.counts, 'forecast': d.forecast}, h['out'], '$course deck');
      } else if (h['kind'] == 'lessonPractice') {
        final code = codeOf(course);
        final lesson = indexOf(course).lessons.firstWhere((l) => l.id == h['lesson']);
        final s = lessonPractice(lesson, m(h['progress']), code, Caps.forCourse(code, tts: true), rng(77));
        expectJson(s.toJson(), h['out'], '$course lesson practice');
      }
    }
    for (final s in (f['steps']! as List).cast<Map<String, Object?>>()) {
      final v = visibleSteps(s['total']! as int, s['at']! as int, all: s['all']! as bool);
      expectJson({'from': v.from, 'to': v.to, 'below': v.below, 'above': v.above}, s['out'], '$s');
    }
  });

  test('word helpers on real sentences match (gaps, options, swaps, tiles)', () {
    var n = 0;
    for (final h in (f['helpers']! as List).cast<Map<String, Object?>>().where((h) => h['kind'] == 'card')) {
      final course = h['course']! as String;
      final code = codeOf(course);
      final words = cutterOf(code);
      final index = indexOf(course);
      final card = index.cards[h['id']]!;
      final pool = [for (final c in index.cards.values) if (c.unitId == card.unitId && c.id != card.id) c];
      final toks = words.of(card.t);
      final seed = h['seed']! as int;
      final why = '$course ${card.t}';
      expect(gapIndex(toks, rng(seed)), h['gapIndex'], reason: why);
      final gp = gapParts(card.t, toks, toks.length ~/ 2);
      expectJson(gp == null ? null : {'before': gp.before, 'word': gp.word, 'after': gp.after}, h['gapParts'], '$why gapParts');
      expectJson(toks.isEmpty ? null : wordOptions(toks[0], pool, code, words, rng(seed)), h['wordOptions'], '$why options');
      final sp = spellTiles(card.t, pool, rng(seed));
      expectJson({'answer': sp.answer, 'tiles': [for (final t in sp.tiles) {'text': t.text, 'i': t.i}]}, h['spellTiles'], '$why spell');
      final sw = swapWord(card, pool, code, words, rng(seed));
      expectJson(sw == null ? null : {'at': sw.at, 'original': sw.original, 'tokens': sw.tokens, 'text': sw.text}, h['swapWord'], '$why swap');
      final half = splitHalf(card.t, words);
      expectJson(half == null ? null : {'start': half.start, 'rest': half.rest}, h['splitHalf'], '$why half');
      expectJson(distractors(card, pool, 3, 't', code, rng(seed)), h['distractorsT'], '$why distractors t');
      expectJson(distractors(card, pool, 3, 'g', code, rng(seed)), h['distractorsG'], '$why distractors g');
      final item = SessionItem(type: 'build', id: card.id);
      expect(shownType(item, card, const Caps(tts: true), words), h['shownBuild'], reason: why);
      final tiles = sentenceTiles(card, index.cards.values, words, rng(seed));
      expectJson([for (final t in tiles) {'text': t.text, 'i': t.i}], h['tiles'], '$why tiles');
      n++;
    }
    expect(n, greaterThan(100));
  });

  test('skill totals and what may be shown of them match', () {
    for (final s in (f['skills']! as List).cast<Map<String, Object?>>()) {
      final got = mergeSkills(s['stored'], (s['tries'] as Map?)?.cast(), 1768469400000);
      final want = m(s['out']);
      // A damaged count ("x") plus 1 is the text "x1" on the web; Dart counts it as 0 + 1.
      if (m(want['listen'])['n'] == 'x1') want['listen'] = {...m(want['listen']), 'n': 1};
      expectJson(got, want, '${s['stored']}');
    }
    for (final s in (f['summaries']! as List).cast<Map<String, Object?>>()) {
      final x = skillSummary(s['entry']);
      expectJson({'n': x.n, 'ok': x.ok, 'last': x.last, 'percent': x.percent}, s['out'], '${s['entry']}');
    }
  });
}
