// Spec 5.1, 5.3 and 7: cards are never stored; they are rebuilt by replaying
// the review log. Multiple-choice exposures are skipped, a card enters FSRS at
// its first productive attempt, and the format ladder is tiles until two
// first-try tile successes, then typing. Any order of the same logs, and any
// union of two devices' logs, gives identical cards.
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:spark_lingo/engine/fsrs/fsrs.dart';
import 'package:spark_lingo/engine/review/review.dart';

final t0 = DateTime.utc(2026, 12, 1, 9);

ReviewLog log(
  String id,
  String item,
  Duration after, {
  AnswerFormat format = AnswerFormat.tiles,
  bool ok = true,
  bool retried = false,
  bool revealed = false,
  bool hint = false,
  String course = 'es-en',
}) => ReviewLog.answered(
  id: id,
  courseId: course,
  itemId: item,
  at: t0.add(after),
  utcOffsetMinutes: 60,
  format: format,
  firstTryCorrect: ok,
  retried: retried,
  hintUsed: hint,
  revealed: revealed,
  responseTimeMs: 3000,
);

/// A realistic history: two lessons, reviews over three weeks, every grade,
/// every format, two courses.
List<ReviewLog> history() => [
  log('a01', 's1', Duration.zero, format: AnswerFormat.multipleChoice),
  log('a02', 's2', const Duration(seconds: 20), format: AnswerFormat.multipleChoice, ok: false),
  log('a03', 's1', const Duration(minutes: 2)),
  log('a04', 's2', const Duration(minutes: 3), ok: false, retried: true),
  log('a05', 's1', const Duration(minutes: 12)),
  log('a06', 's2', const Duration(minutes: 14), ok: false, retried: true, revealed: true),
  log('a07', 's1', const Duration(days: 2), ok: true),
  log('a08', 's2', const Duration(days: 2, minutes: 1), hint: true),
  log('a09', 's1', const Duration(days: 9), format: AnswerFormat.typing),
  log('a10', 's2', const Duration(days: 9, minutes: 5), format: AnswerFormat.speaking),
  log('a11', 's1', const Duration(days: 20), format: AnswerFormat.typing, ok: false, retried: true),
  log('b01', 's1', const Duration(days: 3), course: 'fr-en', format: AnswerFormat.multipleChoice),
  log('b02', 's1', const Duration(days: 3, minutes: 1), course: 'fr-en', format: AnswerFormat.typing),
];

