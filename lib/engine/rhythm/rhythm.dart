import '../model/text_limits.dart';
import '../model/union.dart';
import '../review/review_log.dart';
import '../time/local_date.dart';

/// The weekly target: default and range (5.4, 13.2).
const int defaultWeeklyTarget = 4;
const int minWeeklyTarget = 3;
const int maxWeeklyTarget = 7;

/// The window of "days practised in the last 66" (5.4).
const int recentDaysWindow = 66;

/// One change of the weekly target, synced by union (spec 7), so each past
/// week is judged against the target in force when that week ended.
class TargetChange {
  TargetChange({required this.id, required this.weeklyTarget, required this.at, required this.utcOffsetMinutes}) {
    checkText(id, 'id');
    if (weeklyTarget < minWeeklyTarget || weeklyTarget > maxWeeklyTarget) {
      throw ArgumentError.value(weeklyTarget, 'weeklyTarget', 'must be $minWeeklyTarget–$maxWeeklyTarget');
    }
    if (!at.isUtc) throw ArgumentError.value(at, 'at', 'must be UTC');
    if (at.microsecond != 0) throw ArgumentError.value(at, 'at', 'must be whole milliseconds');
    if (utcOffsetMinutes.abs() > ReviewLog.maxUtcOffsetMinutes) {
      throw ArgumentError.value(utcOffsetMinutes, 'utcOffsetMinutes', 'must be within ±14 hours');
    }
  }

  final String id;
  final int weeklyTarget;
  final DateTime at;
  final int utcOffsetMinutes;

  /// Every field in a fixed order, for a deterministic union (spec 6).
  String get canonical => [id, weeklyTarget, at.millisecondsSinceEpoch, utcOffsetMinutes].join('\u0000');

  /// The learner's local date when the target was set.
  LocalDate get localDate => LocalDate.of(at, utcOffsetMinutes);
}

/// The plain counts of the weekly rhythm (5.4). No streak is ever lost:
/// an unfinished week is neutral, and a missed week only ends a run.
class Rhythm {
  const Rhythm({
    required this.weekStart,
    required this.daysThisWeek,
    required this.target,
    required this.currentRun,
    required this.bestRun,
    required this.daysInLast66,
    required this.practisedToday,
  });

  /// The first day of the learner's current week.
  final LocalDate weekStart;

  /// Days practised this week ("X of [target]").
  final int daysThisWeek;

  /// The weekly target in force now.
  final int target;

  /// Weeks on rhythm in a row, up to this week; this week counts once met,
  /// and does not break the run while it is still under way.
  final int currentRun;

  /// The longest run of weeks on rhythm so far.
  final int bestRun;

  /// Days practised from 65 days ago to today.
  final int daysInLast66;

  final bool practisedToday;

  /// One reminder a day, only while this week's target is not met (5.4) and
  /// the learner has not practised today (reading of 5.4: a reminder after
  /// practice would be noise); never a follow-up after a missed day.
  /// An answer dated after today (a clock ahead, or a flight west across the
  /// date line) is left out until its date comes, so on that day the
  /// reminder can still fire.
  bool get remindToday => !practisedToday && daysThisWeek < target;
}

/// The first day of the week containing [date], for a locale whose week
/// starts on [firstDayOfWeek] (DateTime.monday … DateTime.sunday).
LocalDate weekStart(LocalDate date, int firstDayOfWeek) {
  if (firstDayOfWeek < DateTime.monday || firstDayOfWeek > DateTime.sunday) {
    throw ArgumentError.value(firstDayOfWeek, 'firstDayOfWeek', 'must be 1 (Monday) to 7 (Sunday)');
  }
  return date.addDays(-((date.weekday - firstDayOfWeek) % 7));
}

/// Local dates with at least one answer of any kind, each on the date of its
/// own UTC offset (5.4, 13.3).
Set<LocalDate> practiceDays(Iterable<ReviewLog> logs) => {for (final l in logs) LocalDate.of(l.at, l.utcOffsetMinutes)};

