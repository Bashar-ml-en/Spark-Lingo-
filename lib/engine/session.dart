// Builds and runs study sessions, ported 1:1 from app/session.js, plus the
// page-free lesson rules from app/main.js (what an exercise really shows, and
// the decoy tiles for building a sentence). Pure logic: no widgets, no storage.

import 'dart:math' as math;

import 'fsrs.dart';
import 'practice.dart' show skillOf, mergeSkills;
import 'random.dart';
import 'store.dart' show Json;
import 'text.dart';
import 'tokens.dart';

const latinTyping = {'es', 'fr', 'de', 'it', 'pt', 'ms', 'tl', 'en'};
const newPerLesson = 8;
const maxReviewsInLesson = 4;
const maxReviewsInReview = 20;
const maxRetries = 2;
// Same reward whatever you say about your own speaking, so rating is honest.
const _speakXp = 8;
const _selfRated = {'speak', 'sayIt', 'sayThree', 'writeLetter'};
// Rounds of several sentences: scored together, never repeated.
const _rounds = {'match', 'soundMatch', 'order'};

/// A sentence of the course (or one the learner saved), with where it sits.
class CardRef {
  const CardRef({required this.id, required this.t, this.g, this.lessonId, this.unitId, this.custom = false});
  final String id;

  /// The sentence in the language learned.
  final String t;

  /// Its meaning in the learner's language.
  final String? g;
  final String? lessonId;
  final String? unitId;

  /// Saved by the learner, not from the course.
  final bool custom;
}

class LessonRef {
  const LessonRef({required this.id, required this.unitId, required this.unitIndex, required this.index, required this.cards});
  final String id;
  final String unitId;
  final int unitIndex;
  final int index;
  final List<String> cards;
}

/// Card lookup and lessons in teaching order.
class CourseIndex {
  CourseIndex(this.cards, this.lessons);
  final Map<String, CardRef> cards;
  final List<LessonRef> lessons;
}

/// Indexes a course file (`{units: [{id, lessons: [{id, cards: [{id, t, g}]}]}]}`).
CourseIndex indexCourse(Map<String, Object?> course) {
  final cards = <String, CardRef>{};
  final lessons = <LessonRef>[];
  final units = (course['units'] as List? ?? const []).cast<Map>();
  for (final (ui, u) in units.indexed) {
    for (final (li, l) in (u['lessons'] as List).cast<Map>().indexed) {
      final list = (l['cards'] as List).cast<Map>();
      lessons.add(LessonRef(id: l['id'] as String, unitId: u['id'] as String, unitIndex: ui, index: li, cards: [for (final c in list) c['id'] as String]));
      for (final c in list) {
        cards[c['id'] as String] = CardRef(id: c['id'] as String, t: c['t'] as String, g: c['g'] as String?, lessonId: l['id'] as String, unitId: u['id'] as String);
      }
    }
  }
  return CourseIndex(cards, lessons);
}

Map<String, Object?> _map(Object? v) => v is Map ? v.cast<String, Object?>() : const {};
Card? _card(Object? v) => v is Map ? Card.fromJson(v.cast<String, Object?>()) : null;

LessonRef? nextLesson(CourseIndex index, Json progress) {
  final done = {...(progress['lessonsDone'] as List)};
  final cards = _map(progress['cards']);
  // A finished lesson whose contents were re-ordered may hold sentences the
  // learner has never seen; those are taught rather than silently skipped.
  for (final l in index.lessons) {
    if (!done.contains(l.id) || l.cards.any((id) => !_truthyCard(cards[id]))) return l;
  }
  return null;
}

bool _truthyCard(Object? v) => v != null && v != false && v != 0 && v != '';

List<String> dueIds(Json progress, int now) {
  final due = [
    for (final e in _map(progress['cards']).entries)
      if (isDue(_card(e.value), now)) (e.key, _card(e.value)!.due),
  ];
  return [for (final d in stableSorted(due, (a, b) => byNumber(a.$2, b.$2))) d.$1];
}

