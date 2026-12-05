// Skill practice, ported 1:1 from app/practice.js. Pure logic.
//
// Practice never changes review dates (the FSRS schedule). It only records
// first tries per skill and keeps the list of sentences to try again.
// What counts for which skill is deliberately strict: choosing or ordering
// given words is reading, never writing, and speaking is the learner's own
// rating, never a score.

import 'random.dart';
import 'session.dart';
import 'store.dart' show Json;
import 'text.dart';
import 'tokens.dart';

const skills = ['read', 'listen', 'write', 'speak'];

/// Interface strings, translated where they are shown.
const skillLabel = {'read': 'Reading', 'listen': 'Listening', 'write': 'Writing', 'speak': 'Speaking'};
const practiceLengths = {'short': 6, 'normal': 12};

/// Below this many first tries a percentage would mislead, so none is shown.
const minTries = 10;

/// Courses written with characters that cannot be typed from a small key set.
const characterTiles = {'ja', 'zh'};

const _skillOf = {
  'meaning': 'read', 'match': 'read', 'flash': 'read', 'spot': 'read', //
  'soundMatch': 'listen', 'order': 'listen', 'trueFalse': 'listen', 'dictate': 'listen',
  'finishIt': 'write', 'fixIt': 'write', 'type': 'write', 'spell': 'write',
  'speak': 'speak', 'sayIt': 'speak', 'sayThree': 'speak',
};

/// One thing to do in a skill. [title] and [note] are interface strings.
typedef Activity = ({String id, String title, String note});

/// What you can do in each skill. None of these is a lesson exercise.
const activities = <String, List<Activity>>{
  'read': [
    (id: 'match', title: 'Match', note: 'Sentences and meanings'),
    (id: 'flash', title: 'Quick read', note: 'Catch it before it hides'),
    (id: 'spot', title: 'Spot the mistake', note: 'Find the wrong word'),
  ],
  'listen': [
    (id: 'soundMatch', title: 'Sound match', note: 'Sounds and sentences'),
    (id: 'order', title: 'Order by ear', note: 'Three in a row'),
    (id: 'trueFalse', title: 'True or false', note: 'Does the meaning fit?'),
    (id: 'dictate', title: 'Dictation', note: 'Write what you hear'),
  ],
  'write': [
    (id: 'finishIt', title: 'Finish it', note: 'Write the second half'),
    (id: 'fixIt', title: 'Fix it', note: 'Correct a wrong word'),
    (id: 'compose', title: 'Your own sentence', note: 'Checked by you'),
  ],
  'speak': [
    (id: 'speak', title: 'Echo', note: 'Say it like the model'),
    (id: 'sayIt', title: 'From memory', note: 'Say it, then compare'),
    (id: 'sayThree', title: 'Keep talking', note: 'Three without stopping'),
  ],
};
const _minPool = 6;
const _groupSize = {'match': 4, 'soundMatch': 4, 'order': 3, 'sayThree': 3};

/// Activities this course can offer in a skill.
List<Activity> activitiesFor(String skill, String code) {
  if (skill == 'write' && characterTiles.contains(code)) {
    return [(id: 'spell', title: 'Build it', note: 'Put the characters in order'), activities['write']![2]];
  }
  return activities[skill] ?? const [];
}

String? skillOf(String type) => _skillOf[type];

Json emptySkills() => {for (final k in skills) k: {'n': 0, 'ok': 0, 'last': null}};

Map<String, Object?> _map(Object? v) => v is Map ? v.cast<String, Object?>() : const {};
num _num(Object? v) => v is num ? v : 0;

/// Adds one session's first tries (`{read: {n, ok}}`) to the stored totals.
Json mergeSkills(Object? stored, Map<String, Object?>? tries, int now) {
  final out = {...emptySkills(), ..._map(stored)};
  for (final MapEntry(key: k, value: v) in (tries ?? const {}).entries) {
    final t = _map(v);
    if (!skills.contains(k) || _num(t['n']) == 0) continue;
    final had = _map(out[k]);
    out[k] = {'n': _num(had['n']) + _num(t['n']), 'ok': _num(had['ok']) + _num(t['ok']), 'last': now};
  }
  return out;
}

/// What may honestly be shown for a skill: no percentage until [minTries].
({num n, num ok, Object? last, int? percent}) skillSummary(Object? entry) {
  final e = _map(entry);
  final n = e['n'] is num ? e['n']! as num : 0;
  final ok = e['ok'] is num ? e['ok']! as num : 0;
  return (n: n, ok: ok, last: e['last'], percent: n >= minTries ? ((ok / n) * 100 + 0.5).floor() : null);
}

