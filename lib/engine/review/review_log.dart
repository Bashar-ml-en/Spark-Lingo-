import '../model/text_limits.dart';
import '../fsrs/rating.dart';

/// How the learner answered (spec 7). Multiple choice is first exposure
/// only; the other three are productive and graded.
enum AnswerFormat {
  multipleChoice,
  tiles,
  typing,
  speaking;

  /// Whether the learner produced the sentence (tiles, typing, speaking).
  bool get isProductive => this != multipleChoice;
}

/// One card: a content item within a course. Its [id] seeds the FSRS fuzz.
class CardKey {
  const CardKey(this.courseId, this.itemId);

  final String courseId;
  final String itemId;

  String get id => '$courseId/$itemId';

  @override
  bool operator ==(Object other) => other is CardKey && other.courseId == courseId && other.itemId == itemId;

  @override
  int get hashCode => Object.hash(courseId, itemId);

  @override
  String toString() => id;
}

/// The FSRS grade for an answer (5.2); null for multiple choice and for a
/// speaking answer skipped with "I said it, skip" (5.7). Never Easy.
///
/// The app sets [revealed] whenever the answer was shown: on request, and
/// automatically after a miss on the located retry. So a retry that is not
/// followed by the reveal was correct.
Rating? gradeFor({
  required AnswerFormat format,
  required bool firstTryCorrect,
  required bool retried,
  required bool hintUsed,
  required bool revealed,
  bool skipped = false,
}) {
  if (!format.isProductive || skipped) return null;
  if (hintUsed || revealed) return Rating.again;
  if (firstTryCorrect) return Rating.good;
  if (retried) return Rating.hard;
  return Rating.again; // wrong once, left before the retry
}

/// One answer, stored raw and synced by union (spec 7). Never edited, except
/// that a retry completes the miss saved just before it (5.2). The
/// [grade] is stored as given at answer time, so a later change to the 5.2
/// rules never regrades old answers or moves their due dates.
class ReviewLog {
  /// A new answer, graded by the 5.2 rules ([gradeFor]).
  factory ReviewLog.answered({
    required String id,
    required String courseId,
    required String itemId,
    required DateTime at,
    required int utcOffsetMinutes,
    required AnswerFormat format,
    required bool firstTryCorrect,
    required bool retried,
    required bool hintUsed,
    required bool revealed,
    required int responseTimeMs,
    bool skipped = false,
  }) => ReviewLog(
    id: id,
    courseId: courseId,
    itemId: itemId,
    at: at,
    utcOffsetMinutes: utcOffsetMinutes,
    format: format,
    firstTryCorrect: firstTryCorrect,
    retried: retried,
    hintUsed: hintUsed,
    revealed: revealed,
    skipped: skipped,
    grade: gradeFor(
      format: format,
      firstTryCorrect: firstTryCorrect,
      retried: retried,
      hintUsed: hintUsed,
      revealed: revealed,
      skipped: skipped,
    ),
    responseTimeMs: responseTimeMs,
  );

  /// A stored answer, as read back from the database or a backup.
  ReviewLog({
    required this.id,
    required this.courseId,
    required this.itemId,
    required this.at,
    required this.utcOffsetMinutes,
    required this.format,
    required this.firstTryCorrect,
    required this.retried,
    required this.hintUsed,
    required this.revealed,
    required this.grade,
    required this.responseTimeMs,
    this.skipped = false,
  }) {
    checkText(id, 'id');
    checkText(courseId, 'courseId', max: maxCourseIdLength);
    checkText(itemId, 'itemId');
    if (!at.isUtc) throw ArgumentError.value(at, 'at', 'must be UTC');
    if (at.microsecond != 0) throw ArgumentError.value(at, 'at', 'must be whole milliseconds');
    if (utcOffsetMinutes.abs() > maxUtcOffsetMinutes) {
      throw ArgumentError.value(utcOffsetMinutes, 'utcOffsetMinutes', 'must be within ±14 hours');
    }
    if (courseId.contains('/')) throw ArgumentError.value(courseId, 'courseId', 'must not contain "/"');
    if (firstTryCorrect && retried) throw ArgumentError('a right first try has no retry');
    if (skipped) {
      if (format != AnswerFormat.speaking) throw ArgumentError('only speaking can be skipped');
      if (firstTryCorrect || retried || hintUsed || revealed) throw ArgumentError('a skip has no answer');
      if (grade != null) throw ArgumentError('a skip has no grade (5.7)');
    } else if (!format.isProductive) {
      if (retried || hintUsed || revealed) throw ArgumentError('multiple choice has no retry, hint or reveal');
      if (grade != null) throw ArgumentError('multiple choice has no grade');
    } else {
      if (grade == null) throw ArgumentError('a productive answer needs a grade');
      if (grade == Rating.easy) throw ArgumentError('the app never records Easy (5.2)');
    }
    if (responseTimeMs < 0) throw ArgumentError.value(responseTimeMs, 'responseTimeMs', 'must not be negative');
  }

  /// UTC offsets run from −12:00 to +14:00; ±14 hours covers both.
  static const int maxUtcOffsetMinutes = 14 * 60;

  final String id;
  final String courseId;
  final String itemId;

  /// When the answer was given (UTC, whole milliseconds).
  final DateTime at;

  /// The learner's UTC offset at that moment, in minutes east of UTC.
  final int utcOffsetMinutes;
  final AnswerFormat format;
  final bool firstTryCorrect;
  final bool retried;
  final bool hintUsed;
  final bool revealed;
  final int responseTimeMs;

  /// The FSRS grade given at answer time; null for multiple choice and skips.
  final Rating? grade;

  /// Speaking skipped with "I said it, skip" (5.7): kept, never graded, and
  /// not counted in any measure.
  final bool skipped;

  CardKey get cardKey => CardKey(courseId, itemId);

  /// Wrong first, then right on the located retry, with no hint (5.2).
  bool get fixedOnRetry => grade != null && retried && !revealed && !hintUsed;

  /// Wrong once and left before the retry: the only log a later copy completes.
  bool get isOpenMiss =>
      format.isProductive && !skipped && !firstTryCorrect && !retried && !hintUsed && !revealed;

  /// Every field, in a fixed order: two logs with one id but different
  /// content resolve the same way everywhere. A miss sorts after its completed
  /// answer, so an older copy of the miss never undoes the retry.
  String get canonical => [
    id, isOpenMiss, courseId, itemId, at.millisecondsSinceEpoch, utcOffsetMinutes, format.name, //
    firstTryCorrect, retried, hintUsed, revealed, grade?.name, responseTimeMs, skipped,
  ].join('\u0000');

  @override
  String toString() => 'ReviewLog($id, $cardKey, ${at.toIso8601String()}, $format, grade: ${grade?.name})';
}
