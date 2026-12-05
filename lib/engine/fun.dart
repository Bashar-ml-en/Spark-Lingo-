// The fun layer, ported 1:1 from app/fun.js: weekly target with rest days,
// landings at the top of each flight, outfits for the climber, the daily
// phrase, the break note and pass-and-play duels. Pure logic: no widgets, no
// storage. Nothing here is paid for, random by odds, or invented: every number
// comes from the learner's own answers.
//
// Times are DateTime values: the device's local time in the app, UTC in
// tests, as the web app uses the browser's time zone.

import 'random.dart';
import 'session.dart' show CourseIndex, LessonRef, Session, SessionItem, Caps;
import 'stairs.dart' show flight;
import 'store.dart' show Json, dayKey;

Map<String, Object?> _map(Object? v) => v is Map ? v.cast<String, Object?>() : const {};

/// A value as JavaScript's arithmetic reads it (`Number(v)`): null is 0,
/// numeric text is its number, true is 1; anything else is NaN.
double _jsNum(Object? v) {
  if (v == null) return 0;
  if (v is num) return v.toDouble();
  if (v is bool) return v ? 1 : 0;
  if (v is String) {
    final t = v.trim();
    return t.isEmpty ? 0 : (double.tryParse(t) ?? int.tryParse(t)?.toDouble() ?? double.nan);
  }
  return double.nan;
}

/// `m[key]` as JavaScript reads it: a missing key is undefined, which is NaN.
double _field(Map<String, Object?> m, String key) => m.containsKey(key) ? _jsNum(m[key]) : double.nan;
bool _met(Object? card) => card is Map && card['state'] != 'new';
const _dayMs = 86400000;

// ---------- Weekly target ----------

const weekTargets = [3, 4, 5, 6, 7];
const defaultWeekTarget = 5;

/// One day of the week view. [state]: done, today, ahead, rest or off.
typedef WeekDay = ({String key, int ts, bool active, String when, String state});

DateTime _sameZone(DateTime like, int y, int m, int d, [int h = 0, int min = 0, int s = 0, int ms = 0]) => like.isUtc ? DateTime.utc(y, m, d, h, min, s, ms) : DateTime(y, m, d, h, min, s, ms);

/// This week, day by day. [firstDay]: 1 = Monday … 7 = Sunday.
/// Days off are "rest" while the target is met or can still be met; after that
/// they are just "off". Nothing here changes the day streak.
({List<WeekDay> days, int done, int target, bool met}) weekView(Object? activity, DateTime now, {int target = defaultWeekTarget, int firstDay = 1}) {
  final today = _sameZone(now, now.year, now.month, now.day, 12);
  final iso = today.weekday; // 1 = Monday … 7 = Sunday, as getDay() || 7
  final start = _sameZone(today, today.year, today.month, today.day - ((iso - firstDay + 7) % 7), 12);
  final todayKey = dayKey(now);
  final raw = [
    for (var i = 0; i < 7; i++)
      () {
        final d = _sameZone(start, start.year, start.month, start.day + i, 12);
        final key = dayKey(d);
        final xp = _map(activity)[key];
        return (
          key: key,
          ts: d.millisecondsSinceEpoch,
          // `(activity[key] ?? 0) > 0`, compared as JavaScript does.
          active: _jsNum(xp) > 0,
          when: key == todayKey ? 'today' : (d.isBefore(today) ? 'past' : 'ahead'),
        );
      }(),
  ];
  final done = raw.where((d) => d.active).length;
  final left = raw.where((d) => d.when != 'past' && !d.active).length;
  final reachable = done + left >= target;
  final days = [
    for (final d in raw)
      (
        key: d.key,
        ts: d.ts,
        active: d.active,
        when: d.when,
        state: d.active
            ? 'done'
            : d.when == 'today'
            ? 'today'
            : d.when == 'ahead'
            ? 'ahead'
            : (done >= target || reachable ? 'rest' : 'off'),
      ),
  ];
  return (days: days, done: done, target: target, met: done >= target);
}

// ---------- Landings ----------

/// A unit's lessons in flights of [flight], in order.
List<List<LessonRef>> flightsOf(List<LessonRef> lessons) => [
  for (var f = 0; f * flight < lessons.length; f++) lessons.sublist(f * flight, (f + 1) * flight > lessons.length ? lessons.length : (f + 1) * flight),
];

String landingKey(String unitId, int f) => '$unitId#$f';
const landingSize = 6;

