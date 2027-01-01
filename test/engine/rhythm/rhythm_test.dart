// Spec 5.4: a forgiving weekly rhythm. A day counts after one answer; the
// week starts on the locale's first day; days use each answer's own local
// date. Counts: days this week of the target, weeks on rhythm (current and
// best run, each week judged by the target in force that week), days
// practised in the last 66. Nothing is ever "lost".
import 'package:flutter_test/flutter_test.dart';
import 'package:spark_lingo/engine/review/review.dart';
import 'package:spark_lingo/engine/rhythm/rhythm.dart';
import 'package:spark_lingo/engine/time/local_date.dart';

const monday = DateTime.monday;
const sunday = DateTime.sunday;

var _n = 0;

/// One answer at 10:00 UTC on [d] (UTC+1 unless [offset] says otherwise).
ReviewLog answerOn(LocalDate d, {int hour = 10, int offset = 60, AnswerFormat format = AnswerFormat.tiles}) =>
    ReviewLog.answered(
      id: 'l${_n++}',
      courseId: 'es-en',
      itemId: 'i',
      at: DateTime.utc(d.year, d.month, d.day, hour),
      utcOffsetMinutes: offset,
      format: format,
      firstTryCorrect: true,
      retried: false,
      hintUsed: false,
      revealed: false,
      responseTimeMs: 1000,
    );

TargetChange target(int days, LocalDate on, {String? id}) => TargetChange(
  id: id ?? 't${_n++}',
  weeklyTarget: days,
  at: DateTime.utc(on.year, on.month, on.day, 9),
  utcOffsetMinutes: 60,
);

/// Practice on the given days of the week starting [weekStart] (0 = first day).
List<ReviewLog> week(LocalDate weekStart, List<int> days) => [for (final d in days) answerOn(weekStart.addDays(d))];

// Monday 2026-11-02 … Sunday 2026-12-13. "Today" is Sunday 13 Dec, 12:00 UTC.
const w1 = LocalDate(2026, 11, 2);
const w2 = LocalDate(2026, 11, 9);
const w3 = LocalDate(2026, 11, 16);
const w4 = LocalDate(2026, 11, 23);
const w5 = LocalDate(2026, 11, 30);
const w6 = LocalDate(2026, 12, 7);
final now = DateTime.utc(2026, 12, 13, 12);

Rhythm rhythmOf(
  List<ReviewLog> logs, {
  List<TargetChange>? targets,
  DateTime? at,
  int first = monday,
  int offset = 60,
}) => weeklyRhythm(
  logs: logs,
  targets: targets ?? [target(3, w1)],
  now: at ?? now,
  utcOffsetMinutes: offset,
  firstDayOfWeek: first,
);

