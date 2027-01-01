// What Read and the Reader show (spec 5.6): each shelf with the share of its
// words the learner knows now, and nothing else about the learner.
import '../content/course.dart';

/// Shelves open at this share of known words, in percent.
const int shelfOpensAt = 95;

/// Open shelves from this share on are called an easy read.
const int easyReadFrom = 98;

class ShelfView {
  const ShelfView({
    required this.id,
    required this.title,
    required this.language,
    required this.sentences,
    required this.knownWords,
    required this.words,
  });

  final String id;
  final String title;

  /// The title's language (ISO 639-1): the one the course explains in.
  final String language;
  final int sentences;

  /// Words on the shelf the learner knows now, out of all its [words]; a word
  /// that stands there twice counts twice.
  final int knownWords;
  final int words;

  /// Rounded down, so a shelf that is still closed never shows the number that
  /// opens it.
  int get percent => knownWords * 100 ~/ words;
  bool get isOpen => knownWords * 100 >= words * shelfOpensAt;
  bool get isEasy => knownWords * 100 >= words * easyReadFrom;
}

/// One open shelf to read.
class ReaderView {
  const ReaderView({required this.title, required this.language, required this.baseLanguage, required this.items});

  final String title;

  /// The language being learned (ISO 639-1), so a screen reader says it right.
  final String language;

  /// The language of the title, the translations and the meanings.
  final String baseLanguage;
  final List<CourseItem> items;
}

/// A stretch of a sentence with at most one word that has a meaning to show.
typedef SentencePiece = ({String text, String? wordId});

/// The sentence cut after each space a line may break at, and before a second
/// word that follows without one. Put together again, the pieces are the sentence exactly.
List<SentencePiece> sentencePieces(CourseItem item) {
  final text = item.sentence.text;
  // Not the no-break spaces French puts before a question mark.
  final breaks = RegExp(r'[^\S\u00A0\u2007\u202F]+');
  final words = [for (final t in item.tokens) if (t.wordId != null) t];
  final cuts = {
    for (final space in breaks.allMatches(text)) space.end,
    for (final (i, t) in words.indexed)
      if (i > 0 && !text.substring(words[i - 1].end, t.start).contains(breaks)) t.start,
    text.length,
  }.toList()..sort();
  final pieces = <SentencePiece>[];
  var from = 0;
  for (final to in cuts.where((c) => c > 0)) {
    pieces.add((
      text: text.substring(from, to),
      wordId: words.where((t) => t.start >= from && t.start < to).firstOrNull?.wordId,
    ));
    from = to;
  }
  return pieces;
}

/// The pieces in groups that a line may break between: one per stretch without
/// a breaking space, each with its place in the sentence.
List<List<(int, SentencePiece)>> unbrokenGroups(List<SentencePiece> pieces) {
  final groups = <List<(int, SentencePiece)>>[];
  var open = false;
  for (final (i, piece) in pieces.indexed) {
    if (!open) groups.add([]);
    groups.last.add((i, piece));
    open = !piece.text.endsWith(' ');
  }
  return groups;
}