/// Sentences the learner has met, weakest first with some variety.
List<String> metIds(Json progress, CourseIndex index, double Function() rand) {
  final ids = [
    for (final e in _map(progress['cards']).entries)
      if (_map(e.value)['state'] != 'new' && index.cards.containsKey(e.key)) (e.key, _num(_map(e.value)['s']) * (0.5 + rand())),
  ];
  return [for (final x in stableSorted(ids, (a, b) => byNumber(a.$2, b.$2))) x.$1];
}

List<String> mistakeIds(Json progress, CourseIndex index) {
  final ids = [
    for (final e in _map(progress['mistakes']).entries)
      if (index.cards.containsKey(e.key)) (e.key, _num(e.value)),
  ];
  return [for (final x in stableSorted(ids, (a, b) => byNumber(b.$2, a.$2))) x.$1];
}

/// Position of the word to hide, or -1 when the sentence is too short.
int gapIndex(List<String> tokens, double Function() rand) {
  if (tokens.length < 2) return -1;
  final byLength = stableSorted([for (final (i, t) in tokens.indexed) (i, codePoints(t))], (a, b) => byNumber(b.$2, a.$2));
  final longest = byLength.take((tokens.length / 2).ceil().clamp(1, tokens.length)).toList();
  return longest[(rand() * longest.length).floor()].$1;
}

/// A sentence split around one of its tokens, so it can be shown with a blank.
typedef GapParts = ({String before, String word, String after});

GapParts? gapParts(String text, List<String> tokens, int i) {
  var from = 0;
  for (var k = 0; k <= i && k < tokens.length; k++) {
    final at = text.indexOf(tokens[k], from);
    if (at < 0) return null;
    if (k == i) return (before: text.substring(0, at), word: tokens[k], after: text.substring(at + tokens[k].length));
    from = at + tokens[k].length;
  }
  return null;
}

/// Three other words of similar length from sentences in the course, with [word], shuffled.
List<String> wordOptions(String word, Iterable<CardRef> pool, String code, WordCutter words, double Function() rand) {
  final key = normalize(word, code);
  final len = codePoints(word);
  final seen = {key};
  final out = <String>[];
  final all = stableSorted(shuffle([for (final c in pool) ...words.of(c.t)], rand), (a, b) => byNumber((codePoints(a) - len).abs(), (codePoints(b) - len).abs()));
  for (final w in all) {
    final k = normalize(w, code);
    if (k.isEmpty || seen.contains(k)) continue;
    seen.add(k);
    out.add(w);
    if (out.length == 3) break;
  }
  return shuffle([word, ...out], rand);
}

final _spellChar = RegExp(r'^[\p{L}\p{N}ー々]$', unicode: true);
final _letter = RegExp(r'^\p{L}$', unicode: true);
List<String> _chars(String s) => [for (final r in s.runes) String.fromCharCode(r)];

/// Character tiles for ja and zh: the sentence's characters plus a few others.
({List<String> answer, List<({String text, int i})> tiles}) spellTiles(String text, Iterable<CardRef> pool, double Function() rand) {
  final chars = _chars(text).where(_spellChar.hasMatch).toList();
  final others = <String>{for (final c in pool) ..._chars(c.t).where(_letter.hasMatch)}.toList();
  return (answer: chars, tiles: buildTiles(chars, others, rand, 4));
}

/// A sentence with one word swapped for another of similar length.
({int at, String original, List<String> tokens, String text})? swapWord(CardRef card, Iterable<CardRef> pool, String code, WordCutter words, double Function() rand) {
  final tokens = words.of(card.t);
  if (tokens.length < 3) return null;
  final at = gapIndex(tokens, rand);
  final parts = gapParts(card.t, tokens, at);
  if (parts == null) return null;
  final nWord = normalize(parts.word, code);
  String? wrong;
  for (final w in wordOptions(parts.word, pool, code, words, rand)) {
    if (normalize(w, code) != nWord && !tokens.any((t) => normalize(t, code) == normalize(w, code))) {
      wrong = w;
      break;
    }
  }
  if (wrong == null) return null;
  // Same capital as the word it replaces, so the capital gives nothing away.
  final first = _chars(parts.word).first;
  final upper = first != first.toLowerCase();
  final w = _chars(wrong);
  final shown = code == 'de' ? wrong : (upper ? w.first.toUpperCase() : w.first.toLowerCase()) + w.skip(1).join();
  return (at: at, original: parts.word, tokens: [for (final (i, t) in tokens.indexed) i == at ? shown : t], text: parts.before + shown + parts.after);
}

/// Beginning and rest of a sentence, or null when it is too short.
({String start, String rest})? splitHalf(String text, WordCutter words) {
  final tokens = words.of(text);
  if (tokens.length < 4) return null;
  final p = gapParts(text, tokens, tokens.length ~/ 2);
  return p == null ? null : (start: p.before.trim(), rest: (p.word + p.after).trim());
}

