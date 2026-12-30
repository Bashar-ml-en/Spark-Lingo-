import '../review/replay.dart';
import '../review/review_log.dart';
import '../time/local_date.dart';

/// Due reviews shown in one session at most (5.8, 13.4).
const int maxReviewsPerSession = 50;

/// New sentences per lesson (5.8).
const int newPerLesson = 5;

/// The daily new-sentence setting: default and range (5.8).
const int defaultDailyNewLimit = 10;
const int minDailyNewLimit = 5;
const int maxDailyNewLimit = 20;

/// A sentence for a lesson. [alreadySeen] is true when it was shown before
/// but the learner left before its recall round; it comes back first and
/// is not counted against today's limit again.
class NewItem {
  const NewItem(this.itemId, {required this.alreadySeen});

  final String itemId;
  final bool alreadySeen;

  @override
  String toString() => 'NewItem($itemId${alreadySeen ? ', seen' : ''})';
}

/// What one session holds (5.8).
class Session {
  const Session({
    required this.reviews,
    required this.dueCount,
    required this.lessons,
    required this.newToday,
    required this.newLeftToday,
  });

  /// Due cards, oldest due first, at most [maxReviewsPerSession].
  final List<CardRecord> reviews;

  /// All cards due now; the ones past the cap wait for the next session.
  final int dueCount;

  /// New sentences in lessons of [newPerLesson]; the last may be shorter.
  final List<List<NewItem>> lessons;

  /// New sentences already introduced today in any course, on the learner's
  /// local date; the daily limit is shared by all courses.
  final int newToday;

  /// New sentences still to come today: the daily limit left, capped by the
  /// sentences the course still has (Today screen).
  final int newLeftToday;
}

/// Cards of [courseId] that fall due after [from] and no later than [to]
/// (Today: "reviews due in the next 3 days").
int reviewsDueBetween(
  ReplayResult replayed, {
  required String courseId,
  required DateTime from,
  required DateTime to,
}) => replayed.cards.values
    .where((c) => c.key.courseId == courseId && c.memory.due.isAfter(from) && !c.memory.due.isAfter(to))
    .length;

/// When the next card of [courseId] falls due after [after]; null when none
/// is waiting.
DateTime? nextReviewAt(ReplayResult replayed, {required String courseId, required DateTime after}) {
  DateTime? next;
  for (final c in replayed.cards.values) {
    final due = c.memory.due;
    if (c.key.courseId != courseId || !due.isAfter(after)) continue;
    if (next == null || due.isBefore(next)) next = due;
  }
  return next;
}

/// Builds the session for [courseId] at [now] (UTC), with the learner at
/// [utcOffsetMinutes]. [itemOrder] is the course's teaching order from the
/// content files, without the reserved can-do task sentences.
Session buildSession({
  required String courseId,
  required ReplayResult replayed,
  required List<String> itemOrder,
  required DateTime now,
  required int utcOffsetMinutes,
  int dailyNewLimit = defaultDailyNewLimit,
}) {
  if (!now.isUtc) throw ArgumentError.value(now, 'now', 'must be UTC');
  if (dailyNewLimit < minDailyNewLimit || dailyNewLimit > maxDailyNewLimit) {
    throw ArgumentError.value(dailyNewLimit, 'dailyNewLimit', 'must be $minDailyNewLimit–$maxDailyNewLimit');
  }

  final due = replayed.cards.values.where((c) => c.key.courseId == courseId && !c.memory.due.isAfter(now)).toList()
    ..sort((a, b) {
      final byDue = a.memory.due.compareTo(b.memory.due);
      return byDue != 0 ? byDue : a.key.itemId.compareTo(b.key.itemId);
    });

  final today = LocalDate.of(now, utcOffsetMinutes);
  // The limit is one learner setting, shared by all courses (owner, 2026-12-09).
  final introducedToday = replayed.firstLog.values.where((l) => LocalDate.of(l.at, l.utcOffsetMinutes) == today).length;

  final seenOnly = <NewItem>[];
  final fresh = <NewItem>[];
  final remaining = dailyNewLimit - introducedToday;
  for (final itemId in itemOrder) {
    final key = CardKey(courseId, itemId);
    if (replayed.cards.containsKey(key)) continue;
    if (replayed.firstLog.containsKey(key)) {
      seenOnly.add(NewItem(itemId, alreadySeen: true));
    } else if (fresh.length < remaining) {
      fresh.add(NewItem(itemId, alreadySeen: false));
    }
  }

  final queue = [...seenOnly, ...fresh];
  return Session(
    reviews: List.unmodifiable(due.take(maxReviewsPerSession)),
    dueCount: due.length,
    lessons: List.unmodifiable([
      for (var i = 0; i < queue.length; i += newPerLesson)
        List<NewItem>.unmodifiable(queue.sublist(i, (i + newPerLesson).clamp(0, queue.length))),
    ]),
    newToday: introducedToday,
    newLeftToday: fresh.length,
  );
}

/// The unit Today names under "Next in your course" (spec 8).
typedef UnitProgress = ({int index, int started, int size});

/// The unit holding the first sentence of [itemOrder] the learner has not
/// [started], with how many of its sentences ([units] lists each unit's
/// sentences) are started. Null once every sentence in a unit is started.
UnitProgress? currentUnit({required List<List<String>> units, required List<String> itemOrder, required Set<String> started}) {
  for (final id in itemOrder) {
    if (started.contains(id)) continue;
    final index = units.indexWhere((u) => u.contains(id));
    if (index < 0) continue;
    final unit = units[index];
    return (index: index, started: unit.where(started.contains).length, size: unit.length);
  }
  return null;
}
