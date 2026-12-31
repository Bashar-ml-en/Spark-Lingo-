/// What a lesson shows for one sentence (spec 3, 5.1, 5.2 and the owner's
/// 2026-12-22 and 2026-12-31 rows). Everything shown is human text from the
/// course: the choice offers other sentences' translations, and the tiles are
/// the sentence's own words, with wrong ones only for a one-word sentence. Orders are seeded, so the same card always looks the
/// same on every device and in tests.
library;

import 'dart:convert';

import '../fsrs/fuzz.dart' show imul32;
import '../text/fold.dart';

/// Whether two texts are the same answer (spec 2026-12-15 answer matching).
bool sameText(String a, String b, String lang) => fold(a, lang) == fold(b, lang);

/// The multiple-choice options for first exposure: [right] and up to three
/// of [others] (translations of other sentences in the same unit), none of
/// which reads as [right] or as each other, in an order set by [seed].
List<String> choiceOptions(String right, Iterable<String> others, {required String seed, String lang = 'en'}) {
  final picked = <String>[right];
  for (final o in _shuffled(others.toList(), '$seed/others')) {
    if (picked.length == 4) break;
    if (picked.every((p) => !sameText(p, o, lang))) picked.add(o);
  }
  return _shuffled(picked, '$seed/order');
}

/// The words of a sentence that become tiles: its tokens without
/// punctuation-only ones.
List<String> tileWords(Iterable<String> tokens) => [
  for (final t in tokens)
    if (RegExp(r'[\p{L}\p{N}]', unicode: true).hasMatch(t)) t,
];

/// Up to three wrong tiles for a sentence of one word, [right], which alone
/// would answer itself (owner, 2026-12-31). They are first words of the
/// longer sentences among [peers] (the tile words of its unit's sentences):
/// - a first word, because it has a capital letter as [right] has;
/// - never a word that is a whole sentence of the unit, because it could be
///   right too (Merhaba and Selam both greet).
List<String> wrongTiles(String right, Iterable<List<String>> peers, {required String seed, required String lang}) {
  final all = peers.toList();
  final taken = {fold(right, lang), for (final p in all) if (p.length == 1) fold(p.single, lang)};
  final first = [for (final p in all) if (p.length > 1 && taken.add(fold(p.first, lang))) p.first];
  return _shuffled(first, '$seed/wrong').take(3).toList();
}

/// [words] shuffled by [seed], never left in the sentence's own order when
/// another order exists.
List<String> shuffledTiles(List<String> words, {required String seed}) {
  if (words.toSet().length < 2) return [...words];
  for (var round = 0; ; round++) {
    final out = _shuffled(words, '$seed/$round');
    if (!_sameOrder(out, words)) return out;
  }
}

/// The index in [answer] of the first word that is not the word [target] has
/// there (spec 5.2: locate without showing the answer), counted in the
/// learner's own words (tiles laid or words typed), so the screen can mark
/// that word even when one word folds into several ("2.30'a") or into none
/// (a stray mark). A missing word is marked at [answer]'s end; null when the
/// answer is right.
int? firstWrongWord(List<String> answer, String target, String lang) {
  final want = _folded(target, lang);
  var at = 0;
  for (var i = 0; i < answer.length; i++) {
    for (final word in _folded(answer[i], lang)) {
      if (at >= want.length || want[at] != word) return i;
      at++;
    }
  }
  return at < want.length ? answer.length : null;
}

List<String> _folded(String text, String lang) => fold(text, lang).split(' ').where((w) => w.isNotEmpty).toList();

bool _sameOrder(List<String> a, List<String> b) {
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

/// Fisher–Yates with a 32-bit generator seeded from [seed] (FNV-1a, then
/// mulberry32 steps, as the FSRS fuzz), exact in browsers too.
List<T> _shuffled<T>(List<T> items, String seed) {
  var state = 0x811c9dc5;
  for (final byte in utf8.encode(seed)) {
    state = imul32(state ^ byte, 0x01000193);
  }
  int next(int bound) {
    state = (state + 0x6d2b79f5) & 0xffffffff;
    var t = imul32(state ^ (state >>> 15), state | 1);
    t = t ^ ((t + imul32(t ^ (t >>> 7), t | 61)) & 0xffffffff);
    return (((t ^ (t >>> 14)) & 0xffffffff) / 4294967296 * bound).floor();
  }

  final out = [...items];
  for (var i = out.length - 1; i > 0; i--) {
    final j = next(i + 1);
    final x = out[i];
    out[i] = out[j];
    out[j] = x;
  }
  return out;
}