/// Up to [n] distinct wrong options for a multiple-choice question.
/// [field] picks the text: `t` (sentence) or `g` (meaning).
List<String> distractors(CardRef answer, List<CardRef> pool, int n, String field, String code, double Function() rand) {
  String text(CardRef c) => (field == 't' ? c.t : c.g) ?? '';
  final target = normalize(text(answer), code);
  final len = codePoints(text(answer));
  final seen = {target};
  final candidates = stableSorted(shuffle(pool, rand), (a, b) => byNumber((codePoints(text(a)) - len).abs(), (codePoints(text(b)) - len).abs()));
  final out = <String>[];
  for (final c in candidates.take(n * 6)) {
    final k = normalize(text(c), code);
    if (seen.contains(k)) continue;
    seen.add(k);
    out.add(text(c));
    if (out.length == n) break;
  }
  return out;
}

/// What this device can do: a voice for the language, typing its script, and
/// (for practice) recording. [recorder] is null where the web app does not ask.
class Caps {
  const Caps({this.tts = false, this.typing = false, this.recorder});
  final bool tts;
  final bool typing;
  final bool? recorder;
  Json toJson() => {'tts': tts, 'typing': typing, if (recorder != null) 'recorder': recorder};
  factory Caps.fromJson(Map<String, Object?> j) =>
      Caps(tts: j['tts'] == true, typing: j['typing'] == true, recorder: j['recorder'] is bool ? j['recorder'] as bool : null);

  /// The web app's caps(course): a voice, and Latin typing.
  factory Caps.forCourse(String code, {required bool tts, bool? recorder}) => Caps(tts: tts, typing: latinTyping.contains(code), recorder: recorder);
}

/// Picks an exercise type for a review card based on how well it is known.
String reviewType(Card? card, Caps caps, double Function() rand) {
  final s = card?.s ?? 0;
  final options = s < 3
      ? ['meaning', caps.tts ? 'listen' : 'recall']
      : s < 10
          ? ['recall', 'build']
          : [caps.typing ? 'type' : 'build', 'build'];
  return options[(rand() * options.length).floor()];
}

/// One step of a session. [key] is a number for planned steps and `r<n>` for retries.
class SessionItem {
  SessionItem({required this.type, required this.id, this.review = false, this.retry = false, this.retryType, this.ids, this.key, this.guess = false});
  String type;
  final String id;
  final bool review;
  final bool retry;
  final String? retryType;

  /// The sentences of a round (match, order, ...).
  final List<String>? ids;
  Object? key;

  /// A new sentence that opens with a guess instead of its meaning (fun.dart's markGuess).
  bool guess;

  Json toJson() => {
        'type': type,
        'id': id,
        if (review) 'review': true,
        if (retry) 'retry': true,
        if (retryType != null) 'retryType': retryType,
        if (ids != null) 'ids': ids,
        if (key != null) 'key': key,
        if (guess) 'guess': true,
      };

  factory SessionItem.fromJson(Map<String, Object?> j) => SessionItem(
        type: j['type']! as String,
        id: j['id']! as String,
        review: j['review'] == true,
        retry: j['retry'] == true,
        retryType: j['retryType'] as String?,
        ids: (j['ids'] as List?)?.cast<String>(),
        key: j['key'],
        guess: j['guess'] == true,
      );
}

/// A planned session. Words, letters and landings add their own fields in [extra].
class Session {
  Session({
    required this.mode,
    required this.code,
    required this.items,
    required this.newIds,
    required this.reviewIds,
    required this.caps,
    this.seed,
    this.lessonId,
    this.skill,
    this.activity,
    this.extra = const {},
  });

  /// lesson, review, skill, landing, words or letters.
  final String mode;
  final String? lessonId;
  final String code;
  final List<SessionItem> items;
  final List<String> newIds;
  final List<String> reviewIds;
  final Caps caps;
  /// Null for a lesson practised again, which the web app does not seed.
  final int? seed;
  final String? skill;
  final String? activity;
  final Map<String, Object?> extra;

  Json toJson() => {
        'mode': mode,
        if (skill != null) 'skill': skill,
        'lessonId': lessonId,
        'code': code,
        'items': [for (final i in items) i.toJson()],
        'newIds': newIds,
        'reviewIds': reviewIds,
        'caps': caps.toJson(),
        if (seed != null) 'seed': seed,
        if (activity != null) 'activity': activity,
        ...extra,
      };

  static const _known = {'mode', 'skill', 'lessonId', 'code', 'items', 'newIds', 'reviewIds', 'caps', 'seed', 'activity'};