void main() {
  group('the week', () {
    test('starts on the locale\'s first day', () {
      const thu = LocalDate(2026, 12, 10);
      expect(weekStart(thu, monday), const LocalDate(2026, 12, 7));
      expect(weekStart(thu, sunday), const LocalDate(2026, 12, 6));
      expect(weekStart(thu, DateTime.saturday), const LocalDate(2026, 12, 5));
      expect(weekStart(const LocalDate(2026, 12, 7), monday), const LocalDate(2026, 12, 7));
      expect(() => weekStart(thu, 0), throwsArgumentError);
      expect(() => weekStart(thu, 8), throwsArgumentError);
    });

    test('a day counts after one answer of any kind; several answers are one day', () {
      final r = rhythmOf([
        answerOn(w6, format: AnswerFormat.multipleChoice),
        answerOn(w6.addDays(2)),
        answerOn(w6.addDays(2), hour: 11),
      ]);
      expect(r.daysThisWeek, 2);
      expect(r.weekStart, w6);
    });

    test('each answer\'s own offset decides its day', () {
      // 23:30 UTC on Sunday 6 Dec is 00:30 on Monday 7 Dec at UTC+1: this week.
      final late = ReviewLog.answered(
        id: 'late',
        courseId: 'es-en',
        itemId: 'i',
        at: DateTime.utc(2026, 12, 6, 23, 30),
        utcOffsetMinutes: 60,
        format: AnswerFormat.tiles,
        firstTryCorrect: true,
        retried: false,
        hintUsed: false,
        revealed: false,
        responseTimeMs: 1,
      );
      expect(rhythmOf([late]).daysThisWeek, 1);
      expect(practiceDays([late]), {const LocalDate(2026, 12, 7)});
    });

    test('with a Sunday-first locale, today (Sunday) starts a new week', () {
      final r = rhythmOf(week(w6, [0, 1, 2]), first: sunday);
      expect(r.weekStart, const LocalDate(2026, 12, 13));
      expect(r.daysThisWeek, 0);
    });
  });

  group('target', () {
    test('defaults to 4 before any target is set; a set target is 3 to 7', () {
      expect(rhythmOf([], targets: []).target, 4);
      expect(defaultWeeklyTarget, 4);
      expect(() => target(2, w1), throwsArgumentError);
      expect(() => target(8, w1), throwsArgumentError);
    });

    test('a target change is UTC, whole milliseconds, with a sane offset', () {
      expect(
        () => TargetChange(id: 'x', weeklyTarget: 4, at: DateTime(2026), utcOffsetMinutes: 0),
        throwsArgumentError,
      );
      expect(
        () => TargetChange(id: 'x', weeklyTarget: 4, at: DateTime.utc(2026), utcOffsetMinutes: 900),
        throwsArgumentError,
      );
      expect(
        () => TargetChange(id: '', weeklyTarget: 4, at: DateTime.utc(2026), utcOffsetMinutes: 0),
        throwsArgumentError,
      );
    });

    test('this week uses the latest target', () {
      final r = rhythmOf([], targets: [target(3, w1), target(6, w6.addDays(1))]);
      expect(r.target, 6);
    });
  });

  group('weeks on rhythm', () {
    test('this week uses the newest target, even one dated ahead by a wrong clock', () {
      final ahead = [target(4, w1), target(6, const LocalDate(2027, 2, 1)), target(3, const LocalDate(2027, 2, 2))];
      final logs = week(w6, [0, 1, 2]);
      final thisWeek = rhythmOf(logs, targets: ahead);
      expect((thisWeek.target, thisWeek.currentRun), (3, 1));
      // Known problem (docs/STATUS.md): once that week is over, it is judged
      // by the last target dated before its end.
      final nextWeek = rhythmOf(logs, targets: ahead, at: now.add(const Duration(days: 7)));
      expect((nextWeek.target, nextWeek.currentRun), (3, 0));
    });

    test('runs count weeks that met the target in force that week', () {
      final logs = [
        ...week(w1, [0, 2, 4]), // met (3)
        ...week(w2, [0, 1, 2]), // met
        ...week(w3, [0]), // missed
        ...week(w4, [0, 1, 2, 3]), // met
        ...week(w5, [1, 3, 5]), // met
        ...week(w6, [0, 1, 6]), // this week: met
      ];
      final r = rhythmOf(logs);
      expect(r.currentRun, 3);
      expect(r.bestRun, 3);
    });

    test('this week not yet met does not break the run: a missed week is neutral until it ends', () {
      final logs = [
        ...week(w4, [0, 1, 2]),
        ...week(w5, [0, 1, 2]),
        ...week(w6, [0]),
      ];
      final r = rhythmOf(logs);
      expect(r.daysThisWeek, 1);
      expect(r.currentRun, 2);
    });

    test('a past missed week ends the current run, and the best run is kept', () {
      final logs = [
        ...week(w1, [0, 1, 2]),
        ...week(w2, [0, 1, 2]),
        ...week(w3, [0, 1, 2]),
        ...week(w5, [0, 1, 2]),
      ];
      final r = rhythmOf(logs);
      expect(r.currentRun, 1); // w5; w4 had no practice
      expect(r.bestRun, 3);
    });

    test('each week is judged by the target in force that week, not today\'s', () {
      // Target 3 in November, raised to 5 on 30 Nov.
      final targets = [target(3, w1), target(5, w5)];
      final logs = [
        ...week(w3, [0, 1, 2]),
        ...week(w4, [0, 1, 2]),
        ...week(w5, [0, 1, 2, 3, 4]),
      ];
      final r = rhythmOf(logs, targets: targets);
      expect(r.target, 5);
      expect(r.currentRun, 3);
    });

    test('a change during a week applies to that whole week (the target in force when it ends)', () {
      // Raised from 3 to 5 on Wednesday of w5; w5 had 3 days, so it did not meet 5.
      final targets = [target(3, w1), target(5, w5.addDays(2))];
      final logs = [
        ...week(w4, [0, 1, 2]),
        ...week(w5, [0, 1, 2]),
      ];
      expect(rhythmOf(logs, targets: targets).currentRun, 0);
      expect(rhythmOf(logs, targets: targets).bestRun, 1);
    });

    test('weeks before the first target use the first target set', () {
      final logs = [
        ...week(w4, [0, 1, 2]),
        ...week(w5, [0, 1, 2]),
      ];
      expect(rhythmOf(logs, targets: [target(3, w5.addDays(3))]).currentRun, 2);
    });

    test('target changes merge by union and in any order', () {
      final a = target(3, w1, id: 'a');
      final b = target(5, w5, id: 'b');
      final logs = [
        ...week(w4, [0, 1, 2]),
        ...week(w5, [0, 1, 2, 3, 4]),
      ];
      final r1 = rhythmOf(logs, targets: [a, b]);
      final r2 = rhythmOf(logs, targets: [b, a, b]);
      expect((r2.target, r2.currentRun, r2.bestRun), (r1.target, r1.currentRun, r1.bestRun));
    });

    test('no practice at all: every count is zero', () {
      final r = rhythmOf([]);
      expect((r.daysThisWeek, r.currentRun, r.bestRun, r.daysInLast66), (0, 0, 0, 0));
    });
  });

  test('days practised in the last 66 include today and the 65 days before', () {
    const today = LocalDate(2026, 12, 13);
    final logs = [
      answerOn(today),
      answerOn(today.addDays(-65)),
      answerOn(today.addDays(-66)), // outside
      answerOn(today.addDays(-3)),
      answerOn(today.addDays(-3), hour: 15),
    ];
    expect(rhythmOf(logs).daysInLast66, 3);
  });

  group('reminder (one a day, only while the week\'s target is not met)', () {
    test('due when today has no practice and the target is not met', () {
      expect(rhythmOf(week(w6, [0])).remindToday, isTrue);
    });
    test('not after practising today', () {
      expect(rhythmOf(week(w6, [6])).remindToday, isFalse);
    });
    test('not once the week\'s target is met', () {
      expect(rhythmOf(week(w6, [0, 1, 2])).remindToday, isFalse);
    });
  });

  test('an answer dated after today (clock ahead, or a flight west) is left out until its date comes', () {
    // Answered on Monday 14 Dec at UTC+9; the learner is now at UTC-8, where it is still Sunday 13 Dec.
    final east = ReviewLog.answered(
      id: 'east',
      courseId: 'es-en',
      itemId: 'i',
      at: DateTime.utc(2026, 12, 13, 16),
      utcOffsetMinutes: 540,
      format: AnswerFormat.tiles,
      firstTryCorrect: true,
      retried: false,
      hintUsed: false,
      revealed: false,
      responseTimeMs: 1,
    );
    final r = rhythmOf([east], at: DateTime.utc(2026, 12, 13, 18), offset: -480);
    expect((r.daysThisWeek, r.daysInLast66, r.practisedToday, r.currentRun), (0, 0, false, 0));
    final next = rhythmOf([east], at: DateTime.utc(2026, 12, 14, 18), offset: -480);
    expect((next.daysThisWeek, next.daysInLast66, next.practisedToday), (1, 1, true));
  });

  test('answers from different offsets in one week each count on their own local date', () {
    final logs = [
      answerOn(w6, offset: -300), // Monday 05:00 at UTC-5
      answerOn(w6.addDays(1), hour: 2, offset: -300), // Mon 21:00 at UTC-5: still Monday
      answerOn(w6.addDays(2), offset: 330), // Wednesday at UTC+5:30
    ];
    expect(rhythmOf(logs).daysThisWeek, 2);
  });

  test('now must be UTC', () {
    expect(() => rhythmOf([], at: DateTime(2026, 12, 13)), throwsArgumentError);
  });
}
