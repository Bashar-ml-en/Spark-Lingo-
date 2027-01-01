import '../fsrs/rating.dart';
import '../fsrs/scheduler.dart';
import '../review/replay.dart';
import '../review/review_log.dart';
import '../model/union.dart';
import 'honest_numbers.dart';

/// A word stays known while a card that proves it is likely remembered (5).
const double knownRetrievability = 0.8;

/// Shelves have at least this many word tokens (5.6, 13.15).
const int minShelfTokens = 100;

/// The lemmas the learner knows in [courseId] at [now] (spec 5, top): a lemma
/// is known when a card containing it had a successful productive review
/// (Good or Hard) more than a day after the lemma's first exposure, and that
/// card's retrievability now is at least [knownRetrievability].
/// [lemmasByItem] is the course's token-to-lemma map from the content files.
///
/// [replayed] is the app's one replay of [logs] (built once per log change
/// and shared with the session builder); [logs] are the same logs.
Set<String> knownWords(
  Iterable<ReviewLog> logs, {
  required ReplayResult replayed,
  required Map<String, Set<String>> lemmasByItem,
  required String courseId,
  required DateTime now,
  Scheduler? scheduler,
}) {
  if (!now.isUtc) throw ArgumentError.value(now, 'now', 'must be UTC');
  final s = scheduler ?? Scheduler();
  final courseLogs = unionById(logs.where((l) => l.courseId == courseId), (l) => l.id, (l) => l.canonical).values;

  final lemmaFirstSeen = <String, DateTime>{};
  for (final e in replayed.firstLog.entries.where((e) => e.key.courseId == courseId)) {
    for (final lemma in lemmasByItem[e.key.itemId] ?? const <String>{}) {
      final seen = lemmaFirstSeen[lemma];
      if (seen == null || e.value.at.isBefore(seen)) lemmaFirstSeen[lemma] = e.value.at;
    }
  }

  final successes = <String, List<DateTime>>{};
  for (final l in courseLogs) {
    if (l.grade == Rating.good || l.grade == Rating.hard) (successes[l.itemId] ??= []).add(l.at);
  }

  final known = <String>{};
  for (final card in replayed.cards.values.where((c) => c.key.courseId == courseId)) {
    final itemId = card.key.itemId;
    final lemmas = lemmasByItem[itemId];
    final wins = successes[itemId];
    if (lemmas == null || wins == null) continue;
    if (s.retrievability(card.memory, now) < knownRetrievability) continue;
    for (final lemma in lemmas) {
      final first = lemmaFirstSeen[lemma]!;
      if (wins.any((at) => at.difference(first) > const Duration(days: 1))) known.add(lemma);
    }
  }
  return known;
}

/// Shelf coverage (5.6): known word tokens ÷ all word tokens, as of now.
/// [shelfWords] lists, for every word token on the shelf, all that must be
/// known for it: its lemma and the endings on it (spec 4).
Ratio coverage(List<Set<String>> shelfWords, Set<String> known) =>
    Ratio(shelfWords.where(known.containsAll).length, shelfWords.length, minSample: minShelfTokens);
