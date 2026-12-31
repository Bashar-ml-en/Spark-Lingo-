// Spec 3 (first lesson: exposure with one choice, then one recall round), 5.2
// (locate, one retry, reveal; grades) and 5.3 (the card starts at the recall).
import 'package:flutter_test/flutter_test.dart';
import 'package:spark_lingo/core/content/course.dart';
import 'package:spark_lingo/core/lesson/lesson_flow.dart';
import 'package:spark_lingo/engine/fsrs/fsrs.dart';
import 'package:spark_lingo/engine/review/review.dart';

CourseItem _item(int id, String text, String translation) {
  final tokens = <SentenceToken>[];
  for (final m in RegExp(r"[\p{L}\p{N}']+|[^\s\p{L}\p{N}']", unicode: true).allMatches(text)) {
    tokens.add(SentenceToken(start: m.start, end: m.end, wordId: null, affixes: const []));
  }
  CreditedText side(int sid, String t, String who) =>
      CreditedText(sentenceId: sid, text: t, author: who, licence: 'CC BY 2.0 FR');
  return CourseItem(
    id: '$id',
    sentence: side(id, text, 'writer'),
    translation: side(id + 1000, translation, 'translator'),
    tokens: tokens,
  );
}

final _items = [
  _item(1, 'Herkes memnundu.', 'Everyone was satisfied.'),
  _item(2, 'Nasıl bildin?', 'How did you know?'),
  _item(3, 'Tom memnun değildi.', "Tom wasn't pleased."),
];

/// Keeps [log] as the app's storage does: a retry completes the saved miss.
void _keep(List<ReviewLog> saved, ReviewLog log) => saved
  ..removeWhere((l) => l.id == log.id)
  ..add(log);

