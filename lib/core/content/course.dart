/// One side of a Tatoeba pair, with what its licence asks us to show.
class CreditedText {
  const CreditedText({
    required this.sentenceId,
    required this.text,
    required this.author,
    required this.licence,
  });

  final int sentenceId;

  /// Exactly as its author wrote it.
  final String text;
  final String author;
  final String licence;
}

/// A word or mark in a sentence: `text.substring(start, end)`.
class SentenceToken {
  const SentenceToken({
    required this.start,
    required this.end,
    required this.wordId,
    required this.affixes,
  });

  final int start;
  final int end;

  /// Null for names, numbers and punctuation, which are never taught as words.
  final String? wordId;

  /// The A1 affixes written in it (spec 4), as morpheme tags.
  final List<String> affixes;
}

/// A Tatoeba sentence with its direct human translation.
class CourseItem {
  const CourseItem({
    required this.id,
    required this.sentence,
    required this.translation,
    required this.tokens,
  });

  /// The id learner records keep: the Tatoeba id of [sentence].
  final String id;
  final CreditedText sentence;
  final CreditedText translation;
  final List<SentenceToken> tokens;

  String surface(SentenceToken t) => sentence.text.substring(t.start, t.end);
}

/// A reading shelf (spec 5.6): sentences on one theme, in reading order.
class CourseShelf {
  const CourseShelf({required this.id, required this.title, required this.itemIds, required this.words});

  final String id;
  final String title;
  final List<String> itemIds;

  /// For every word on the shelf, all that must be known for it: the word and
  /// the endings on it.
  final List<Set<String>> words;
}

/// A word as the dictionary lists it.
class CourseWord {
  const CourseWord({required this.lemma, required this.meanings});

  final String lemma;

  /// Up to three, in dictionary order; empty when the dictionary has none.
  final List<String> meanings;
}

/// A unit: one can-do goal, its teaching order and its unseen task sentences.
class CourseUnit {
  const CourseUnit({
    required this.id,
    required this.level,
    required this.goal,
    required this.statements,
    required this.taught,
    required this.tasks,
  });

  final String id;
  final String level;
  final String goal;
  final List<String> statements;
  final List<String> taught;

  /// Never taught before the check (spec 5.5); empty when the unit has none.
  final List<String> tasks;
}
