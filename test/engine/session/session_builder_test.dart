// Spec 5.8: due reviews first, oldest due first, at most 50 per session; then
// new sentences up to the daily limit (default 10, setting 5–20), 5 per
// lesson. The count of new sentences already introduced today comes from the
// log, on the learner's local date.
import 'package:flutter_test/flutter_test.dart';
import 'package:spark_lingo/engine/review/review.dart';
import 'package:spark_lingo/engine/session/session_builder.dart';

const course = 'es-en';
final day = DateTime.utc(2026, 12, 9, 8); // 09:00 at UTC+1

ReviewLog log(
  String id,
  String item,
  DateTime at, {
  AnswerFormat format = AnswerFormat.tiles,
  int offset = 60,
  String c = course,
}) => ReviewLog.answered(
  id: id,
  courseId: c,
  itemId: item,
  at: at,
  utcOffsetMinutes: offset,
  format: format,
  firstTryCorrect: true,
  retried: false,
  hintUsed: false,
  revealed: false,
  responseTimeMs: 2000,
);

/// Introduces [item] at [at] (multiple choice, then tiles a minute later).
List<ReviewLog> introduce(String item, DateTime at, {int offset = 60, String c = course}) => [
  log('$c-$item-mc', item, at, format: AnswerFormat.multipleChoice, offset: offset, c: c),
  log('$c-$item-t', item, at.add(const Duration(minutes: 1)), offset: offset, c: c),
];

final order = [for (var i = 1; i <= 60; i++) 'i$i'];

Session build(List<ReviewLog> logs, {DateTime? now, int limit = 10, int offset = 60, List<String>? items}) =>
    buildSession(
      courseId: course,
      replayed: replay(logs),
      itemOrder: items ?? order,
      now: now ?? day,
      utcOffsetMinutes: offset,
      dailyNewLimit: limit,
    );