void main() {
  late List<ReviewLog> saved;
  late DateTime now;

  LessonFlow flow({required bool lesson, List<LessonCard>? cards}) {
    saved = [];
    now = DateTime.utc(2026, 12, 22, 9);
    var n = 0;
    return LessonFlow(
      courseId: 'tr-en',
      cards: cards ?? lessonCards(_items, {for (final i in _items) i.id: _items}, 'tr-en'),
      isNewLesson: lesson,
      save: (l) async => _keep(saved, l),
      clock: () => now = now.add(const Duration(seconds: 3)),
      utcOffsetMinutes: (_) => 180,
      newId: () => 'log${n++}',
    );
  }

  test('a lesson meets every sentence with one choice, then recalls each once', () async {
    final f = flow(lesson: true);
    for (var i = 0; i < _items.length; i++) {
      expect(f.stage, LessonStage.meet);
      expect(f.position, i + 1);
      expect(f.card!.options, contains(_items[i].translation.text));
      await f.choose(_items[i].translation.text);
      expect(f.stage, LessonStage.chosen);
      f.next();
    }
    for (var i = 0; i < _items.length; i++) {
      expect(f.stage, LessonStage.recall);
      await f.submit(f.card!.words);
      expect(f.stage, LessonStage.right);
      f.next();
    }
    expect(f.stage, LessonStage.done);
    expect(f.answeredCount, 3);
    expect(saved.map((l) => l.format), [...List.filled(3, AnswerFormat.multipleChoice), ...List.filled(3, AnswerFormat.tiles)]);
    expect(saved.take(3).map((l) => l.grade), everyElement(isNull));
    expect(saved.skip(3).map((l) => l.grade), everyElement(Rating.good));
  });

  test('the choice options are human translations from the same unit', () {
    final f = flow(lesson: true);
    expect(f.card!.options.toSet().difference(_items.map((i) => i.translation.text).toSet()), isEmpty);
  });

  test('a wrong choice is saved as a wrong first exposure, never graded', () async {
    final f = flow(lesson: true);
    await f.choose(_items[1].translation.text);
    expect(saved.single.firstTryCorrect, isFalse);
    expect(saved.single.grade, isNull);
  });

  test('a wrong answer marks the first wrong word; right on the retry is Hard', () async {
    final f = flow(lesson: false, cards: reviewCards([(_items[2], AnswerFormat.tiles)], const {}, 'tr-en'));
    await f.submit(['Tom', 'değildi', 'memnun']);
    expect(f.stage, LessonStage.located);
    expect(f.wrongWord, 1);
    expect(saved.single.grade, Rating.again);
    await f.submit(['Tom', 'memnun', 'değildi']);
    expect(f.stage, LessonStage.right);
    expect(saved.single.grade, Rating.hard);
    expect(saved.single.retried, isTrue);
  });

  test('a missed retry shows the answer and is Again', () async {
    final f = flow(lesson: false, cards: reviewCards([(_items[2], AnswerFormat.typing)], const {}, 'tr-en'));
    await f.submit(['Tom', 'memnun']);
    await f.submit(['Tom', 'mutlu', 'değildi']);
    expect(f.stage, LessonStage.revealed);
    expect(saved.single.grade, Rating.again);
    expect(saved.single.revealed, isTrue);
    expect(saved.single.format, AnswerFormat.typing);
  });

  test('asking for the answer is Again', () async {
    final f = flow(lesson: false, cards: reviewCards([(_items[0], AnswerFormat.tiles)], const {}, 'tr-en'));
    await f.reveal();
    expect(saved.single.grade, Rating.again);
    expect(f.answeredCount, 1);
  });

  test('typing ignores case and punctuation but not accents', () async {
    final f = flow(lesson: false, cards: reviewCards([(_items[1], AnswerFormat.typing)], const {}, 'tr-en'));
    await f.submit(['nasil', 'bildin']);
    expect(f.stage, LessonStage.located);
    expect(f.wrongWord, 0);
    await f.submit(['NASIL', 'BİLDİN']);
    expect(f.stage, LessonStage.right);
  });

  test('a review has no first exposure', () {
    final f = flow(lesson: false, cards: reviewCards([(_items[0], AnswerFormat.tiles)], const {}, 'tr-en'));
    expect(f.stage, LessonStage.recall);
    expect(f.card!.options, isEmpty);
    expect(() => f.choose('x'), throwsStateError);
  });

  test('nothing to do is done at once', () {
    expect(flow(lesson: false, cards: const []).stage, LessonStage.done);
  });

  test('saved answers replay into cards that start at the recall', () async {
    final f = flow(lesson: true);
    for (var i = 0; i < 3; i++) {
      await f.choose(f.card!.item.translation.text);
      f.next();
    }
    final cards = replay(saved).cards;
    expect(cards, isEmpty, reason: 'first exposure alone makes no card (5.3)');
    for (var i = 0; i < 3; i++) {
      await f.submit(f.card!.words);
      f.next();
    }
    expect(replay(saved).cards, hasLength(3));
    expect(saved.map((l) => l.utcOffsetMinutes), everyElement(180));
    expect(saved.map((l) => l.responseTimeMs), everyElement(greaterThanOrEqualTo(0)));
  });

  test('leaving at the located stage keeps the miss as Again', () async {
    final f = flow(lesson: false, cards: reviewCards([(_items[2], AnswerFormat.tiles)], const {}, 'tr-en'));
    await f.submit(['Tom', 'değildi', 'memnun']);
    // Already saved, before anything is closed.
    expect(saved.single.grade, Rating.again);
    f.dispose();
    await Future<void>.delayed(Duration.zero);
    expect(saved.single.grade, Rating.again);
    expect(saved.single.retried, isFalse);
  });

  test('a second tap while saving is ignored, and a failed save keeps the card', () async {
    final logs = <ReviewLog>[];
    var fail = true;
    final f = LessonFlow(
      courseId: 'tr-en',
      cards: lessonCards(_items, {for (final i in _items) i.id: _items}, 'tr-en'),
      isNewLesson: true,
      save: (l) async {
        await Future<void>.delayed(const Duration(milliseconds: 5));
        if (fail) throw Exception('disk full');
        logs.add(l);
      },
    );
    await f.choose(_items[0].translation.text);
    expect(f.saveFailed, isTrue);
    expect(f.stage, LessonStage.meet);
    fail = false;
    await Future.wait([f.choose(_items[0].translation.text), f.choose(_items[1].translation.text)]);
    expect(logs, hasLength(1));
    expect(f.picked, _items[0].translation.text);
    expect(f.saveFailed, isFalse);
  });

  test('closing while an answer is saving does not notify a disposed flow', () async {
    final f = LessonFlow(
      courseId: 'tr-en',
      cards: reviewCards([(_items[0], AnswerFormat.tiles)], const {}, 'tr-en'),
      isNewLesson: false,
      save: (_) => Future<void>.delayed(const Duration(milliseconds: 5)),
    );
    final answering = f.submit(f.card!.words);
    f.dispose();
    await answering; // would assert in debug without the guard
  });

  test('a failed save is reported, so it can be logged', () async {
    final reported = <Object>[];
    final item = _item(1, 'Merhaba dünya', 'Hello world');
    final f = LessonFlow(
      courseId: 'tr-en',
      cards: reviewCards([(item, AnswerFormat.typing)], const {}, 'tr-en'),
      isNewLesson: false,
      save: (_) async => throw Exception('disk full'),
      onError: (error, _) => reported.add(error),
    );
    await f.reveal();
    expect(f.saveFailed, isTrue);
    expect(reported, hasLength(1));
  });

  test('a wrong tile for a one-word sentence is a miss, and the right one may follow', () async {
    final word = _item(9, 'Merhaba.', 'Hi.');
    final f = flow(lesson: false, cards: reviewCards([(word, AnswerFormat.tiles)], {word.id: [word, ..._items]}, 'tr-en'));
    expect(f.card!.tiles, unorderedEquals(['Merhaba', 'Herkes', 'Nasıl', 'Tom']));
    await f.submit(['Nasıl']);
    expect((f.stage, f.wrongWord), (LessonStage.located, 0));
    await f.submit(['Merhaba']);
    expect(f.stage, LessonStage.right);
    expect(saved.single.grade, isNot(Rating.good), reason: 'not remembered at the first try');
  });
}
