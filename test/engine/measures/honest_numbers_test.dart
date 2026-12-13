// Spec 5.1, 5.2, 5.5 and 5.7: each measure has a numerator, a denominator, a
// window and a minimum sample, and stays hidden until the sample exists.
// Multiple choice and skipped speaking answers never count.
import 'package:flutter_test/flutter_test.dart';
import 'package:spark_lingo/engine/measures/measures.dart';
import 'package:spark_lingo/engine/review/review.dart';

final now = DateTime.utc(2026, 12, 13, 12); // 13:00 at UTC+1
var _n = 0;

ReviewLog log(
  String item,
  DateTime at, {
  AnswerFormat format = AnswerFormat.typing,
  bool ok = true,
  bool retried = false,
  bool hint = false,
  bool revealed = false,
  bool skipped = false,
  String course = 'es-en',
}) => ReviewLog.answered(
  id: 'l${(_n++).toString().padLeft(4, '0')}',
  courseId: course,
  itemId: item,
  at: at,
  utcOffsetMinutes: 60,
  format: format,
  firstTryCorrect: ok,
  retried: retried,
  hintUsed: hint,
  revealed: revealed,
  responseTimeMs: 1500,
  skipped: skipped,
);

DateTime daysAgo(int d, {int hour = 10}) => DateTime.utc(2026, 12, 13 - d, hour);

