import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:spark_lingo/engine/fun.dart';
import 'package:spark_lingo/engine/random.dart';
import 'package:spark_lingo/engine/session.dart';

import 'fixtures.dart';
import 'lessons_test.dart' show expectJson, indexOf, m;

DateTime _at(Object? ms) => DateTime.fromMillisecondsSinceEpoch((ms! as num).toInt(), isUtc: true);
Map<String, Object?> _content(String name) => jsonDecode(File('content/$name').readAsStringSync()) as Map<String, Object?>;
List<Map<String, Object?>> _list(Object? v) => (v! as List).cast<Map<String, Object?>>();

void main() {
  final f = fixture('fun.json');

  test('the week view matches the web app on every day, target and first day', () {
    final activity = m(f['activity']);
    for (final w in _list(f['weeks'])) {
      final v = weekView(w['empty'] == true ? null : activity, _at(w['now']), target: w['target']! as int, firstDay: w['firstDay']! as int);
      expectJson(
        {
          'days': [
            for (final d in v.days) {'key': d.key, 'ts': d.ts, 'active': d.active, 'when': d.when, 'state': d.state},
          ],
          'done': v.done,
          'target': v.target,
          'met': v.met,
        },
        w['out'],
        'week at ${w['now']} target ${w['target']} first ${w['firstDay']}',
      );
      // On a phone the same wall-clock time is local: the same days and states
      // (the instants differ by the time zone, so ts is left out).
      final u = _at(w['now']);
      final local = weekView(w['empty'] == true ? null : activity, DateTime(u.year, u.month, u.day, u.hour, u.minute), target: w['target']! as int, firstDay: w['firstDay']! as int);
      final want = m(w['out']);
      expect(
        [
          for (final d in local.days) [d.key, d.active, d.when, d.state],
        ],
        [
          for (final d in (want['days']! as List).cast<Map>()) [d['key'], d['active'], d['when'], d['state']],
        ],
        reason: 'local week at ${w['now']}',
      );
      expect(local.days.every((d) => !d.ts.isNegative && DateTime.fromMillisecondsSinceEpoch(d.ts).hour == 12), isTrue, reason: 'local noon');
    }
  });

  test('landings: flights, when they open, and their recall sessions', () {
    final progress = {for (final l in _list(f['landings']).where((l) => l['progressOf'] != null)) l['progressOf']! as String: m(l['progress'])};
    var built = 0;
    for (final l in _list(f['landings']).where((l) => l['progressOf'] == null)) {
      final code = l['code']! as String;
      final index = indexOf(code);
      final flights = flightsOf(index.lessons.where((x) => x.unitId == l['unitId']).toList());
      final flight = flights[l['f']! as int];
      final why = '$code ${l['key']} typing ${l['typing']}';
      expect([for (final x in flight) x.id], l['flight'], reason: why);
      expect(landingKey(l['unitId']! as String, l['f']! as int), l['key'], reason: why);
      expect(landingOpen(flight, progress[code]!['lessonsDone']! as List), l['open'], reason: why);
      final s = landingSession(
        code: code,
        flightLessons: flight,
        progress: progress[code]!,
        key: l['key']! as String,
        caps: Caps(tts: true, typing: l['typing']! as bool),
        rand: rng(l['seed']! as int),
      );
      expectJson(s?.toJson(), l['session'], why);
      if (s != null) built++;
    }
    expect(built, greaterThan(20));
    for (final p in _list(f['passed'])) {
      expect(landingPassed(p['total']! as int, p['missed']! as int), p['out'], reason: '$p');
    }
  });

  test('outfits, the wardrobe and guess-first lessons', () {
    for (final o in _list(f['outfits'])) {
      expect(outfitFor(o['owned']! as List, o['key']! as String), o['out'], reason: '$o');
    }
    for (final c in _list(f['cosmetics'])) {
      expectJson(cleanCosmetics(c['input']), c['out'], 'cosmetics ${c['input']}');
    }
    for (final g in _list(f['guesses'])) {
      final s = markGuess(Session.fromJson(m(asJson(g['session']))), g['index']! as int);
      expectJson(s?.toJson(), g['out'], 'guess ${g['index']}');
      if (g['runner'] != null) expectJson(SessionRunner(s!).snapshot(), g['runner'], 'runner keeps the guess ${g['index']}');
    }
    expect(markGuess(null, 2), isNull);
  });

  test('the daily phrase and its quizzes', () {
    final phrases = [for (final p in (_content('daily.json')['phrases']! as List)) m(p)];
    for (final d in _list(f['days'])) {
      final list = d['first'] == null ? phrases : phrases.sublist(0, d['first']! as int);
      final p = dailyPhrase(list, _at(d['now']));
      expect(p == null ? -1 : phrases.indexOf(p), d['out'], reason: 'day ${d['now']}');
    }
    expect(dailyPhrase(null, _at(0)), isNull);
    expect(dailyPhrase(const [], _at(0)), isNull);
    final scripts = m(f['scripts']);
    String? scriptOf(String c) => scripts[c] as String?;
    for (final q in _list(f['quizzes'])) {
      final i = q['phrase']! as int;
      final phrase = i < 0 ? null : phrases[i];
      final skip = (q['skip']! as List).cast<String>();
      final target = q['target']! as String;
      final got = phraseQuiz(phrase, target, rng(q['seed']! as int), skip: skip, scriptOf: q['withScripts'] == true ? scriptOf : null);
      expect(got, q['out'], reason: '$target ${q['seed']}');
      if (phrase != null) expect(sameScript(phrase, target, scriptOf, skip: skip), q['same'], reason: target);
    }
    for (final q in _list(f['meanings'])) {
      final list = q['custom'] == null ? phrases : [for (final p in q['custom']! as List) m(p)];
      final got = meaningQuiz(list, list[q['today']! as int], q['target']! as String, rng(q['seed']! as int));
      expect(got?.map(list.indexOf).toList(), q['out'], reason: '${q['target']} ${q['seed']}');
    }
  });

  test('sittings, the break note and reviews due by tomorrow', () {
    for (final s in _list(f['sittings'])) {
      final now = s['now']! as int;
      final started = sitting(s['before'], now);
      expectJson(started, s['started'], 'sitting at $now');
      expect(breakDue(started, now), s['due'], reason: 'break at $now');
      expectJson(sittingEnd(s['told'] == true ? {...started, 'told': true} : started, s['end']! as int), s['ended'], 'end at $now');
      if (s.containsKey('oddDue')) {
        expect(breakDue(s['before'], now), s['oddDue'], reason: 'odd ${s['before']}');
        expectJson(sittingEnd(s['before'], s['end']! as int), s['oddEnded'], 'odd end ${s['before']}');
      }
    }
    for (final d in _list(f['dues'])) {
      final progress = m(_list(f['landings']).firstWhere((l) => l['progressOf'] == d['code'])['progress']);
      expect(dueByTomorrow(progress, _at(d['now'])), d['out'], reason: '${d['code']} ${d['now']}');
    }
  });

  test('duels: which sentences, and the scores', () {
    for (final d in _list(f['duels'])) {
      final code = d['code']! as String;
      var progress = m(_list(f['landings']).firstWhere((l) => l['progressOf'] == code)['progress']);
      if (d['few'] == true) progress = {'cards': Map.fromEntries(m(progress['cards']).entries.take(4)), 'lessonsDone': <Object?>[]};
      expect(duelCards(indexOf(code), progress, rng(d['seed']! as int)), d['out'], reason: '$code ${d['seed']}');
    }
    for (final s in _list(f['scores'])) {
      final rounds = [for (final r in (s['rounds']! as List).cast<List>()) (r[0] as bool, r[1] as bool)];
      final got = duelScore(rounds);
      expectJson({'p1': got.p1, 'p2': got.p2, 'team': got.team}, s['out'], '$rounds');
    }
    final data = _content('funny.json');
    for (final x in _list(f['funny'])) {
      expect(funnySet(x['none'] == true ? null : data, x['code']! as String).toList(), x['out'], reason: '${x['code']}');
    }
  });
}
