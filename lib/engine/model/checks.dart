import 'text_limits.dart';
import '../review/review_log.dart';

/// Shared checks for synced records (spec 7): UTC whole-millisecond times,
/// offsets within ±14 hours, and course ids that cannot collide in card ids.
void checkUtcMillis(DateTime at, String name) {
  if (!at.isUtc) throw ArgumentError.value(at, name, 'must be UTC');
  if (at.microsecond != 0) throw ArgumentError.value(at, name, 'must be whole milliseconds');
}

void checkOffset(int utcOffsetMinutes) {
  if (utcOffsetMinutes.abs() > ReviewLog.maxUtcOffsetMinutes) {
    throw ArgumentError.value(utcOffsetMinutes, 'utcOffsetMinutes', 'must be within ±14 hours');
  }
}

void checkCourseId(String courseId) {
  checkText(courseId, 'courseId', max: maxCourseIdLength);
  if (courseId.contains('/')) throw ArgumentError.value(courseId, 'courseId', 'must not contain "/"');
}