void main() {
  test('multiple choice is first exposure only: no card until the first productive attempt', () {
    final r = replay([log('m', 's9', Duration.zero, format: AnswerFormat.multipleChoice)]);
    expect(r.cards, isEmpty);
    expect(r.firstExposure[const CardKey('es-en', 's9')], t0);
  });

  test('the card starts at the first productive attempt, with the log\'s grade', () {
    final r = replay(history());
    final s1 = r.cards[const CardKey('es-en', 's1')]!;
    expect(s1.firstExposure, t0);
    expect(s1.firstProductive, t0.add(const Duration(minutes: 2)));
    expect(s1.attempts, 5);
    expect(r.cards.keys, containsAll([const CardKey('es-en', 's2'), const CardKey('fr-en', 's1')]));
  });

  test('replay equals the scheduler run by hand, with the seeded fuzz', () {
    final s = Scheduler();
    final productive = history().where((l) => l.cardKey == const CardKey('es-en', 's2') && l.format.isProductive);
    CardMemory? memory;
    for (final l in productive) {
      memory = s.review(memory ?? CardMemory.newCard(l.at), l.grade!, l.at, fuzzDraw: fuzzDraw(l.cardKey.id, l.id));
    }
    expect(replay(history()).cards[const CardKey('es-en', 's2')]!.memory, memory);
  });

  test('any order of the same logs gives the same cards', () {
    final expected = replay(history()).cards;
    final rng = Random(7);
    for (var i = 0; i < 20; i++) {
      expect(replay(history()..shuffle(rng)).cards, expected);
    }
  });

  test('two devices that merge their logs by union get identical due dates', () {
    final all = history();
    const onPhone = {'a01', 'a03', 'a05', 'a07', 'a09', 'a11', 'b01'};
    final phone = all.where((l) => onPhone.contains(l.id)).toList();
    final tablet = all.where((l) => !onPhone.contains(l.id) || l.id == 'a07').toList(); // a07 on both
    final merged = {
      for (final l in [...phone, ...tablet]) l.id: l,
    }.values;
    expect(replay(merged).cards, replay(all).cards);
    expect(replay([...phone, ...tablet]).cards, replay(all).cards, reason: 'a duplicate id counts once');
  });

  test('pinned results: the VM, Chrome and WebAssembly must all give exactly these', () {
    final cards = replay(history()).cards;
    void expectCard(String course, String item, CardState state, int? step, double s, double d, DateTime due) {
      final m = cards[CardKey(course, item)]!.memory;
      expect((m.state, m.step, m.due), (state, step, due), reason: '$course/$item');
      expect(m.stability, closeTo(s, 1e-9));
      expect(m.difficulty, closeTo(d, 1e-9));
    }

    expectCard(
      'es-en',
      's1',
      CardState.review,
      null,
      53.89604804963936,
      4.739151024325689,
      DateTime.utc(2027, 2, 12, 9),
    );
    expectCard(
      'es-en',
      's2',
      CardState.learning,
      1,
      1.1485433886407919,
      9.438071845135104,
      DateTime.utc(2026, 12, 10, 9, 15),
    );
    expectCard('fr-en', 's1', CardState.learning, 1, 2.3065, 2.118103970459016, DateTime.utc(2026, 12, 4, 9, 11));
  });

  test('two different logs under one id resolve the same way in any order', () {
    final a = log('dup', 's1', Duration.zero);
    final b = log('dup', 's1', const Duration(minutes: 1), ok: false, revealed: true);
    expect(replay([a, b]).cards, replay([b, a]).cards);
    expect(replay([a, b]).cards.values.single.attempts, 1);
  });

  test('logs at the same moment are ordered by id', () {
    final a = log('x1', 's1', Duration.zero);
    final b = log('x2', 's1', Duration.zero, ok: false, revealed: true);
    expect(replay([b, a]).cards, replay([a, b]).cards);
    expect(replay([b, a]).cards.values.single.lastGrade, Rating.again);
  });

  test('a skipped speaking answer is an exposure but starts no card and moves no date', () {
    final skip = ReviewLog.answered(
      id: 'sk',
      courseId: 'es-en',
      itemId: 's7',
      at: t0,
      utcOffsetMinutes: 0,
      format: AnswerFormat.speaking,
      firstTryCorrect: false,
      retried: false,
      hintUsed: false,
      revealed: false,
      responseTimeMs: 900,
      skipped: true,
    );
    expect(replay([skip]).cards, isEmpty);
    final skipOnS1 = ReviewLog.answered(
      id: 'sk1',
      courseId: 'es-en',
      itemId: 's1',
      at: t0.add(const Duration(days: 5)),
      utcOffsetMinutes: 0,
      format: AnswerFormat.speaking,
      firstTryCorrect: false,
      retried: false,
      hintUsed: false,
      revealed: false,
      responseTimeMs: 900,
      skipped: true,
    );
    final withSkip = replay([...history(), skipOnS1]).cards;
    expect(withSkip, replay(history()).cards);
  });

  group('format ladder (5.1)', () {
    CardRecord card(List<ReviewLog> logs) => replay(logs).cards.values.single;

    test('a new card is practised with tiles', () {
      expect(card([log('1', 's', Duration.zero, ok: false, revealed: true)]).nextFormat, AnswerFormat.tiles);
    });

    test('two first-try tile successes move it to typing, even with a miss in between', () {
      final logs = [log('1', 's', Duration.zero), log('2', 's', const Duration(minutes: 5), ok: false, retried: true)];
      expect(card(logs).nextFormat, AnswerFormat.tiles);
      expect(card(logs).firstTryTileSuccesses, 1);
      logs.add(log('3', 's', const Duration(days: 1)));
      expect(card(logs).nextFormat, AnswerFormat.typing);
    });

    test('tile successes after a retry, a hint or a reveal do not count', () {
      final logs = [
        log('1', 's', Duration.zero, ok: false, retried: true),
        log('2', 's', const Duration(minutes: 5), hint: true),
        log('3', 's', const Duration(minutes: 9), ok: false, revealed: true),
      ];
      expect(card(logs).firstTryTileSuccesses, 0);
    });

    test('typing and speaking answers do not climb the tiles rung', () {
      final logs = [
        log('1', 's', Duration.zero, format: AnswerFormat.typing),
        log('2', 's', const Duration(days: 1), format: AnswerFormat.speaking),
      ];
      expect(card(logs).firstTryTileSuccesses, 0);
      expect(card(logs).nextFormat, AnswerFormat.tiles);
    });

    test('once on typing, a card stays on typing', () {
      final logs = [
        log('1', 's', Duration.zero),
        log('2', 's', const Duration(days: 1)),
        log('3', 's', const Duration(days: 4), format: AnswerFormat.typing, ok: false, revealed: true),
      ];
      expect(card(logs).nextFormat, AnswerFormat.typing);
    });
  });

  test('the last Again is kept for "no Again since" (5.1)', () {
    final r = replay(history()).cards;
    // s2: Hard (a04), Again (a06, revealed), Again (a08, hint), Good (a10).
    expect(r[const CardKey('es-en', 's2')]!.lastAgainAt, t0.add(const Duration(days: 2, minutes: 1)));
    expect(r[const CardKey('fr-en', 's1')]!.lastAgainAt, isNull);
  });
}
