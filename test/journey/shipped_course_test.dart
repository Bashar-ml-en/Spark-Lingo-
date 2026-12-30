// The course a learner gets, not a fixture: every unit has a real goal, and
// every sentence can be met and rebuilt (spec 4, 5.1, 11).
import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';
import 'package:spark_lingo/core/content/course.dart';
import 'package:spark_lingo/core/lesson/lesson_flow.dart';
import 'package:spark_lingo/data/repositories/content_repository.dart';
import 'package:spark_lingo/engine/lesson/lesson.dart';

import '../support/shipped_course.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late ContentRepository content;

  setUp(() async {
    final dir = Directory.systemTemp.createTempSync('spark_shipped');
    addTearDown(() => dir.deleteSync(recursive: true));
    content = await openShippedCourse(dir.path, addTearDown);
  });

  test('every unit has a goal and 1 to 3 statements, none of them a placeholder', () async {
    final placeholder = RegExp(r'^\s*(test|todo|tbd|placeholder)\b', caseSensitive: false);
    final problems = <String>[];
    for (final u in await content.units()) {
      for (final text in [u.goal, ...u.statements]) {
        if (text.trim().isEmpty || placeholder.hasMatch(text)) problems.add('${u.id}: "$text"');
      }
      if (u.statements.isEmpty || u.statements.length > 3) problems.add('${u.id}: ${u.statements.length} statements');
    }
    expect(problems, isEmpty);
  });

  test('every unit teaches something, and no sentence is both taught and kept for the check', () async {
    final seen = <String>{};
    for (final u in await content.units()) {
      expect(u.taught, isNotEmpty, reason: u.id);
      for (final id in [...u.taught, ...u.tasks]) {
        expect(seen.add(id), isTrue, reason: '${u.id}: $id appears twice');
      }
    }
  });

  test('every taught sentence has four choices and can be rebuilt from its own tiles', () async {
    final problems = <String>[];
    for (final u in await content.units()) {
      final items = <CourseItem>[for (final id in u.taught) (await content.item(id))!];
      for (final card in lessonCards(items, {for (final i in items) i.id: items}, shippedCourse)) {
        final text = card.item.sentence.text;
        if (card.options.length != 4) problems.add('${u.id}: ${card.options.length} choices for "$text"');
        if (firstWrongWord(card.words, text, 'tr') != null) problems.add('${u.id}: tiles cannot build "$text"');
      }
    }
    expect(problems, isEmpty);
  });
}