  factory Session.fromJson(Map<String, Object?> j) => Session(
        mode: j['mode']! as String,
        lessonId: j['lessonId'] as String?,
        code: j['code']! as String,
        items: [for (final i in (j['items']! as List)) SessionItem.fromJson((i as Map).cast())],
        newIds: (j['newIds']! as List).cast<String>(),
        reviewIds: (j['reviewIds']! as List).cast<String>(),
        caps: Caps.fromJson(_map(j['caps'])),
        seed: (j['seed'] as num?)?.toInt(),
        skill: j['skill'] as String?,
        activity: j['activity'] as String?,
        extra: {for (final e in j.entries) if (!_known.contains(e.key)) e.key: e.value},
      );
}

/// Builds a session.
///  mode 'lesson': teaches the next lesson's new cards plus a few due reviews.
///  mode 'review': due reviews only.
/// [typing] defaults to whether the course is written in Latin letters.
Session? buildSession({
  required String code,
  required CourseIndex index,
  required Json progress,
  String mode = 'lesson',
  required int now,
  bool tts = false,
  bool? typing,
  int? seed,
}) {
  final s = seed ?? now;
  final rand = rng(s);
  final caps = Caps(tts: tts, typing: typing ?? latinTyping.contains(code));
  final cards = _map(progress['cards']);
  final due = dueIds(progress, now).where(index.cards.containsKey).toList();
  final items = <SessionItem>[];

  if (mode == 'lesson') {
    final lesson = nextLesson(index, progress);
    if (lesson == null) return null;
    final fresh = [
      for (final id in lesson.cards)
        if (!_truthyCard(cards[id]) || _map(cards[id])['state'] == 'new') id,
    ];
    // Phase 1: meet each card, then recognise it straight away (pairs keep it lively).
    for (var i = 0; i < fresh.length; i += 2) {
      final pair = fresh.sublist(i, math.min(i + 2, fresh.length));
      for (final id in pair) {
        items.add(SessionItem(type: 'intro', id: id));
      }
      for (final id in pair) {
        items.add(SessionItem(type: caps.tts && rand() < 0.4 ? 'listen' : 'meaning', id: id));
      }
    }
    // Phase 2: produce it (build the sentence, or type it for Latin scripts).
    final produce = [
      for (final (i, id) in shuffle(fresh, rand).indexed) SessionItem(type: caps.typing && i % 3 == 2 ? 'type' : 'build', id: id),
    ];
    final reviews = [
      for (final id in due.take(maxReviewsInLesson)) SessionItem(type: reviewType(_card(cards[id]), caps, rand), id: id, review: true),
    ];
    final tail = [...produce];
    for (final r in reviews) {
      tail.insert((rand() * (tail.length + 1)).floor(), r);
    }
    items.addAll(tail);
    return Session(mode: mode, lessonId: lesson.id, code: code, items: items, newIds: fresh, reviewIds: [for (final r in reviews) r.id], caps: caps, seed: s);
  }

  final reviewIds = due.take(maxReviewsInReview).toList();
  if (reviewIds.isEmpty) return null;
  for (final id in shuffle(reviewIds, rand)) {
    items.add(SessionItem(type: reviewType(_card(cards[id]), caps, rand), id: id, review: true));
  }
  return Session(mode: mode, code: code, items: items, newIds: const [], reviewIds: reviewIds, caps: caps, seed: s);
}

/// First tries in one skill during a session.
class Tally {
  Tally([this.n = 0, this.ok = 0]);
  int n;
  int ok;
  Json toJson() => {'n': n, 'ok': ok};
}

/// Runs a session: tracks the queue, re-queues mistakes, and turns the results
/// into one FSRS rating per card when the session ends.
class SessionRunner {
  SessionRunner(this.session)
      : queue = [
          for (final (i, it) in session.items.indexed)
            SessionItem(type: it.type, id: it.id, review: it.review, retry: it.retry, retryType: it.retryType, ids: it.ids, key: i, guess: it.guess),
        ],
        total = session.items.length;

  final Session session;
  List<SessionItem> queue;
  int pos = 0;
  int total;
  Map<String, int> mistakes = {};
  Map<String, String> firstTry = {};
  Map<String, Tally> tries = {};
  Set<String> cleared = {};
  int correct = 0;
  int answered = 0;
  int xp = 0;

