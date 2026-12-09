import '../fsrs/card_memory.dart';
import '../fsrs/fuzz.dart';
import '../fsrs/rating.dart';
import '../fsrs/scheduler.dart';
import 'review_log.dart';

/// First-try tile successes needed before a card moves to typing (5.1).
const int tileSuccessesForTyping = 2;

/// A card as rebuilt from the review log (spec 7: derived, never stored).
class CardRecord {
  const CardRecord({
    required this.key,
    required this.firstExposure,
    required this.firstProductive,
    required this.memory,
    required this.attempts,
    required this.firstTryTileSuccesses,
    required this.lastGrade,
    required this.lastAgainAt,
  });

  final CardKey key;

  /// The first answer of any format, multiple choice included.
  final DateTime firstExposure;

  /// The first productive attempt: where the card entered FSRS (5.3).
  final DateTime firstProductive;
  final CardMemory memory;

  /// Productive attempts so far.
  final int attempts;

  /// Tile answers right on the first try, with no hint or reveal.
  final int firstTryTileSuccesses;
  final Rating lastGrade;

  /// The latest Again, if any (for "no Again since", 5.1).
  final DateTime? lastAgainAt;

  /// The format ladder (5.1): tiles until two first-try tile successes, then
  /// typing. Speaking is offered on top of this where recognition exists.
  AnswerFormat get nextFormat =>
      firstTryTileSuccesses >= tileSuccessesForTyping ? AnswerFormat.typing : AnswerFormat.tiles;

  @override
  bool operator ==(Object other) =>
      other is CardRecord &&
      other.key == key &&
      other.firstExposure == firstExposure &&
      other.firstProductive == firstProductive &&
      other.memory == memory &&
      other.attempts == attempts &&
      other.firstTryTileSuccesses == firstTryTileSuccesses &&
      other.lastGrade == lastGrade &&
      other.lastAgainAt == lastAgainAt;

  @override
  int get hashCode =>
      Object.hash(key, firstExposure, firstProductive, memory, attempts, firstTryTileSuccesses, lastGrade, lastAgainAt);

  @override
  String toString() => 'CardRecord($key, $memory, attempts: $attempts, tiles: $firstTryTileSuccesses)';
}

/// What replaying a review log gives: every card, and the first answer of
/// every item seen (including items seen only as multiple choice).
class ReplayResult {
  const ReplayResult({required this.cards, required this.firstLog});

  final Map<CardKey, CardRecord> cards;

  /// The first log of each item, of any format.
  final Map<CardKey, ReviewLog> firstLog;

  Map<CardKey, DateTime> get firstExposure => {for (final e in firstLog.entries) e.key: e.value.at};
}

/// Rebuilds every card from [logs], in any order and with duplicate ids
/// counted once (union merge, spec 6). Logs are applied by time, then id,
/// so every device gets the same cards and due dates.
ReplayResult replay(Iterable<ReviewLog> logs, {Scheduler? scheduler}) {
  final s = scheduler ?? Scheduler();
  // Union by id. Two different logs under one id should never exist; if they
  // do, the one whose canonical form sorts first wins on every device.
  final byId = <String, ReviewLog>{};
  for (final l in logs) {
    final kept = byId[l.id];
    if (kept == null || l.canonical.compareTo(kept.canonical) < 0) byId[l.id] = l;
  }
  final unique = byId.values.toList()
    ..sort((a, b) {
      final byTime = a.at.compareTo(b.at);
      return byTime != 0 ? byTime : a.id.compareTo(b.id);
    });

  final firstLog = <CardKey, ReviewLog>{};
  final cards = <CardKey, CardRecord>{};
  for (final l in unique) {
    final key = l.cardKey;
    firstLog.putIfAbsent(key, () => l);
    final grade = l.grade;
    if (grade == null) continue; // multiple choice or a skipped speaking answer: no FSRS step
    final before = cards[key];
    final memory = s.review(before?.memory ?? CardMemory.newCard(l.at), grade, l.at, fuzzDraw: fuzzDraw(key.id, l.id));
    final tileSuccess = l.format == AnswerFormat.tiles && grade == Rating.good;
    cards[key] = CardRecord(
      key: key,
      firstExposure: firstLog[key]!.at,
      firstProductive: before?.firstProductive ?? l.at,
      memory: memory,
      attempts: (before?.attempts ?? 0) + 1,
      firstTryTileSuccesses: (before?.firstTryTileSuccesses ?? 0) + (tileSuccess ? 1 : 0),
      lastGrade: grade,
      lastAgainAt: grade == Rating.again ? l.at : before?.lastAgainAt,
    );
  }
  return ReplayResult(cards: cards, firstLog: firstLog);
}