void main() {
  test('a first session is two lessons of 5 new sentences, in content order', () {
    final s = build([]);
    expect(s.reviews, isEmpty);
    expect(s.newToday, 0);
    expect(s.lessons.map((l) => l.map((n) => n.itemId).toList()), [
      ['i1', 'i2', 'i3', 'i4', 'i5'],
      ['i6', 'i7', 'i8', 'i9', 'i10'],
    ]);
    expect(s.lessons.expand((l) => l).every((n) => !n.alreadySeen), isTrue);
  });

  test('the daily limit is a setting from 5 to 20; a last lesson may be short', () {
    expect(build([], limit: 5).lessons.length, 1);
    expect(build([], limit: 13).lessons.map((l) => l.length).toList(), [5, 5, 3]);
    expect(build([], limit: 20).lessons.expand((l) => l).length, 20);
    expect(() => build([], limit: 4), throwsArgumentError);
    expect(() => build([], limit: 21), throwsArgumentError);
  });

  test('sentences introduced earlier today count against the limit', () {
    final logs = [for (var i = 1; i <= 4; i++) ...introduce('i$i', day.subtract(const Duration(hours: 1)))];
    final s = build(logs);
    expect(s.newToday, 4);
    expect(s.lessons.expand((l) => l).map((n) => n.itemId), ['i5', 'i6', 'i7', 'i8', 'i9', 'i10']);
  });

  test('"today" is the learner\'s local date, from each answer\'s own offset', () {
    // 23:30 UTC on 8 Dec was 00:30 on 9 Dec at UTC+1: today. At UTC-5 it was 18:30 on 8 Dec: not today.
    final lateUtc = DateTime.utc(2026, 12, 8, 23, 30);
    expect(build(introduce('i1', lateUtc)).newToday, 1);
    expect(build(introduce('i1', lateUtc, offset: -300)).newToday, 0);
  });

  test('when today\'s limit is used up there is no new lesson', () {
    final logs = [for (var i = 1; i <= 10; i++) ...introduce('i$i', day.subtract(const Duration(hours: 2)))];
    expect(build(logs).lessons, isEmpty);
  });

  test('due reviews come first, oldest due first, not in item order; cards not due wait', () {
    final logs = [
      ...introduce('i9', day.subtract(const Duration(days: 9))), // due first, though its id sorts last
      ...introduce('i1', day.subtract(const Duration(days: 8))),
      ...introduce('i3', day.subtract(const Duration(minutes: 5))), // learning step: due in 10 minutes
    ];
    final s = build(logs);
    expect(s.reviews.map((c) => c.key.itemId).toList(), ['i9', 'i1']);
    expect(s.dueCount, 2);
  });

  test('reviews are capped at 50 per session; the 10 due latest wait', () {
    final logs = [for (var i = 1; i <= 60; i++) ...introduce('i$i', day.subtract(Duration(days: 30, minutes: i)))];
    final s = build(logs, items: order);
    expect(s.reviews, hasLength(50));
    expect(s.dueCount, 60);
    // i60 was introduced earliest, so it is due first; i1–i10 are due last and wait.
    expect(s.reviews.first.key.itemId, 'i60');
    expect(
      s.reviews.map((c) => c.key.itemId),
      isNot(anyElement(isIn(['i1', 'i2', 'i3', 'i4', 'i5', 'i6', 'i7', 'i8', 'i9', 'i10']))),
    );
    final dues = s.reviews.map((c) => c.memory.due).toList();
    expect(dues, [...dues]..sort());
  });

  test('equal due times are ordered by item id, so the order is stable', () {
    final at = day.subtract(const Duration(days: 30));
    final logs = [...introduce('i2', at), ...introduce('i1', at)];
    expect(build(logs).reviews.map((c) => c.key.itemId), ['i1', 'i2']);
  });

  test('a sentence seen but left before its recall round comes back first and is not counted twice', () {
    final logs = [
      log('mc', 'i1', day.subtract(const Duration(days: 1)), format: AnswerFormat.multipleChoice),
      log('mc2', 'i2', day.subtract(const Duration(minutes: 30)), format: AnswerFormat.multipleChoice),
    ];
    final s = build(logs);
    final first = s.lessons.first;
    expect(first.take(2).map((n) => (n.itemId, n.alreadySeen)), [('i1', true), ('i2', true)]);
    expect(s.newToday, 1, reason: 'i2 was introduced today, i1 yesterday');
    expect(s.lessons.expand((l) => l).where((n) => !n.alreadySeen), hasLength(9));
  });

  test('reviews and new sentences come from the chosen course only', () {
    final logs = [...introduce('i1', day.subtract(const Duration(days: 30)), c: 'fr-en')];
    final s = build(logs);
    expect(s.reviews, isEmpty);
    expect(s.lessons.first.first.itemId, 'i1');
  });

  test('the daily limit is shared by all courses (owner, 2026-12-09)', () {
    final logs = [for (var i = 1; i <= 6; i++) ...introduce('i$i', day.subtract(const Duration(hours: 1)), c: 'fr-en')];
    final s = build(logs);
    expect(s.newToday, 6);
    expect(s.lessons.expand((l) => l).map((n) => n.itemId), ['i1', 'i2', 'i3', 'i4']);
  });

  test('a finished course has no new lessons', () {
    final logs = [
      for (final i in ['i1', 'i2']) ...introduce(i, day.subtract(const Duration(days: 3))),
    ];
    expect(build(logs, items: ['i1', 'i2']).lessons, isEmpty);
  });

  test('Today\'s counts: new sentences left today, and reviews due within the next 3 days', () {
    final logs = [
      ...introduce('i1', day.subtract(const Duration(days: 30))), // due now
      ...introduce('i2', day.subtract(const Duration(minutes: 5))), // learning step: due in 6 minutes
      for (var i = 3; i <= 5; i++) ...introduce('i$i', day.subtract(const Duration(hours: 1))),
    ];
    final s = build(logs);
    expect(s.newToday, 4);
    expect(s.newLeftToday, 6);
    expect(build(logs, limit: 5).newLeftToday, 1);
    final replayed = replay(logs);
    final soon = reviewsDueBetween(replayed, courseId: course, from: day, to: day.add(const Duration(days: 3)));
    // i2 falls due 6 minutes from now; i1 and i3–i5 are already due (learning steps passed).
    expect(soon, 1);
    final i2due = replayed.cards[const CardKey(course, 'i2')]!.memory.due;
    expect(
      reviewsDueBetween(replayed, courseId: course, from: i2due, to: i2due.add(const Duration(days: 1))),
      0,
      reason: 'a card due exactly at "from" is due now, not later',
    );
    expect(
      reviewsDueBetween(replayed, courseId: course, from: day, to: i2due),
      1,
      reason: 'due exactly at "to" counts',
    );
    expect(reviewsDueBetween(replayed, courseId: 'fr-en', from: day, to: day.add(const Duration(days: 3))), 0);
  });

  test('new sentences left today never exceed what the course still has', () {
    expect(build([], items: ['i1', 'i2']).newLeftToday, 2);
  });

  test('now must be UTC', () {
    expect(() => build([], now: DateTime(2026, 12, 9)), throwsArgumentError);
  });
}