/// Why a skill cannot be practised here (an interface string), or null when it can.
String? unavailable(String skill, Caps caps) {
  if ((skill == 'listen' || skill == 'speak') && !caps.tts) return 'Needs a voice for this language on your device.';
  if (skill == 'speak' && caps.recorder != true) return 'This device or browser cannot record.';
  return null;
}

/// Sentences to practise with: the ones met (weakest first), topped up to six
/// with the next ones in the course so practice never waits for a lesson.
({List<String> ids, Set<String> fresh}) practicePool(Json progress, CourseIndex index, int size, double Function() rand, [bool Function(String id)? fits]) {
  final fit = fits ?? (_) => true;
  final met = metIds(progress, index, rand).take(size).toList();
  final fresh = <String>[];
  final want = _minPool - met.length;
  if (want > 0) {
    final cards = _map(progress['cards']);
    final unmet = [for (final l in index.lessons) ...l.cards].where((id) => cards[id] == null).take(24).toList();
    fresh.addAll([...unmet.where(fit), ...unmet.where((id) => !fit(id))].take(want));
  }
  return (ids: [...met, ...fresh], fresh: fresh.toSet());
}

/// A practice session for one skill (one activity, or 'mix'), or for past
/// mistakes (skill 'mistakes'). Null when there is nothing to practise.
Session? buildPractice({
  required String code,
  required CourseIndex index,
  required Json progress,
  required String skill,
  required WordCutter words,
  String activity = 'mix',
  String length = 'short',
  required Caps caps,
  required int seed,
}) {
  final rand = rng(seed);
  final size = practiceLengths[length] ?? practiceLengths['short']!;
  int wordCount(String id) => words.of(index.cards[id]!.t).length;
  Session session(List<SessionItem> items, {String? activity}) =>
      Session(mode: 'skill', skill: skill, code: code, items: items, newIds: const [], reviewIds: const [], caps: caps, seed: seed, activity: activity);

  if (skill == 'mistakes') {
    final items = [
      for (final id in mistakeIds(progress, index).take(size)) SessionItem(type: wordCount(id) >= 3 ? 'spot' : 'meaning', id: id, retryType: 'meaning'),
    ];
    return items.isEmpty ? null : session(items);
  }
  if (unavailable(skill, caps) != null) return null;
  final all = [for (final a in activitiesFor(skill, code)) a.id];
  final mixed = activity == 'mix' || !all.contains(activity);
  // Free writing is asked once, at the end, when mixed with the rest.
  final types = mixed ? all.where((t) => t != 'compose').toList() : [activity];
  final rounds = types.any(_groupSize.containsKey);
  final pool = practicePool(progress, index, rounds ? size * 2 : size, rand, (id) => wordCount(id) >= 4 && wordCount(id) <= 7);
  if (pool.ids.isEmpty) return null;
  final items = <SessionItem>[];
  final seen = <String>{};
  // Meet a new sentence once before being asked anything about it.
  void meet(List<String> list) {
    for (final id in list) {
      if (pool.fresh.contains(id) && seen.add(id)) items.add(SessionItem(type: 'preview', id: id));
    }
  }

  final queue = shuffle(pool.ids, rand);
  var at = 0;
  // Sentences in one round must differ in text and meaning.
  // Activities about words inside a sentence get sentences long enough for them.
  List<String> take(int n, [int min = 1]) {
    final out = <CardRef>[];
    if (min > 1) {
      var k = -1;
      for (var i = 0; i < queue.length; i++) {
        if (wordCount(queue[(at + i) % queue.length]) >= min) {
          k = i;
          break;
        }
      }
      if (k > 0) {
        final j = (at + k) % queue.length;
        final a = at % queue.length;
        final x = queue[a];
        queue[a] = queue[j];
        queue[j] = x;
      }
    }
    for (var k = 0; k < queue.length && out.length < n; k++) {
      final c = index.cards[queue[(at + k) % queue.length]]!;
      if (!out.any((o) => o.id == c.id || o.t == c.t || o.g == c.g)) out.add(c);
    }
    at += n;
    return [for (final c in out) c.id];
  }

  const minWords = {'finishIt': 4, 'fixIt': 3, 'spot': 3};
  final target = types.length == 1 && (rounds || types[0] == 'compose') ? ((size / 3) + 0.5).floor().clamp(2, 1 << 30) : size;
  for (var i = 0; i < target; i++) {
    final type = types[i % types.length];
    final n = _groupSize[type] ?? 1;
    final picked = take(n, minWords[type] ?? 1);
    if (picked.length < n) continue;
    meet(picked);
    items.add(n > 1 ? SessionItem(type: type, id: picked[0], ids: picked) : SessionItem(type: type, id: picked[0], retryType: type));
  }
  if (mixed && all.contains('compose')) {
    meet([queue[0]]);
    items.add(SessionItem(type: 'compose', id: queue[0]));
  }
  return items.isEmpty ? null : session(items, activity: activity);
}
