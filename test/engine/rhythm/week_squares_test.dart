// Today's sowing calendar (spec 8, 10): this week's days as filled squares
// (practised), outlined squares (days still needed for the target, earliest
// first, today included) and dashed squares (rest days). Built from the same
// counts as the rhythm, so the squares never disagree with "X of target".
import 'package:flutter_test/flutter_test.dart';
import 'package:spark_lingo/engine/rhythm/rhythm.dart';
import 'package:spark_lingo/engine/time/local_date.dart';

import 'rhythm_test.dart' show answerOn, target;

// Monday 7 – Sunday 13 December 2026.
const mon = LocalDate(2026, 12, 7);

List<DayMark> marks(
  List<int> practisedDays, {
  required int todayIndex,
  int weeklyTarget = 4,
  int first = DateTime.monday,
  LocalDate? start,
}) {
  final s = start ?? mon;
  final today = s.addDays(todayIndex);
  final logs = [for (final d in practisedDays) answerOn(s.addDays(d))];
  final now = DateTime.utc(today.year, today.month, today.day, 12);
  final rhythm = weeklyRhythm(
    logs: logs,
    targets: [target(weeklyTarget, s.addDays(-30))],
    now: now,
    utcOffsetMinutes: 60,
    firstDayOfWeek: first,
  );
  final squares = weekSquares(
    rhythm: rhythm,
    logs: logs,
    now: now,
    utcOffsetMinutes: 60,
  );
  expect(
    [for (final q in squares) q.date],
    [for (var i = 0; i < 7; i++) rhythm.weekStart.addDays(i)],
  );
  return [for (final q in squares) q.mark];
}

const p = DayMark.practised, t = DayMark.target, r = DayMark.rest;

void main() {
  test(
    'two practised, two still needed from today, the rest are rest days',
    () {
      expect(marks([0, 1], todayIndex: 2), [p, p, t, t, r, r, r]);
    },
  );

  test('a past day without practice is a rest day, never a miss', () {
    expect(marks([1], todayIndex: 3), [r, p, r, t, t, t, r]);
  });

  test('today, once practised, is filled and the next days carry the rest of the target', () {
    expect(marks([0, 3], todayIndex: 3), [p, r, r, p, t, t, r]);
  });

  test('target met: every day left is a rest day; extra practice still fills its day', () {
    expect(marks([0, 1, 2, 3], todayIndex: 4), [p, p, p, p, r, r, r]);
    expect(marks([0, 1, 2, 3, 4], todayIndex: 4), [p, p, p, p, p, r, r]);
  });

  test(
    'more days needed than are left: every day left is outlined, none invented',
    () {
      expect(marks([], todayIndex: 5, weeklyTarget: 4), [r, r, r, r, r, t, t]);
    },
  );

  test('a Sunday-first locale starts the row on Sunday', () {
    // Sunday 6 – Saturday 12 December; today Tuesday 8.
    expect(
      marks(
        [0],
        todayIndex: 2,
        first: DateTime.sunday,
        start: const LocalDate(2026, 12, 6),
      ),
      [p, r, t, t, t, r, r],
    );
  });

  test('an answer dated after today is not drawn until its day comes', () {
    expect(marks([0, 5], todayIndex: 2, weeklyTarget: 3), [
      p,
      r,
      t,
      t,
      r,
      r,
      r,
    ]);
  });
}
