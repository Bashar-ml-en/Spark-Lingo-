import '../fsrs/rating.dart';
import '../review/review_log.dart';
import '../time/local_date.dart';
import 'records.dart';

/// A measure: numerator over denominator, hidden until [minSample] of the
/// denominator exists (spec 5). Screens show it only when [shown].
class Ratio {
  const Ratio(this.numerator, this.denominator, {required this.minSample});

  final int numerator;
  final int denominator;
  final int minSample;

  bool get shown => denominator >= minSample && denominator > 0;

  @override
  bool operator ==(Object other) =>
      other is Ratio &&
      other.numerator == numerator &&
      other.denominator == denominator &&
      other.minSample == minSample;

  @override
  int get hashCode => Object.hash(numerator, denominator, minSample);

  @override
  String toString() => 'Ratio($numerator of $denominator${shown ? '' : ', hidden'})';
}

/// A count shown only once [minSample] is reached.
class Count {
  const Count(this.count, {required this.minSample});

  final int count;
  final int minSample;

  bool get shown => count >= minSample;

  @override
  String toString() => 'Count($count${shown ? '' : ', hidden'})';
}

/// Minimum samples and windows (5.1, 5.2, 5.5, 5.7).
const int minAttemptsForRecallAccuracy = 20;
const int windowDaysForRecallAccuracy = 7;
const int producibleMinSentences = 10;
const int fixedOnRetryMinErrors = 10;
const int fixedOnRetryWindowDays = 30;
const int canDoMatchesMinUnits = 5;
const int heardCorrectlyMinAnswers = 10;

/// Graded productive answers: multiple choice and skipped speaking excluded.
bool _graded(ReviewLog l) => l.grade != null;

bool _cleanFirstTry(ReviewLog l) => l.firstTryCorrect && !l.hintUsed && !l.revealed;

/// Logs on today's local date or the [days] − 1 local dates before it, each
/// log on the date of its own offset.
Iterable<ReviewLog> _window(
  Iterable<ReviewLog> logs, {
  required DateTime now,
  required int utcOffsetMinutes,
  required int days,
  String? courseId,
}) {
  if (!now.isUtc) throw ArgumentError.value(now, 'now', 'must be UTC');
  final today = LocalDate.of(now, utcOffsetMinutes);
  final from = today.addDays(-(days - 1));
  return _unique(logs).where((l) {
    if (courseId != null && l.courseId != courseId) return false;
    final d = LocalDate.of(l.at, l.utcOffsetMinutes);
    return d.compareTo(from) >= 0 && d.compareTo(today) <= 0;
  });
}

/// Union by id (spec 6). Two different records under one id should never
/// exist; if they do, the one whose canonical form sorts first wins on every
/// device, whatever the input order.
Map<String, T> unionById<T>(Iterable<T> records, String Function(T) id, String Function(T) canonical) {
  final byId = <String, T>{};
  for (final r in records) {
    final kept = byId[id(r)];
    if (kept == null || canonical(r).compareTo(canonical(kept)) < 0) byId[id(r)] = r;
  }
  return byId;
}

Iterable<ReviewLog> _unique(Iterable<ReviewLog> logs) => unionById(logs, (l) => l.id, (l) => l.canonical).values;

/// *Recall accuracy, last 7 days* per productive format (5.1): answers right
/// on the first try without a hint or the reveal ÷ all graded answers.
Map<AnswerFormat, Ratio> recallAccuracy(
  Iterable<ReviewLog> logs, {
  required DateTime now,
  required int utcOffsetMinutes,
  String? courseId,
}) {
  final inWindow = _window(
    logs,
    now: now,
    utcOffsetMinutes: utcOffsetMinutes,
    days: windowDaysForRecallAccuracy,
    courseId: courseId,
  ).where(_graded).toList();
  return {
    for (final f in AnswerFormat.values.where((f) => f.isProductive))
      f: Ratio(
        inWindow.where((l) => l.format == f && _cleanFirstTry(l)).length,
        inWindow.where((l) => l.format == f).length,
        minSample: minAttemptsForRecallAccuracy,
      ),
  };
}

/// *Sentences you can produce*, all time (5.1): cards answered right on the
/// first try, without a hint, in a productive format, more than a day after
/// first exposure, with no Again since.
Count sentencesYouCanProduce(Iterable<ReviewLog> logs, {String? courseId}) {
  final sorted = _unique(logs).where((l) => courseId == null || l.courseId == courseId).toList()
    ..sort((a, b) {
      final byTime = a.at.compareTo(b.at);
      return byTime != 0 ? byTime : a.id.compareTo(b.id);
    });
  final firstExposure = <CardKey, DateTime>{};
  final producible = <CardKey, bool>{};
  for (final l in sorted) {
    final key = l.cardKey;
    final first = firstExposure.putIfAbsent(key, () => l.at);
    if (l.grade == null) continue;
    if (l.grade == Rating.again) {
      producible[key] = false; // Again
    } else if (_cleanFirstTry(l) && l.at.difference(first) > const Duration(days: 1)) {
      producible[key] = true;
    }
  }
  return Count(producible.values.where((p) => p).length, minSample: producibleMinSentences);
}

/// *Fixed on retry, last 30 days* (5.2): retries right ÷ first attempts wrong.
Ratio fixedOnRetry(Iterable<ReviewLog> logs, {required DateTime now, required int utcOffsetMinutes, String? courseId}) {
  final errors = _window(
    logs,
    now: now,
    utcOffsetMinutes: utcOffsetMinutes,
    days: fixedOnRetryWindowDays,
    courseId: courseId,
  ).where((l) => _graded(l) && !l.firstTryCorrect).toList();
  return Ratio(errors.where((l) => l.fixedOnRetry).length, errors.length, minSample: fixedOnRetryMinErrors);
}

/// *Matches*, all time (5.5): units where "yes" came with at least four
/// fifths of the task right, or "not yet" with less, out of units checked.
/// A unit checked more than once counts by its first check only, the one
/// taken on truly unseen sentences (owner, 2026-12-13).
Ratio canDoMatches(Iterable<CanDoResult> results, {String? courseId}) {
  final first = <(String, String), CanDoResult>{};
  for (final r in unionById(results, (r) => r.id, (r) => r.canonical).values) {
    if (courseId != null && r.courseId != courseId) continue;
    final key = (r.courseId, r.unitId);
    final kept = first[key];
    if (kept == null || r.at.isBefore(kept.at) || (r.at == kept.at && r.id.compareTo(kept.id) < 0)) first[key] = r;
  }
  final matches = first.values.where((r) {
    final strong = r.taskCorrect * 5 >= r.taskTotal * 4;
    return r.selfRating == SelfRating.yes ? strong : !strong;
  }).length;
  return Ratio(matches, first.length, minSample: canDoMatchesMinUnits);
}

/// *Heard correctly X of N* per sound contrast, all time (5.7).
Map<String, Ratio> heardCorrectly(Iterable<DrillResult> results, {String? courseId}) {
  final byId = unionById(
    results.where((r) => courseId == null || r.courseId == courseId),
    (r) => r.id,
    (r) => r.canonical,
  );
  final right = <String, int>{};
  final all = <String, int>{};
  for (final r in byId.values) {
    all[r.contrast] = (all[r.contrast] ?? 0) + 1;
    if (r.correct) right[r.contrast] = (right[r.contrast] ?? 0) + 1;
  }
  return {for (final c in all.keys) c: Ratio(right[c] ?? 0, all[c]!, minSample: heardCorrectlyMinAnswers)};
}