  SessionItem? get current => pos < queue.length ? queue[pos] : null;
  bool get done => pos >= queue.length;

  /// Progress 0..1 that never goes backwards when mistakes are re-queued.
  double get progress => math.min(1, pos / math.max(total, queue.length));

  /// [result]: seen (intro), correct, almost or wrong. [tally] counts a round's answers.
  void answer(String result, {Tally? tally}) {
    final item = current;
    if (item == null) return;
    if (item.type != 'intro' && item.type != 'letterIntro' && item.type != 'wordIntro') {
      answered += 1;
      // Skills are measured in Practice only; lessons teach.
      final skill = session.mode == 'skill' ? skillOf(item.type) : null;
      if (skill != null && !item.retry) {
        final t = tries.putIfAbsent(skill, Tally.new);
        t.n += tally?.n ?? 1;
        t.ok += tally?.ok ?? (result != 'wrong' ? 1 : 0);
        if (result != 'wrong' && !_selfRated.contains(item.type) && !_rounds.contains(item.type)) cleared.add(item.id);
      }
      if (item.review && !item.retry && !firstTry.containsKey(item.id)) firstTry[item.id] = result;
      if (result == 'wrong' && _selfRated.contains(item.type)) {
        // A speaking self-rating of "not yet" is not a mistake to drill elsewhere.
        xp += _speakXp;
      } else if (result == 'wrong' && _rounds.contains(item.type)) {
        // Nothing to repeat.
      } else if (result == 'wrong') {
        final m = (mistakes[item.id] ?? 0) + 1;
        mistakes[item.id] = m;
        // Try again a few steps later as an easier recognition exercise (at most twice,
        // so a hard sentence never traps the learner in a loop; FSRS brings it back soon).
        if (m <= maxRetries) {
          final retry = SessionItem(type: item.retryType ?? 'meaning', retryType: item.retryType, id: item.id, review: item.review, retry: true, key: 'r$answered');
          // A closing free-writing step stays last.
          final end = queue.length - (queue.last.type == 'compose' ? 1 : 0);
          queue.insert(math.min(end, pos + 3), retry);
        }
      } else {
        correct += 1;
        xp += _selfRated.contains(item.type) ? _speakXp : (result == 'correct' ? 10 : 6);
      }
    }
    pos += 1;
  }

  /// Moves on without recording anything.
  void skip() {
    if (current != null) pos += 1;
  }

  /// FSRS rating per card id.
  Map<String, int> ratings() {
    final out = <String, int>{};
    for (final id in session.newIds) {
      final m = mistakes[id] ?? 0;
      out[id] = m == 0 ? Rating.good : (m == 1 ? Rating.hard : Rating.again);
    }
    for (final id in session.reviewIds) {
      final first = firstTry[id];
      if (first == null) continue;
      out[id] = first == 'correct' ? Rating.good : (first == 'almost' ? Rating.hard : Rating.again);
    }
    return out;
  }

  /// Applies the results to a course's progress; returns new progress.
  Json commit(Json progress, int now) {
    final cards = {..._map(progress['cards'])};
    for (final MapEntry(key: id, value: rating) in ratings().entries) {
      cards[id] = schedule(_card(cards[id]) ?? newCard, rating, now).toJson();
    }
    final lessonsDone = [...(progress['lessonsDone'] as List)];
    if (session.lessonId != null && !lessonsDone.contains(session.lessonId)) lessonsDone.add(session.lessonId);
    final bonus = answered == 0 ? 0 : (session.mode == 'lesson' ? 20 : 10);
    xp += bonus;
    // Sentences to try again: added on a miss, removed once right first time.
    final mistakesOut = {..._map(progress['mistakes'])};
    for (final id in cleared) {
      if (!mistakes.containsKey(id)) mistakesOut.remove(id);
    }
    // A landing costs nothing: its misses are not added to the list to try again.
    if (session.mode != 'landing') {
      for (final id in mistakes.keys) {
        mistakesOut[id] = now;
      }
    }
    return {
      ...progress,
      'cards': cards,
      'lessonsDone': lessonsDone,
      'mistakes': mistakesOut,
      'skills': mergeSkills(progress['skills'], {for (final e in tries.entries) e.key: e.value.toJson()}, now),
    };
  }

  double get accuracy => answered == 0 ? 1 : correct / answered;

