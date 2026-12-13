import 'text_limits.dart';
import 'checks.dart';

/// A course the learner has started (spec 7), synced by union.
class Enrolment {
  Enrolment({required this.id, required this.courseId, required this.startedAt}) {
    checkText(id, 'id');
    checkCourseId(courseId);
    checkUtcMillis(startedAt, 'startedAt');
  }

  final String id;

  /// Target and learner language, e.g. "es-en".
  final String courseId;
  final DateTime startedAt;

  String get canonical => [id, courseId, startedAt.millisecondsSinceEpoch].join('\u0000');
}