/// The rhythm at [now] (UTC) for a learner at [utcOffsetMinutes] whose
/// locale starts the week on [firstDayOfWeek].
Rhythm weeklyRhythm({
  required Iterable<ReviewLog> logs,
  required Iterable<TargetChange> targets,
  required DateTime now,
  required int utcOffsetMinutes,
  required int firstDayOfWeek,
}) {
  if (!now.isUtc) throw ArgumentError.value(now, 'now', 'must be UTC');
  final today = LocalDate.of(now, utcOffsetMinutes);
  final thisWeek = weekStart(today, firstDayOfWeek);
  final days = practiceDays(logs);
  final changes = _sortedUnion(targets);

  int targetFor(LocalDate weekStartDay) {
    if (changes.isEmpty) return defaultWeeklyTarget;
    // This week always has the newest target, even one dated ahead by a wrong clock.
    if (weekStartDay == thisWeek) return changes.last.weeklyTarget;
    // The target in force when the week ends; weeks before the first change
    // use the first target set.
    final weekEnd = weekStartDay.addDays(6);
    var t = changes.first.weeklyTarget;
    for (final c in changes) {
      if (c.localDate.compareTo(weekEnd) <= 0) t = c.weeklyTarget;
    }
    return t;
  }

  final perWeek = <LocalDate, int>{};
  for (final d in days) {
    if (d.compareTo(today) > 0) continue; // a device clock ahead of time
    final w = weekStart(d, firstDayOfWeek);
    perWeek[w] = (perWeek[w] ?? 0) + 1;
  }
  bool met(LocalDate w) => (perWeek[w] ?? 0) >= targetFor(w);

  var currentRun = 0;
  var bestRun = 0;
  if (perWeek.isNotEmpty) {
    final first = perWeek.keys.reduce((a, b) => a.compareTo(b) <= 0 ? a : b);
    var run = 0;
    for (var w = first; w.compareTo(thisWeek) <= 0; w = w.addDays(7)) {
      if (met(w)) {
        run++;
        if (run > bestRun) bestRun = run;
      } else if (w != thisWeek) {
        run = 0;
      }
    }
    currentRun = run;
  }

  final from = today.addDays(-(recentDaysWindow - 1));
  return Rhythm(
    weekStart: thisWeek,
    daysThisWeek: perWeek[thisWeek] ?? 0,
    target: targetFor(thisWeek),
    currentRun: currentRun,
    bestRun: bestRun,
    daysInLast66: days.where((d) => d.compareTo(from) >= 0 && d.compareTo(today) <= 0).length,
    practisedToday: days.contains(today),
  );
}

/// Target changes merged by id, in time order (ties by id), so every device
/// reads the same history.
List<TargetChange> _sortedUnion(Iterable<TargetChange> targets) =>
    unionById(targets, (t) => t.id, (t) => t.canonical).values.toList()..sort((a, b) {
      final byTime = a.at.compareTo(b.at);
      return byTime != 0 ? byTime : a.id.compareTo(b.id);
    });

/// How a day of this week is drawn on Today's sowing calendar (spec 10).
enum DayMark {
  /// At least one answer that day: a filled square.
  practised,

  /// Not practised yet and still needed for this week's target: an outlined
  /// square. Only today and later days, earliest first.
  target,

  /// Every other day: a dashed square. A past day without practice is a rest
  /// day, never a miss (5.4).
  rest,
}

/// One day of the week with its mark.
typedef WeekSquare = ({LocalDate date, DayMark mark});

/// This week's seven days from [rhythm]'s first day, drawn from the same
/// answers as [weeklyRhythm], so the squares always match "X of target".
/// Answers dated after today are left out until their date comes.
List<WeekSquare> weekSquares({
  required Rhythm rhythm,
  required Iterable<ReviewLog> logs,
  required DateTime now,
  required int utcOffsetMinutes,
}) {
  if (!now.isUtc) throw ArgumentError.value(now, 'now', 'must be UTC');
  final today = LocalDate.of(now, utcOffsetMinutes);
  final days = practiceDays(logs);
  var needed = rhythm.target - rhythm.daysThisWeek;
  final squares = <WeekSquare>[];
  for (var i = 0; i < 7; i++) {
    final d = rhythm.weekStart.addDays(i);
    final order = d.compareTo(today);
    if (order <= 0 && days.contains(d)) {
      squares.add((date: d, mark: DayMark.practised));
    } else if (order >= 0 && needed > 0) {
      needed--;
      squares.add((date: d, mark: DayMark.target));
    } else {
      squares.add((date: d, mark: DayMark.rest));
    }
  }
  return squares;
}
