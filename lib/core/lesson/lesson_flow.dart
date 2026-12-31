import 'dart:math';

import 'package:flutter/foundation.dart' show ChangeNotifier;

import '../../engine/lesson/lesson.dart';
import '../../engine/review/review.dart';
import '../content/course.dart';

/// Where a lesson or review stands for the card on screen.
enum LessonStage {
  /// First exposure: the sentence, its translation and one multiple-choice question.
  meet,

  /// The choice was made; the right translation is marked.
  chosen,

  /// Recall: the cue in the learner's language; build or type the sentence.
  recall,

  /// One wrong answer: the first wrong word is marked, one retry allowed (5.2).
  located,

  /// Right on the first try or on the retry.
  right,

  /// The answer is shown (asked for, or after a missed retry).
  revealed,

  /// Every card is done.
  done,
}

/// One sentence in the session, with what it shows.
class LessonCard {
  const LessonCard({required this.item, required this.options, required this.tiles, required this.format});

  final CourseItem item;

  /// The multiple-choice options at first exposure; empty in a review.
  final List<String> options;

  /// The sentence's own words, shuffled (tiles format); a one-word sentence
  /// has wrong tiles among them (owner, 2026-12-31).
  final List<String> tiles;

  /// Tiles or typing (the format ladder, 5.1).
  final AnswerFormat format;

  /// Typed rather than built from tiles.
  bool get typing => format == AnswerFormat.typing;

  /// The sentence's words in order, as tiles must be laid.
  List<String> get words => _words(item);
}

/// Builds the cards for a lesson of new sentences: each gets a choice from
/// the translations of [unitPeers] (other sentences of its unit, owner
/// 2026-12-22) and its tiles.
List<LessonCard> lessonCards(List<CourseItem> items, Map<String, List<CourseItem>> unitPeers, String courseId) => [
  for (final item in items)
    LessonCard(
      item: item,
      options: choiceOptions(
        item.translation.text,
        [for (final p in unitPeers[item.id] ?? const <CourseItem>[]) if (p.id != item.id) p.translation.text],
        seed: '$courseId/${item.id}',
        lang: courseId.split('-').last,
      ),
      tiles: _tiles(item, unitPeers[item.id], courseId),
      format: AnswerFormat.tiles,
    ),
];

/// Builds the cards for due reviews, each in the format the ladder gives it.
/// [unitPeers] is needed only for the sentences that [needsWrongTiles].
List<LessonCard> reviewCards(List<(CourseItem, AnswerFormat)> due, Map<String, List<CourseItem>> unitPeers, String courseId) => [
  for (final (item, format) in due)
    LessonCard(
      item: item,
      options: const [],
      tiles: _tiles(item, unitPeers[item.id], courseId),
      format: format,
    ),
];

/// Whether [item] is one word, so that its own tile would answer it.
bool needsWrongTiles(CourseItem item) => _words(item).length == 1;

List<String> _words(CourseItem item) => tileWords(item.tokens.map(item.surface));

List<String> _tiles(CourseItem item, List<CourseItem>? peers, String courseId) {
  final words = _words(item);
  final seed = '$courseId/${item.id}';
  return shuffledTiles([
    ...words,
    if (words.length == 1)
      ...wrongTiles(
        words.single,
        [for (final p in peers ?? const <CourseItem>[]) if (p.id != item.id) _words(p)],
        seed: seed,
        lang: courseId.split('-').first,
      ),
  ], seed: seed);
}

/// A lesson (first exposure, then one recall round) or a review session
/// (recall only), as spec 3, 5.1 and 5.2 describe. Every answer becomes a
/// [ReviewLog] passed to [save]; nothing is graded or counted any other way.
class LessonFlow extends ChangeNotifier {
  LessonFlow({
    required this.courseId,
    required this.cards,
    required this.save,
    required this.isNewLesson,
    this.onError,
    DateTime Function()? clock,
    int Function(DateTime)? utcOffsetMinutes,
    String Function()? newId,
  }) : _clock = clock ?? (() => DateTime.now().toUtc()),
       _offset = utcOffsetMinutes ?? ((at) => at.toLocal().timeZoneOffset.inMinutes),
       _newId = newId ?? _randomId {
    if (cards.isEmpty) {
      _stage = LessonStage.done;
    } else {
      _stage = isNewLesson ? LessonStage.meet : LessonStage.recall;
    }
    _shownAt = _now();
  }

  final String courseId;
  final List<LessonCard> cards;

  /// Saves an answer. Called again with the same id when a retry completes a
  /// miss: the later one replaces it.
  final Future<void> Function(ReviewLog log) save;

  /// Told of a save that failed; the screen only says that it did.
  final void Function(Object error, StackTrace stack)? onError;

  /// A lesson of new sentences starts with first exposure; a review does not.
  final bool isNewLesson;

  final DateTime Function() _clock;
  final int Function(DateTime) _offset;
  final String Function() _newId;

  late LessonStage _stage;
  var _index = 0;
  var _inRecall = false;
  late DateTime _shownAt;
  String? _picked;
  int? _wrongWord;

  /// The saved miss that the retry or the reveal completes.
  String? _missId;

  final _answered = <String>{};
  var _busy = false;
  var _saveFailed = false;
  var _disposed = false;

  /// An answer is being saved; further taps are ignored until it is.
  bool get busy => _busy;

