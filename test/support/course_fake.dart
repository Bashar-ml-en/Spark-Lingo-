import 'package:flutter_riverpod/flutter_riverpod.dart' show AsyncData;
import 'package:spark_lingo/app/providers.dart';

/// The chosen course without a database: by default a learner who is past the
/// first run.
class FakeCourse extends ChosenCourse {
  FakeCourse([this.course = 'tr-en']);

  final String? course;

  /// What saving does; a test sets it.
  Future<bool> Function() onChoose = () async => true;
  final chosen = <String>[];

  @override
  Future<String?> build() async => course;

  @override
  Future<bool> choose(String courseId) async {
    chosen.add(courseId);
    final saved = await onChoose();
    if (saved) state = AsyncData(courseId);
    return saved;
  }
}
