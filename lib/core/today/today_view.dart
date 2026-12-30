// What Today shows (spec 8): only numbers earned from the learner's own
// answers, each with its own field so a screen can never add another.
import '../../engine/rhythm/rhythm.dart' show DayMark;

export '../../engine/rhythm/rhythm.dart' show DayMark;

/// One day of the sowing calendar.
typedef DaySquare = ({DateTime date, DayMark mark});

class TodayView {
  const TodayView({
    required this.courseId,
    required this.targetLanguage,
    required this.today,
    required this.week,
    required this.daysThisWeek,
    required this.weeklyTarget,
    required this.dueNow,
    required this.dueNextThreeDays,
    required this.unit,
    required this.newLeftToday,
    required this.lessonReady,
    this.nextReviewAt,
    this.reduceMotion = false,
  });

  final String courseId;

  /// The language being learned (ISO 639-1), for the band.
  final String targetLanguage;

  /// The learner's local date (midnight, local), for the band.
  final DateTime today;

  /// This week's seven days, from the locale's first day.
  final List<DaySquare> week;

  /// "Days practised this week: [daysThisWeek] of [weeklyTarget]".
  final int daysThisWeek;
  final int weeklyTarget;

  /// Reviews due now, and those falling due in the next 3 days.
  final int dueNow;
  final int dueNextThreeDays;

  /// When the next review not yet due falls due, so Today can refresh then;
  /// never shown. Null when no card is waiting.
  final DateTime? nextReviewAt;

  /// The unit of the next new sentence: its goal and "started X of Y";
  /// null once the whole course is started.
  final ({String goal, int started, int size})? unit;

  final int newLeftToday;
  final bool lessonReady;

  /// The learner's own Reduce motion setting; the device's is read by the
  /// screen.
  final bool reduceMotion;
}