void main() {
  group('Ratio and Count', () {
    test('a ratio is hidden until its sample exists', () {
      expect(const Ratio(3, 9, minSample: 10).shown, isFalse);
      expect(const Ratio(3, 10, minSample: 10).shown, isTrue);
      expect(const Count(9, minSample: 10).shown, isFalse);
      expect(const Count(10, minSample: 10).shown, isTrue);
    });
  });

  group('recall accuracy, last 7 days (5.1)', () {
    test('first try, no hint, no reveal ÷ graded productive attempts, per format', () {
      final logs = [
        for (var i = 0; i < 15; i++) log('a$i', daysAgo(1)), // typing, right
        for (var i = 0; i < 5; i++) log('b$i', daysAgo(2), ok: false, retried: true), // typing, Hard
        log('c', daysAgo(0), ok: true, hint: true), // right after a hint: not first try
        log('d', daysAgo(0), format: AnswerFormat.tiles),
        log('e', daysAgo(0), format: AnswerFormat.multipleChoice), // never counts
        log('f', daysAgo(0), format: AnswerFormat.speaking, ok: false, skipped: true), // never counts
      ];
      final acc = recallAccuracy(logs, now: now, utcOffsetMinutes: 60);
      expect((acc[AnswerFormat.typing]!.numerator, acc[AnswerFormat.typing]!.denominator), (15, 21));
      expect(acc[AnswerFormat.typing]!.shown, isTrue);
      expect((acc[AnswerFormat.tiles]!.numerator, acc[AnswerFormat.tiles]!.denominator), (1, 1));
      expect(acc[AnswerFormat.tiles]!.shown, isFalse, reason: 'shown after 20 attempts');
      expect(acc[AnswerFormat.speaking]!.denominator, 0);
      expect(acc.containsKey(AnswerFormat.multipleChoice), isFalse);
    });

    test('the window is today and the 6 local days before', () {
      final logs = [log('in', daysAgo(6)), log('out', daysAgo(7))];
      expect(recallAccuracy(logs, now: now, utcOffsetMinutes: 60)[AnswerFormat.typing]!.denominator, 1);
    });

    test('a course filter keeps one course only', () {
      final logs = [log('x', daysAgo(1)), log('y', daysAgo(1), course: 'fr-en')];
      expect(
        recallAccuracy(logs, now: now, utcOffsetMinutes: 60, courseId: 'fr-en')[AnswerFormat.typing]!.denominator,
        1,
      );
    });
  });

  group('sentences you can produce (5.1)', () {
    test('right first try, no hint, productive, more than a day after first exposure, no Again since', () {
      final t0 = daysAgo(20);
      final logs = [
        // s1: exposed, then right on day 3: counts.
        log('s1', t0, format: AnswerFormat.multipleChoice),
        log('s1', t0.add(const Duration(minutes: 2)), format: AnswerFormat.tiles),
        log('s1', t0.add(const Duration(days: 3))),
        // s2: right only within the first day: does not count.
        log('s2', t0, format: AnswerFormat.multipleChoice),
        log('s2', t0.add(const Duration(hours: 23))),
        // s3: counted on day 3, then an Again on day 9: no longer counts.
        log('s3', t0, format: AnswerFormat.multipleChoice),
        log('s3', t0.add(const Duration(days: 3))),
        log('s3', t0.add(const Duration(days: 9)), ok: false, revealed: true),
        // s4: an Again, then right first try later: counts again.
        log('s4', t0, format: AnswerFormat.multipleChoice),
        log('s4', t0.add(const Duration(days: 2)), ok: false, revealed: true),
        log('s4', t0.add(const Duration(days: 6)), format: AnswerFormat.speaking),
        // s5: right after the located retry (Hard) more than a day later: not first try.
        log('s5', t0, format: AnswerFormat.multipleChoice),
        log('s5', t0.add(const Duration(days: 4)), ok: false, retried: true),
        // s6: right first try but with a hint: does not count.
        log('s6', t0, format: AnswerFormat.multipleChoice),
        log('s6', t0.add(const Duration(days: 4)), hint: true),
        // s7: counted, then a skipped speaking answer and a Hard: still counts.
        log('s7', t0, format: AnswerFormat.multipleChoice),
        log('s7', t0.add(const Duration(days: 2))),
        log('s7', t0.add(const Duration(days: 5)), format: AnswerFormat.speaking, ok: false, skipped: true),
        log('s7', t0.add(const Duration(days: 8)), ok: false, retried: true),
      ];
      final c = sentencesYouCanProduce(logs);
      expect(c.count, 3); // s1, s4, s7
      expect(c.shown, isFalse, reason: 'shown after 10');
    });

    test('exactly 24 hours after first exposure is not "more than a day"', () {
      final t0 = daysAgo(5);
      final logs = [log('s', t0, format: AnswerFormat.multipleChoice), log('s', t0.add(const Duration(days: 1)))];
      expect(sentencesYouCanProduce(logs).count, 0);
    });

    test('logs in any order give the same count', () {
      final t0 = daysAgo(10);
      final logs = [
        log('s', t0, format: AnswerFormat.multipleChoice),
        log('s', t0.add(const Duration(days: 2))),
        log('s', t0.add(const Duration(days: 4)), ok: false, revealed: true),
      ];
      expect(sentencesYouCanProduce(logs.reversed).count, 0);
      expect(sentencesYouCanProduce(logs).count, 0);
    });
  });

  group('fixed on retry, last 30 days (5.2)', () {
    test('retries right ÷ first attempts wrong; shown after 10 errors', () {
      final logs = [
        for (var i = 0; i < 6; i++) log('h$i', daysAgo(3), ok: false, retried: true), // fixed
        for (var i = 0; i < 3; i++) log('r$i', daysAgo(3), ok: false, retried: true, revealed: true), // missed again
        log('k', daysAgo(2), ok: false, retried: true, hint: true), // hint before the retry: not fixed
        log('w', daysAgo(1), ok: false), // left before the retry
        log('g', daysAgo(1)), // right first try: not an error
        log('old', daysAgo(30), ok: false, retried: true), // outside the window
        log('sk', daysAgo(1), format: AnswerFormat.speaking, ok: false, skipped: true), // never counts
      ];
      final r = fixedOnRetry(logs, now: now, utcOffsetMinutes: 60);
      expect((r.numerator, r.denominator), (6, 11));
      expect(r.shown, isTrue);
    });
  });

  group('can-do matches (5.5)', () {
    var id = 0;
    CanDoResult cd(String unit, SelfRating rating, int correct, int total, {int day = 1, String course = 'es-en'}) =>
        CanDoResult(
          id: 'c${id++}',
          courseId: course,
          unitId: unit,
          selfRating: rating,
          taskCorrect: correct,
          taskTotal: total,
          at: daysAgo(day),
          utcOffsetMinutes: 60,
        );

    test('yes with at least 4 of 5, or not yet with fewer, out of units checked; shown after 5', () {
      final results = [
        cd('u1', SelfRating.yes, 4, 5), // match
        cd('u2', SelfRating.yes, 3, 5), // no
        cd('u3', SelfRating.notYet, 2, 5), // match
        cd('u4', SelfRating.notYet, 5, 5), // no
        cd('u5', SelfRating.yes, 3, 3), // match: 3 of 3 is at least four fifths
        cd('u6', SelfRating.yes, 3, 4), // no: 3 of 4 is below four fifths
      ];
      final r = canDoMatches(results);
      expect((r.numerator, r.denominator), (3, 6));
      expect(r.shown, isTrue);
    });

    test('a unit checked twice counts once, by its first check: the only one on unseen sentences', () {
      final results = [cd('u1', SelfRating.yes, 5, 5, day: 1), cd('u1', SelfRating.yes, 2, 5, day: 5)];
      final r = canDoMatches(results);
      expect((r.numerator, r.denominator), (0, 1)); // first check: yes with 2 of 5
      expect(r.shown, isFalse);
    });

    test('a result is 3–5 task sentences, correct within the total', () {
      expect(() => cd('u', SelfRating.yes, 3, 2), throwsArgumentError);
      expect(() => cd('u', SelfRating.yes, 6, 6), throwsArgumentError);
      expect(() => cd('u', SelfRating.yes, -1, 5), throwsArgumentError);
    });
  });

  group('heard correctly, per sound contrast (5.7)', () {
    var id = 0;
    DrillResult drill(String contrast, String played, String chosen) => DrillResult(
      id: 'd${id++}',
      courseId: 'es-en',
      contrast: contrast,
      itemPlayed: played,
      itemChosen: chosen,
      at: daysAgo(1),
      utcOffsetMinutes: 60,
    );

    test('X of N per contrast, shown when N ≥ 10', () {
      final results = [
        for (var i = 0; i < 7; i++) drill('r/rr', 'pero', 'pero'),
        for (var i = 0; i < 3; i++) drill('r/rr', 'perro', 'pero'),
        drill('b/v', 'vaca', 'vaca'),
      ];
      final h = heardCorrectly(results);
      expect((h['r/rr']!.numerator, h['r/rr']!.denominator, h['r/rr']!.shown), (7, 10, true));
      expect((h['b/v']!.numerator, h['b/v']!.denominator, h['b/v']!.shown), (1, 1, false));
    });

    test('correct is whether the chosen item is the one played', () {
      expect(drill('x', 'a', 'a').correct, isTrue);
      expect(drill('x', 'a', 'b').correct, isFalse);
    });
  });
}
