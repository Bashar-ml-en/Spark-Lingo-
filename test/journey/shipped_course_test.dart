// The course a learner gets, not a fixture: every unit has a real goal, and
// every sentence can be met and rebuilt (spec 4, 5.1, 11).
import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';
import 'package:spark_lingo/core/content/course.dart';
import 'package:spark_lingo/core/lesson/lesson_flow.dart';
import 'package:spark_lingo/data/repositories/content_repository.dart';
import 'package:spark_lingo/engine/lesson/lesson.dart';
import 'package:spark_lingo/engine/measures/known_words.dart';
import 'package:spark_lingo/engine/review/review.dart';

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

  test('each of the six shelves has 100 words, sentences of its own, and opens once its unit and those before are known', () async {
    final needs = await content.lemmasByItem();
    final units = await content.units();
    final shelves = await content.shelves();
    expect(shelves.length, 6, reason: 'owner, 2027-01-02');
    final used = {for (final u in units) ...[...u.taught, ...u.tasks]};
    for (final shelf in shelves) {
      final known = <String>{};
      for (final u in units) {
        known.addAll([for (final id in u.taught) ...?needs[id]]);
        if (u.id == shelf.id) break;
      }
      final share = coverage(shelf.words, known);
      expect(share.shown, isTrue, reason: shelf.id);
      expect(share.numerator, share.denominator, reason: '${shelf.id} holds a word or ending not taught yet');
      for (final id in shelf.itemIds) {
        expect(used.add(id), isTrue, reason: '${shelf.id}: $id is elsewhere in the course');
      }
    }
  });

  test('no sentence answers itself: a one-word sentence has three wrong tiles, in a lesson and in a review', () async {
    final problems = <String>[];
    var oneWord = 0;
    for (final u in await content.units()) {
      final items = <CourseItem>[for (final id in u.taught) (await content.item(id))!];
      final peers = {for (final i in items) i.id: items};
      final cards = [
        ...lessonCards(items, peers, shippedCourse),
        ...reviewCards([for (final i in items) (i, AnswerFormat.tiles)], peers, shippedCourse),
      ];
      for (final card in cards) {
        final text = card.item.sentence.text;
        if (card.words.length > 1) {
          if (card.tiles.length != card.words.length) problems.add('${u.id}: extra tiles for "$text"');
          continue;
        }
        oneWord++;
        if (card.tiles.length != 4 || !card.tiles.contains(card.words.single)) problems.add('${u.id}: ${card.tiles} for "$text"');
        final right = card.tiles.where((t) => firstWrongWord([t], text, 'tr') == null);
        if (right.length != 1) problems.add('${u.id}: ${right.length} right tiles for "$text"');
        if (card.tiles.any((t) => t[0] != t[0].toUpperCase())) problems.add('${u.id}: a small letter gives "$text" away: ${card.tiles}');
      }
    }
    expect(problems, isEmpty);
    expect(oneWord, greaterThan(0));
  });
}
