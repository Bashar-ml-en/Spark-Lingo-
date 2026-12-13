// Spec 5.2: first try correct = Good; correct after the located retry = Hard;
// a hint, the reveal, or wrong after the retry = Again; multiple choice has
// no grade; Easy is never recorded.
import 'package:flutter_test/flutter_test.dart';
import 'package:spark_lingo/engine/fsrs/fsrs.dart';
import 'package:spark_lingo/engine/review/review.dart';

ReviewLog answer({
  AnswerFormat format = AnswerFormat.typing,
  bool firstTryCorrect = false,
  bool retried = false,
  bool hintUsed = false,
  bool revealed = false,
  DateTime? at,
  int offset = 0,
}) => ReviewLog.answered(
  id: 'log',
  courseId: 'es-en',
  itemId: 'item',
  at: at ?? DateTime.utc(2026, 12, 9, 10),
  utcOffsetMinutes: offset,
  format: format,
  firstTryCorrect: firstTryCorrect,
  retried: retried,
  hintUsed: hintUsed,
  revealed: revealed,
  responseTimeMs: 4200,
);

void main() {
  group('grade (5.2)', () {
    for (final format in [AnswerFormat.tiles, AnswerFormat.typing, AnswerFormat.speaking]) {
      test('$format: first try correct is Good', () {
        expect(answer(format: format, firstTryCorrect: true).grade, Rating.good);
      });
      test('$format: correct after the located retry is Hard', () {
        expect(answer(format: format, retried: true).grade, Rating.hard);
      });
      test('$format: wrong after the retry (answer revealed) is Again', () {
        expect(answer(format: format, retried: true, revealed: true).grade, Rating.again);
      });
      test('$format: the reveal without a retry is Again', () {
        expect(answer(format: format, revealed: true).grade, Rating.again);
      });
      test('$format: a hint is Again, even when the answer was then right first try', () {
        expect(answer(format: format, firstTryCorrect: true, hintUsed: true).grade, Rating.again);
        expect(answer(format: format, retried: true, hintUsed: true).grade, Rating.again);
      });
      test('$format: wrong once and left before the retry is Again', () {
        expect(answer(format: format).grade, Rating.again);
      });
    }

    test('multiple choice (first exposure) has no grade', () {
      expect(answer(format: AnswerFormat.multipleChoice, firstTryCorrect: true).grade, isNull);
      expect(answer(format: AnswerFormat.multipleChoice).grade, isNull);
      expect(AnswerFormat.multipleChoice.isProductive, isFalse);
    });

    test('no combination of answers produces Easy', () {
      for (final format in AnswerFormat.values) {
        for (var bits = 0; bits < 16; bits++) {
          final firstTry = bits & 1 != 0;
          final retried = bits & 2 != 0;
          if (firstTry && retried) continue;
          if (format == AnswerFormat.multipleChoice && bits & 14 != 0) continue;
          final log = answer(
            format: format,
            firstTryCorrect: firstTry,
            retried: retried,
            hintUsed: bits & 4 != 0,
            revealed: bits & 8 != 0,
          );
          expect(log.grade, isNot(Rating.easy));
        }
      }
    });

    test('correct after the retry is "fixed on retry"; a revealed retry is not', () {
      expect(answer(retried: true).fixedOnRetry, isTrue);
      expect(answer(retried: true, revealed: true).fixedOnRetry, isFalse);
      expect(answer(firstTryCorrect: true).fixedOnRetry, isFalse);
    });
  });

  group('the review-log record (spec 7)', () {
    test('a right first try cannot also have a retry', () {
      expect(() => answer(firstTryCorrect: true, retried: true), throwsArgumentError);
    });

    test('times are UTC and whole milliseconds, so every device replays the same', () {
      expect(() => answer(at: DateTime(2026, 12, 9, 10)), throwsArgumentError);
      expect(() => answer(at: DateTime.utc(2026, 12, 9, 10, 0, 0, 0, 1)), throwsArgumentError);
    });

    test('the UTC offset is within ±14 hours', () {
      expect(answer(offset: 840).utcOffsetMinutes, 840);
      expect(answer(offset: -720).utcOffsetMinutes, -720);
      expect(() => answer(offset: 841), throwsArgumentError);
      expect(() => answer(offset: -841), throwsArgumentError);
    });

    test('ids, course and item are not empty; response time is not negative', () {
      expect(
        () => ReviewLog.answered(
          id: '',
          courseId: 'es-en',
          itemId: 'i',
          at: DateTime.utc(2026),
          utcOffsetMinutes: 0,
          format: AnswerFormat.tiles,
          firstTryCorrect: true,
          retried: false,
          hintUsed: false,
          revealed: false,
          responseTimeMs: 1,
        ),
        throwsArgumentError,
      );
      expect(
        () => ReviewLog.answered(
          id: 'x',
          courseId: 'es-en',
          itemId: 'i',
          at: DateTime.utc(2026),
          utcOffsetMinutes: 0,
          format: AnswerFormat.tiles,
          firstTryCorrect: true,
          retried: false,
          hintUsed: false,
          revealed: false,
          responseTimeMs: -1,
        ),
        throwsArgumentError,
      );
    });

    test('asking for the reveal and then answering is still Again', () {
      expect(answer(firstTryCorrect: true, revealed: true).grade, Rating.again);
    });

    test('a hint after the first miss, then a right retry, is Again and not "fixed on retry"', () {
      final l = answer(retried: true, hintUsed: true);
      expect(l.grade, Rating.again);
      expect(l.fixedOnRetry, isFalse);
    });

    test('the stored grade is kept as given, so a later rule change never regrades old answers', () {
      final stored = ReviewLog(
        id: 'old',
        courseId: 'es-en',
        itemId: 'i',
        at: DateTime.utc(2026),
        utcOffsetMinutes: 0,
        format: AnswerFormat.typing,
        firstTryCorrect: false,
        retried: false,
        hintUsed: true,
        revealed: false,
        grade: Rating.hard, // as if an older rule had said so
        responseTimeMs: 1,
      );
      expect(stored.grade, Rating.hard);
    });

    ReviewLog stored({
      AnswerFormat format = AnswerFormat.typing,
      Rating? grade,
      bool hint = false,
      String course = 'es-en',
    }) => ReviewLog(
      id: 's',
      courseId: course,
      itemId: 'i',
      at: DateTime.utc(2026),
      utcOffsetMinutes: 0,
      format: format,
      firstTryCorrect: true,
      retried: false,
      hintUsed: hint,
      revealed: false,
      grade: grade,
      responseTimeMs: 1,
    );

    test('a stored record must be consistent: graded unless multiple choice, never Easy', () {
      expect(() => stored(grade: null), throwsArgumentError);
      expect(() => stored(grade: Rating.easy), throwsArgumentError);
      expect(() => stored(format: AnswerFormat.multipleChoice, grade: Rating.good), throwsArgumentError);
      expect(() => stored(format: AnswerFormat.multipleChoice, hint: true), throwsArgumentError);
      expect(stored(format: AnswerFormat.multipleChoice).grade, isNull);
    });

    test('"I said it, skip" on speaking is kept with no grade (owner, 2026-12-09)', () {
      ReviewLog skip({AnswerFormat format = AnswerFormat.speaking, bool ok = false, Rating? grade}) => ReviewLog(
        id: 'k',
        courseId: 'es-en',
        itemId: 'i',
        at: DateTime.utc(2026),
        utcOffsetMinutes: 0,
        format: format,
        firstTryCorrect: ok,
        retried: false,
        hintUsed: false,
        revealed: false,
        grade: grade,
        responseTimeMs: 1,
        skipped: true,
      );
      expect(skip().grade, isNull);
      expect(skip().fixedOnRetry, isFalse);
      expect(
        gradeFor(
          format: AnswerFormat.speaking,
          firstTryCorrect: false,
          retried: false,
          hintUsed: false,
          revealed: false,
          skipped: true,
        ),
        isNull,
      );
      expect(() => skip(format: AnswerFormat.typing), throwsArgumentError);
      expect(() => skip(ok: true), throwsArgumentError);
      expect(() => skip(grade: Rating.good), throwsArgumentError);
    });

    test('a course id cannot contain "/", so card ids never collide', () {
      expect(() => stored(grade: Rating.good, course: 'es/en'), throwsArgumentError);
    });

    test('the card key joins course and item', () {
      expect(answer().cardKey, const CardKey('es-en', 'item'));
      expect(const CardKey('es-en', 'item').id, 'es-en/item');
    });
  });
}