/// Right first time on this many of [landingSize] to pass.
const landingPass = 5;

/// A flight earns a landing once every lesson in it is done (short last flights of 3+ count).
bool landingOpen(List<LessonRef> flightLessons, List<Object?> lessonsDone) {
  final done = lessonsDone.toSet();
  return flightLessons.length >= 3 && flightLessons.every((l) => done.contains(l.id));
}

/// A short recall test of a flight: build or write sentences from their meaning,
/// never a list of choices. Uses sentences already met. Null if too few.
Session? landingSession({required String code, required List<LessonRef> flightLessons, required Json progress, required String key, required Caps caps, required double Function() rand}) {
  final cards = _map(progress['cards']);
  final met = [for (final l in flightLessons) ...l.cards].where((id) => _met(cards[id])).toList();
  if (met.length < 3) return null;
  final ids = shuffle(met, rand).take(landingSize).toList();
  return Session(
    mode: 'landing',
    code: code,
    items: [for (final (i, id) in ids.indexed) SessionItem(type: caps.typing && i.isOdd ? 'type' : 'build', id: id, retryType: 'build')],
    // A landing never moves review dates: failing it must cost nothing.
    newIds: const [],
    reviewIds: const [],
    caps: caps,
    extra: {'landing': key},
  );
}

/// Passed when nearly every sentence was right on the first try.
bool landingPassed(int total, int missed) {
  final need = total - 1 < 1 ? 1 : (total - 1 > landingPass ? landingPass : total - 1);
  return total - missed >= need;
}

// ---------- Outfits ----------

/// The climber's wardrobe. One per landing passed; only which one is a surprise.
const outfits = ['party', 'crown', 'headphones', 'glasses', 'bow', 'flower', 'cap', 'wizard', 'scarf', 'star'];

int _hash(String s) {
  var x = 0x811C9DC5;
  for (final cp in s.runes) {
    x = imul32(x ^ cp, 16777619);
  }
  return x;
}

/// The outfit a landing gives: picked from those not yet owned, fixed by the landing's key.
String? outfitFor(List<Object?> owned, String key) {
  final left = outfits.where((o) => !owned.contains(o)).toList();
  return left.isEmpty ? null : left[_hash(key) % left.length];
}

/// Old saves have no wardrobe; unknown outfits are dropped.
Json cleanCosmetics(Object? c) {
  final m = _map(c);
  final raw = m['owned'];
  final owned = raw is List
      ? <String>{
          for (final o in raw)
            if (o is String && outfits.contains(o)) o,
        }.toList()
      : <String>[];
  return {'owned': owned, 'worn': owned.contains(m['worn']) ? m['worn'] : null};
}

// ---------- Guess, then reveal ----------

/// One lesson per flight (the middle one) opens with a guess instead of the meaning.
Session? markGuess(Session? session, int lessonIndex) {
  if (session == null || lessonIndex % flight != 2) return session;
  for (final i in session.items) {
    if (i.type == 'intro') {
      i.guess = true;
      break;
    }
  }
  return session;
}

// ---------- Daily phrase ----------

typedef Phrase = Map<String, Object?>;

/// The same phrase for everyone on a given day; the order is shuffled once so it is not alphabetical.
Phrase? dailyPhrase(List<Phrase>? phrases, DateTime now) {
  if (phrases == null || phrases.isEmpty) return null;
  final dayNumber = DateTime.utc(now.year, now.month, now.day).millisecondsSinceEpoch ~/ _dayMs;
  final order = stableSorted(List.generate(phrases.length, (i) => i), (a, b) => byNumber(_hash('p$a'), _hash('p$b')));
  return phrases[order[dayNumber % order.length]];
}

/// Which language is which: the learner's target and three others from the phrase.
/// Guesses in the target's own script come first, then other non-Latin scripts for
/// a non-Latin target, so the answer is not simply the one line in a different script.
List<String>? phraseQuiz(Phrase? phrase, String target, double Function() rand, {List<String> skip = const [], String? Function(String code)? scriptOf}) {
  if (phrase == null || !_truthy(phrase[target])) return null;
  final scriptFor = scriptOf ?? (_) => null;
  final own = scriptFor(target);
  int tier(String c) {
    final sc = scriptFor(c);
    if (own != null && sc == own) return 0;
    if (own != null && own != 'latin' && sc != null && sc != 'latin') return 1;
    return 2;
  }

  // The learner's own language would give the answer away.
  final pool = shuffle(phrase.keys.where((c) => c != target && !skip.contains(c)), rand);
  final ranked = stableSorted([for (final (i, c) in pool.indexed) (tier(c), i, c)], (a, b) => a.$1 != b.$1 ? a.$1 - b.$1 : a.$2 - b.$2);
  return shuffle([target, ...ranked.take(3).map((x) => x.$3)], rand);
}