  /// The last answer could not be saved; the card stays as it was, so the
  /// learner can answer again (spec 5.8: answers already given are kept).
  bool get saveFailed => _saveFailed;

  LessonStage get stage => _stage;

  /// The language being learned and the learner's base language, from the
  /// course id ("tr-en"): course text is tagged with them so screen readers
  /// use the right voice.
  String get learnLanguage => courseId.split('-').first;
  String get baseLanguage => courseId.split('-').last;

  /// The card on screen; null when [stage] is [LessonStage.done].
  LessonCard? get card => _stage == LessonStage.done ? null : cards[_index];

  /// Position in the current round, from 1 ("4 of 5").
  int get position => _index + 1;
  int get total => cards.length;

  /// The option the learner picked at first exposure.
  String? get picked => _picked;

  /// The first wrong word of the last answer (5.2), by word position.
  int? get wrongWord => _wrongWord;

  /// Sentences answered in a recall this session (Lesson end, spec 8).
  int get answeredCount => _answered.length;

  /// The learner picks [option] at first exposure.
  Future<void> choose(String option) => _guard(() async {
    _expect(LessonStage.meet);
    final c = cards[_index];
    await save(
      _log(
        c,
        AnswerFormat.multipleChoice,
        firstTryCorrect: option == c.item.translation.text,
        retried: false,
        revealed: false,
      ),
    );
    _picked = option;
    _stage = LessonStage.chosen;
  });

  /// The learner's answer to a recall card: tiles in the order laid, or the
  /// typed words.
  Future<void> submit(List<String> answer) => _guard(() async {
    if (_stage != LessonStage.recall && _stage != LessonStage.located) {
      throw StateError('no answer is expected at $_stage');
    }
    final c = cards[_index];
    final wrong = firstWrongWord(answer, c.item.sentence.text, courseId.split('-').first);
    final retry = _stage == LessonStage.located;
    if (wrong == null) {
      await save(_log(c, c.format, firstTryCorrect: !retry, retried: retry, revealed: false));
      _answered.add(c.item.id);
      _wrongWord = null;
      _stage = LessonStage.right;
    } else if (!retry) {
      // Saved now, as Again (5.2): leaving, or the app being closed by the
      // phone, before the retry cannot turn the miss into Good.
      final miss = _log(c, c.format, firstTryCorrect: false, retried: false, revealed: false);
      await save(miss);
      _missId = miss.id;
      _wrongWord = wrong;
      _stage = LessonStage.located;
    } else {
      await _reveal(retried: true);
    }
  });

  /// The learner asks to see the answer (graded Again, 5.2).
  Future<void> reveal() => _guard(() async {
    if (_stage != LessonStage.recall && _stage != LessonStage.located) {
      throw StateError('nothing to reveal at $_stage');
    }
    await _reveal(retried: _stage == LessonStage.located);
  });

  /// Runs one answer at a time. A wrong call (a bug) still throws; a failed
  /// save leaves the card as it was and sets [saveFailed].
  Future<void> _guard(Future<void> Function() body) async {
    if (_busy || _disposed) return;
    _busy = true;
    _saveFailed = false;
    _notify();
    try {
      await body();
    } on StateError {
      rethrow;
    } catch (error, stack) {
      _saveFailed = true;
      onError?.call(error, stack);
    } finally {
      _busy = false;
      _notify();
    }
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  Future<void> _reveal({required bool retried}) async {
    final c = cards[_index];
    await save(_log(c, c.format, firstTryCorrect: false, retried: retried, revealed: true));
    _answered.add(c.item.id);
    _wrongWord = null;
    _stage = LessonStage.revealed;
  }

  /// On to the next card, the recall round, or the end.
  void next() {
    if (_stage != LessonStage.chosen && _stage != LessonStage.right && _stage != LessonStage.revealed) {
      throw StateError('cannot move on at $_stage');
    }
    _picked = null;
    _missId = null;
    if (_index + 1 < cards.length) {
      _index++;
      _stage = _inRecall || !isNewLesson ? LessonStage.recall : LessonStage.meet;
    } else if (isNewLesson && !_inRecall) {
      _inRecall = true;
      _index = 0;
      _stage = LessonStage.recall;
    } else {
      _stage = LessonStage.done;
    }
    _shownAt = _now();
    _saveFailed = false;
    _notify();
  }

  void _expect(LessonStage s) {
    if (_stage != s) throw StateError('expected $s, at $_stage');
  }

  DateTime _now() {
    final t = _clock();
    return DateTime.fromMillisecondsSinceEpoch(t.millisecondsSinceEpoch, isUtc: true);
  }

  ReviewLog _log(
    LessonCard c,
    AnswerFormat format, {
    required bool firstTryCorrect,
    required bool retried,
    required bool revealed,
  }) {
    final at = _now();
    return ReviewLog.answered(
      id: _missId ?? _newId(),
      courseId: courseId,
      itemId: c.item.id,
      at: at,
      utcOffsetMinutes: _offset(at),
      format: format,
      firstTryCorrect: firstTryCorrect,
      retried: retried,
      hintUsed: false,
      revealed: revealed,
      responseTimeMs: at.difference(_shownAt).inMilliseconds.clamp(0, 1 << 31),
    );
  }

  static final _random = Random.secure();

  /// 128 random bits as hex: unique across devices for union sync (spec 7).
  static String _randomId() => [for (var i = 0; i < 16; i++) _random.nextInt(256).toRadixString(16).padLeft(2, '0')].join();
}
