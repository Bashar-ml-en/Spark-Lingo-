import '../model/text_limits.dart';
import '../review/review_log.dart';

void _checkRecord(String id, String courseId, DateTime at, int utcOffsetMinutes) {
  checkText(id, 'id');
  checkText(courseId, 'courseId', max: maxCourseIdLength);
  if (courseId.contains('/')) throw ArgumentError.value(courseId, 'courseId', 'must not contain "/"');
  if (!at.isUtc) throw ArgumentError.value(at, 'at', 'must be UTC');
  if (at.microsecond != 0) throw ArgumentError.value(at, 'at', 'must be whole milliseconds');
  if (utcOffsetMinutes.abs() > ReviewLog.maxUtcOffsetMinutes) {
    throw ArgumentError.value(utcOffsetMinutes, 'utcOffsetMinutes', 'must be within ±14 hours');
  }
}

/// The learner's own answer to a unit's can-do statements (5.5).
enum SelfRating { yes, notYet }

/// One can-do check, synced by union (spec 7). Task answers live only here,
/// never in the review log.
class CanDoResult {
  CanDoResult({
    required this.id,
    required this.courseId,
    required this.unitId,
    required this.selfRating,
    required this.taskCorrect,
    required this.taskTotal,
    required this.at,
    required this.utcOffsetMinutes,
  }) {
    _checkRecord(id, courseId, at, utcOffsetMinutes);
    checkText(unitId, 'unitId');
    if (taskTotal < minTaskSentences || taskTotal > maxTaskSentences) {
      throw ArgumentError.value(taskTotal, 'taskTotal', 'must be $minTaskSentences–$maxTaskSentences');
    }
    if (taskCorrect < 0 || taskCorrect > taskTotal) {
      throw ArgumentError.value(taskCorrect, 'taskCorrect', 'must be 0–$taskTotal');
    }
  }

  /// Each unit reserves 3–5 unseen task sentences (5.5, 13.12).
  static const int minTaskSentences = 3;
  static const int maxTaskSentences = 5;

  final String id;
  final String courseId;
  final String unitId;
  final SelfRating selfRating;

  /// Task sentences right on the first try without hints.
  final int taskCorrect;
  final int taskTotal;
  final DateTime at;
  final int utcOffsetMinutes;

  /// Every field in a fixed order, for a deterministic union (spec 6).
  String get canonical => [
    id, courseId, unitId, selfRating.name, taskCorrect, taskTotal, at.millisecondsSinceEpoch, utcOffsetMinutes, //
  ].join('\u0000');
}

/// One "which did you hear?" answer, synced by union (spec 7).
class DrillResult {
  DrillResult({
    required this.id,
    required this.courseId,
    required this.contrast,
    required this.itemPlayed,
    required this.itemChosen,
    required this.at,
    required this.utcOffsetMinutes,
  }) {
    _checkRecord(id, courseId, at, utcOffsetMinutes);
    checkText(contrast, 'contrast');
    checkText(itemPlayed, 'itemPlayed');
    checkText(itemChosen, 'itemChosen');
  }

  final String id;
  final String courseId;

  /// The sound contrast drilled, as named in the content files.
  final String contrast;
  final String itemPlayed;
  final String itemChosen;
  final DateTime at;
  final int utcOffsetMinutes;

  bool get correct => itemPlayed == itemChosen;

  /// Every field in a fixed order, for a deterministic union (spec 6).
  String get canonical => [
    id, courseId, contrast, itemPlayed, itemChosen, at.millisecondsSinceEpoch, utcOffsetMinutes, //
  ].join('\u0000');
}
