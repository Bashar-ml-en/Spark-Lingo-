// Spec 5 (top) and 5.6: a word (lemma) is known when at least one card
// containing it has a successful productive review more than a day after
// that word's first exposure, and that card's retrievability now is at least
// 0.8. Coverage = known word tokens ÷ all word tokens on a shelf.
import 'package:flutter_test/flutter_test.dart';
import 'package:spark_lingo/engine/fsrs/fsrs.dart';
import 'package:spark_lingo/engine/measures/measures.dart';
import 'package:spark_lingo/engine/review/review.dart';

final t0 = DateTime.utc(2026, 12, 1, 9);
var _n = 0;

ReviewLog log(
  String item,
  Duration after, {
  AnswerFormat format = AnswerFormat.typing,
  bool ok = true,
  bool retried = false,
  bool revealed = false,
}) => ReviewLog.answered(
  id: 'k${(_n++).toString().padLeft(4, '0')}',
  courseId: 'es-en',
  itemId: item,
  at: t0.add(after),
  utcOffsetMinutes: 60,
  format: format,
  firstTryCorrect: ok,
  retried: retried,
  hintUsed: false,
  revealed: revealed,
  responseTimeMs: 1000,
);

const lemmas = {
  's1': {'el', 'gato', 'comer'},
  's2': {'el', 'perro', 'comer'},
  's3': {'la', 'casa'},
};

void main() {
  test('known after a successful review more than a day after first exposure, while still remembered', () {
    final logs = [
      log('s1', Duration.zero, format: AnswerFormat.multipleChoice),
      log('s1', const Duration(minutes: 2), format: AnswerFormat.tiles),
      log('s1', const Duration(days: 2)),
      // s2 was seen only on day 0: none of its own words are known through it.
      log('s2', Duration.zero, format: AnswerFormat.multipleChoice),
      log('s2', const Duration(minutes: 3), format: AnswerFormat.tiles),
    ];
    final soon = t0.add(const Duration(days: 3));
    expect(knownWords(logs, replayed: replay(logs), lemmasByItem: lemmas, courseId: 'es-en', now: soon), {
      'el',
      'gato',
      'comer',
    });
  });

  test('a correct retry (Hard) is a successful review; a revealed answer is not', () {
    final hard = [
      log('s3', Duration.zero, format: AnswerFormat.multipleChoice),
      log('s3', const Duration(days: 2), ok: false, retried: true),
    ];
    final missed = [
      log('s3', Duration.zero, format: AnswerFormat.multipleChoice),
      log('s3', const Duration(days: 2), ok: false, retried: true, revealed: true),
    ];
    final at = t0.add(const Duration(days: 2, minutes: 5));
    expect(knownWords(hard, replayed: replay(hard), lemmasByItem: lemmas, courseId: 'es-en', now: at), {'la', 'casa'});
    expect(knownWords(missed, replayed: replay(missed), lemmasByItem: lemmas, courseId: 'es-en', now: at), isEmpty);
  });

  test('"more than a day" is from the word\'s own first exposure, across cards', () {
    // "comer" was first seen in s1 on day 0; s2 (first seen on day 3) is reviewed on day 3.5.
    final logs = [
      log('s1', Duration.zero, format: AnswerFormat.multipleChoice),
      log('s2', const Duration(days: 3), format: AnswerFormat.multipleChoice),
      log('s2', const Duration(days: 3, hours: 12)),
    ];
    final known = knownWords(
      logs,
      replayed: replay(logs),
      lemmasByItem: lemmas,
      courseId: 'es-en',
      now: t0.add(const Duration(days: 4)),
    );
    expect(known, {'comer', 'el'}, reason: '"perro" was first seen only 12 hours earlier');
  });

  test('a word stops being known when the card is likely forgotten (retrievability below 0.8)', () {
    final logs = [log('s3', Duration.zero, format: AnswerFormat.multipleChoice), log('s3', const Duration(days: 2))];
    final memory = replay(logs).cards.values.single.memory;
    final s = Scheduler();
    var later = t0.add(const Duration(days: 2));
    while (s.retrievability(memory, later) >= knownRetrievability) {
      later = later.add(const Duration(hours: 6));
    }
    expect(knownWords(logs, replayed: replay(logs), lemmasByItem: lemmas, courseId: 'es-en', now: later), isEmpty);
    expect(
      knownWords(
        logs,
        replayed: replay(logs),
        lemmasByItem: lemmas,
        courseId: 'es-en',
        now: later.subtract(const Duration(hours: 6)),
      ),
      {'la', 'casa'},
    );
  });

  test('items missing from the content map add no words; other courses are ignored', () {
    final logs = [
      log('gone', Duration.zero, format: AnswerFormat.multipleChoice),
      log('gone', const Duration(days: 2)),
    ];
    expect(
      knownWords(
        logs,
        replayed: replay(logs),
        lemmasByItem: lemmas,
        courseId: 'es-en',
        now: t0.add(const Duration(days: 2)),
      ),
      isEmpty,
    );
    expect(
      knownWords(
        logs,
        replayed: replay(logs),
        lemmasByItem: lemmas,
        courseId: 'fr-en',
        now: t0.add(const Duration(days: 2)),
      ),
      isEmpty,
    );
  });

  test('coverage counts tokens, so a repeated word counts each time; shown from 100 tokens', () {
    final shelf = [
      for (var i = 0; i < 60; i++) {'el'},
      for (var i = 0; i < 30; i++) {'gato'},
      for (var i = 0; i < 10; i++) {'luna'},
    ];
    final c = coverage(shelf, {'el', 'gato'});
    expect((c.numerator, c.denominator, c.shown), (90, 100, true));
    expect(coverage(shelf.take(99).toList(), {'el'}).shown, isFalse);
  });

  test('a word with an ending counts only when the ending is known too (spec 4)', () {
    final shelf = [
      {'ev'},
      {'ev', 'affix:Loc'},
      {'ev', 'affix:Loc', 'affix:P1sg'},
    ];
    expect(coverage(shelf, {'ev'}).numerator, 1);
    expect(coverage(shelf, {'ev', 'affix:Loc'}).numerator, 2);
    expect(coverage(shelf, {'affix:Loc', 'affix:P1sg'}).numerator, 0);
  });
}