/// How many other languages in the phrase share the target's script (the learner's own language left out).
int sameScript(Phrase phrase, String target, String? Function(String code) scriptOf, {List<String> skip = const []}) {
  final own = scriptOf(target);
  return phrase.keys.where((c) => c != target && !skip.contains(c) && own != null && scriptOf(c) == own).length;
}

/// For a course with its own script, "which one is Thai?" is answered by the script alone.
/// Instead: today's sentence and three other days' sentences, all in the target language;
/// the learner finds the one that means today's phrase. Today's is among them.
List<Phrase>? meaningQuiz(List<Phrase> phrases, Phrase? today, String target, double Function() rand) {
  if (today == null || !_truthy(today[target])) return null;
  final seen = {today[target]};
  final others = <Phrase>[];
  for (final p in shuffle(phrases.where((p) => !identical(p, today) && _truthy(p[target])), rand)) {
    if (seen.contains(p[target])) continue;
    seen.add(p[target]);
    others.add(p);
    if (others.length == 3) break;
  }
  return others.isEmpty ? null : shuffle([today, ...others], rand);
}

bool _truthy(Object? v) => v != null && v != false && v != 0 && v != '';

// ---------- Session shape ----------

/// A sitting continues while sessions are less than this far apart.
const sittingGap = 10 * 60000;
const breakAfter = 25 * 60000;

/// At the start of a session: a new sitting after a long gap, else the same one.
Json sitting(Object? prev, int now) {
  final p = _map(prev);
  // As on the web: a `last` that is not a number (NaN) keeps the sitting.
  if (!_truthy(prev) || now - _field(p, 'last') > sittingGap) return {'start': now, 'last': now, 'told': false};
  return {...p, 'last': now};
}

/// At the end of a session: however long it ran, it stays in the same sitting.
Json sittingEnd(Object? s, int now) => s is Map ? {...s.cast<String, Object?>(), 'last': now} : {'start': now, 'last': now, 'told': false};

/// Minutes in this sitting, when it is time to suggest a break (once per sitting).
int breakDue(Object? s, int now) {
  final m = _map(s);
  final gone = now - _field(m, 'start');
  // `>=` is false for NaN, as in JavaScript.
  if (!_truthy(s) || _truthy(m['told']) || !(gone >= breakAfter)) return 0;
  return (gone / 60000 + 0.5).floor();
}

/// Sentences that will be ready to review by the end of tomorrow.
int dueByTomorrow(Json progress, DateTime now) {
  final end = _sameZone(now, now.year, now.month, now.day + 1, 23, 59, 59, 999).millisecondsSinceEpoch;
  return _map(progress['cards']).values.where((c) {
    final due = _map(c)['due'];
    return _map(c)['state'] != 'new' && due is num && due <= end;
  }).length;
}

// ---------- Pass-and-play duel ----------

const duelSize = 10;

/// Sentences the owner has met first, then the course's first ones.
List<String> duelCards(CourseIndex index, Json progress, double Function() rand) {
  final cards = _map(progress['cards']);
  final met = [
    for (final e in index.cards.entries)
      if (_met(cards[e.key]) && !e.value.custom) e.key,
  ];
  final ids = met.length >= duelSize
      ? shuffle(met, rand)
      : [
          ...met,
          for (final e in index.cards.entries)
            if (!met.contains(e.key) && !e.value.custom) e.key,
        ];
  return ids.take(duelSize).toList();
}

/// Scores from rounds of (p1Right, p2Right): each player's total and the team's shared steps.
({int p1, int p2, int team}) duelScore(List<(bool, bool)> rounds) => (p1: rounds.where((r) => r.$1).length, p2: rounds.where((r) => r.$2).length, team: rounds.where((r) => r.$1 && r.$2).length);

// ---------- Funny sentences ----------

/// Approved ids for one course language (content/funny.json).
Set<String> funnySet(Object? data, String code) {
  final list = _map(data)[code];
  return list is List
      ? {
          for (final x in list)
            if (x is String) x,
        }
      : <String>{};
}