  /// Everything needed to pick the session up again later, as plain JSON.
  Json snapshot() => {
        'queue': [for (final i in queue) i.toJson()],
        'pos': pos,
        'total': total,
        'mistakes': [for (final e in mistakes.entries) [e.key, e.value]],
        'firstTry': [for (final e in firstTry.entries) [e.key, e.value]],
        'tries': {for (final e in tries.entries) e.key: e.value.toJson()},
        'cleared': [...cleared],
        'correct': correct,
        'answered': answered,
        'xp': xp,
      };

  /// A runner for [session] at the point [snap] was taken. Lessons, reviews and
  /// practice only: word and letter sessions save through their own runners
  /// (words.dart, letters.dart), and the web app never resumes them either.
  factory SessionRunner.restore(Session session, Map<String, Object?> snap) {
    if (session.mode == 'words' || session.mode == 'letters') {
      throw ArgumentError.value(session.mode, 'session.mode', 'word and letter sessions are not resumed');
    }
    final run = SessionRunner(session)
      ..queue = [for (final i in (snap['queue']! as List)) SessionItem.fromJson((i as Map).cast())]
      ..pos = (snap['pos']! as num).toInt()
      ..total = (snap['total']! as num).toInt()
      ..mistakes = {for (final p in (snap['mistakes']! as List)) (p as List)[0] as String: (p[1] as num).toInt()}
      ..firstTry = {for (final p in (snap['firstTry']! as List)) (p as List)[0] as String: p[1] as String}
      ..tries = {
        for (final e in _map(snap['tries']).entries) e.key: Tally((_map(e.value)['n'] as num? ?? 0).toInt(), (_map(e.value)['ok'] as num? ?? 0).toInt()),
      }
      ..cleared = {...(snap['cleared']! as List).cast<String>()}
      ..correct = (snap['correct']! as num).toInt()
      ..answered = (snap['answered']! as num).toInt()
      ..xp = (snap['xp']! as num).toInt();
    return run;
  }
}

// ---------- Picking a session up again ----------
// One unfinished lesson, one review and one landing per device, each kept for 12 hours.
// Nothing is applied to progress until the session finishes, so a saved place
// never changes what the learner has learned.
const resumeKey = 'sparklingo:resume';
const resumeMs = 12 * 60 * 60 * 1000;
const resumable = {'lesson', 'review', 'landing'};

/// What to save after an answer, or null when this session is not resumable.
Json? resumePoint(String courseKey, Session session, SessionRunner runner, int now) {
  if (!resumable.contains(session.mode) || runner.done) return null;
  return {'v': 1, 'at': now, 'key': courseKey, 'session': session.toJson(), 'runner': runner.snapshot()};
}

/// The saved place for this course and mode, if it is still usable.
Map<String, Object?>? resumableSave(Object? saved, String courseKey, String mode, Json progress, int now, [bool Function(String id)? hasCard]) {
  if (saved is! Map || saved['v'] != 1 || saved['key'] != courseKey) return null;
  final session = _map(saved['session']);
  if (session['mode'] != mode) return null;
  final at = saved['at'];
  if (at is! num || !(now - at >= 0 && now - at < resumeMs)) return null;
  // A lesson finished some other way since then is not offered again.
  final lessonId = session['lessonId'];
  if (_truthyCard(lessonId) && (progress['lessonsDone'] as List).contains(lessonId)) return null;
  final r = _map(saved['runner']);
  final queue = r['queue'];
  final pos = r['pos'];
  if (queue is! List || pos is! num || !(pos > 0 && pos < queue.length)) return null;
  // After a content update a saved sentence may be gone: start fresh instead.
  if (!queue.every((it) => (hasCard ?? (_) => true)('${_map(it)['id']}'))) return null;
  return saved.cast<String, Object?>();
}

/// Sentences the learner saved (progress.customCards) are reviewed alongside
/// course cards. Merges them into the course index.
CourseIndex mergeCustomCards(CourseIndex index, Json? progress) {
  for (final e in _map(progress?['customCards']).entries) {
    final c = _map(e.value);
    index.cards.putIfAbsent(e.key, () => CardRef(id: e.key, t: '${c['t']}', g: c['g'] as String?, unitId: 'sparky', custom: true));
  }
  return index;
}

