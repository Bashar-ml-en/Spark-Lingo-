// A Today with fixed numbers, for screen and app tests.
import 'package:spark_lingo/app/providers.dart';

/// Monday 7 – Sunday 13 December 2026; today is Wednesday 9.
TodayView fakeToday({
  int days = 2,
  int target = 4,
  int dueNow = 6,
  int dueSoon = 14,
  int newLeft = 10,
  bool lessonReady = true,
  ({String goal, int started, int size})? unit = (goal: 'Names and greetings', started: 5, size: 25),
  List<DayMark>? marks,
  DateTime? nextReviewAt,
}) {
  const p = DayMark.practised, t = DayMark.target, r = DayMark.rest;
  final m = marks ?? [p, p, t, t, r, r, r];
  return TodayView(
    courseId: 'tr-en',
    targetLanguage: 'tr',
    today: DateTime(2026, 12, 9),
    week: [for (var i = 0; i < 7; i++) (date: DateTime(2026, 12, 7 + i), mark: m[i])],
    daysThisWeek: days,
    weeklyTarget: target,
    dueNow: dueNow,
    dueNextThreeDays: dueSoon,
    unit: unit,
    newLeftToday: newLeft,
    lessonReady: lessonReady,
    nextReviewAt: nextReviewAt,
  );
}