/// Stable id for a saved sentence (FNV-1a over code points, as the web app).
String customCardId(String code, String text) {
  var h = 0x811C9DC5;
  for (final cp in '$code:$text'.runes) {
    h = imul32(h ^ cp, 16777619);
  }
  return 'sp_${code}_${h.toRadixString(36)}';
}

/// Saves a sentence as a review card. It enters learning straight away (first
/// review in about 10 minutes), like a sentence missed in a lesson.
({Json progress, String? id, bool added}) addCustomCard(Json progress, String code, {Object? t, Object? g, required int now}) {
  final trimmed = (t ?? '').toString().trim();
  final text = trimmed.length > 200 ? trimmed.substring(0, 200) : trimmed;
  if (text.isEmpty) return (progress: progress, id: null, added: false);
  final id = customCardId(code, text);
  final saved = _map(progress['customCards']);
  if (saved.containsKey(id)) return (progress: progress, id: id, added: false);
  final meaning = (g ?? '').toString();
  return (
    id: id,
    added: true,
    progress: {
      ...progress,
      'customCards': {
        ...saved,
        id: {'t': text, 'g': meaning.length > 300 ? meaning.substring(0, 300) : meaning, 'source': 'sparky', 'created': now},
      },
      'cards': {..._map(progress['cards']), id: schedule(newCard, Rating.again, now).toJson()},
    },
  );
}

/// Counts of cards by maturity, and reviews due on each of the next [days]
/// days, counted from midnight of [now]'s day in its own time zone.
({Map<String, int> counts, List<int> forecast}) deckStats(Json progress, DateTime now, [int days = 7]) {
  final counts = {'new': 0, 'learning': 0, 'young': 0, 'mature': 0};
  final forecast = List<int>.filled(days, 0);
  final start = (now.isUtc ? DateTime.utc(now.year, now.month, now.day) : DateTime(now.year, now.month, now.day)).millisecondsSinceEpoch;
  for (final v in _map(progress['cards']).values) {
    final c = _card(v)!;
    counts[maturity(c)] = counts[maturity(c)]! + 1;
    if (c.state == 'new') continue;
    final d = math.max(0, ((c.due - start) / day).floor());
    if (d < days) forecast[d] += 1;
  }
  return (counts: counts, forecast: forecast);
}

/// Tiles for building a sentence: the answer tokens plus a few decoys,
/// each with its place in that list (`i`).
List<({String text, int i})> buildTiles(List<String> tokens, List<String> decoyPool, double Function() rand, [int decoys = 2]) {
  final set = tokens.toSet();
  final extra = shuffle(decoyPool.where((t) => !set.contains(t)), rand).take(decoys);
  return shuffle([for (final (i, text) in [...tokens, ...extra].indexed) (text: text, i: i)], rand);
}

// ---------- Rules the web app keeps in main.js ----------

/// Practising a finished lesson again: every sentence once, as a review, in
/// random order. Changes review dates like any review.
Session lessonPractice(LessonRef lesson, Json progress, String code, Caps caps, double Function() rand) {
  final cards = _map(progress['cards']);
  final ids = shuffle(lesson.cards, rand);
  return Session(
    mode: 'practice',
    code: code,
    items: [for (final id in ids) SessionItem(type: reviewType(_card(cards[id]), caps, rand), id: id, review: true)],
    newIds: const [],
    reviewIds: ids,
    caps: caps,
  );
}

/// The exercise really shown for [item]: listening needs a voice, and
/// building needs at least two words. The item remembers it, so the right
/// skill is recorded.
String shownType(SessionItem item, CardRef card, Caps caps, WordCutter words) {
  if (item.type == 'listen' && !caps.tts) item.type = 'meaning';
  if (item.type == 'build' && words.of(card.t).length < 2) item.type = 'recall';
  return item.type;
}

/// Tiles for the build exercise: decoys come from other sentences of the same unit.
List<({String text, int i})> sentenceTiles(CardRef card, Iterable<CardRef> pool, WordCutter words, double Function() rand) {
  final tokens = words.of(card.t);
  final decoyPool = <String>{
    for (final c in pool)
      if (c.unitId == card.unitId && c.id != card.id) ...words.of(c.t),
  }.toList();
  return buildTiles(tokens, decoyPool, rand, tokens.length > 6 ? 1 : 2);
}
