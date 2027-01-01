// Spec 5.6: what Read shows of a shelf, and the pieces of a sentence that can
// be tapped.
import 'package:flutter_test/flutter_test.dart';
import 'package:spark_lingo/core/content/course.dart';
import 'package:spark_lingo/core/read/read_view.dart';

ShelfView _shelf(int known, int words) =>
    ShelfView(id: 's', title: 'S', language: 'en', sentences: 30, knownWords: known, words: words);

CourseItem _item(String text, List<(String, String?)> tokens) {
  var at = 0;
  return CourseItem(
    id: '1',
    sentence: CreditedText(sentenceId: 1, text: text, author: 'a', licence: 'l'),
    translation: const CreditedText(sentenceId: 2, text: 't', author: 'b', licence: 'l'),
    tokens: [
      for (final (surface, word) in tokens)
        SentenceToken(
          start: at = text.indexOf(surface, at),
          end: at += surface.length,
          wordId: word,
          affixes: const [],
        ),
    ],
  );
}

void main() {
  test('a shelf opens at exactly 95 of 100 words and is an easy read at 98', () {
    expect((_shelf(94, 100).isOpen, _shelf(95, 100).isOpen), (false, true));
    expect((_shelf(97, 100).isEasy, _shelf(98, 100).isEasy), (false, true));
  });

  test('the percentage is never rounded up: 94.9 is not 95', () {
    expect((_shelf(949, 1000).percent, _shelf(949, 1000).isOpen), (94, false));
    expect((_shelf(979, 1000).percent, _shelf(979, 1000).isEasy), (97, false));
    expect(_shelf(100, 100).percent, 100);
  });

  test('pieces put the sentence back exactly as written, one word at most in each', () {
    final item = _item('"Nasılsın?" \u{1F600} Tom\'un evi  var-yok.', [
      ('"', null),
      ('Nasılsın', 'n'),
      ('?', null),
      ('"', null),
      ("Tom'un", null),
      ('evi', 'ev'),
      ('var', 'v'),
      ('-', null),
      ('yok', 'y'),
      ('.', null),
    ]);
    final pieces = sentencePieces(item);
    expect(pieces.map((p) => p.text).join(), item.sentence.text);
    expect(
      [
        for (final p in pieces)
          if (p.wordId != null) (p.text.trim(), p.wordId),
      ],
      [('"Nasılsın?"', 'n'), ('evi', 'ev'), ('var-', 'v'), ('yok.', 'y')],
    );
  });

  test('a line never breaks before a French question mark, nor inside two words written as one', () {
    final pieces = sentencePieces(_item('Où est l’ami\u00A0?', [('Où', 'ou'), ('est', 'etre'), ('l’', 'le'), ('ami', 'ami'), ('?', null)]));
    expect([for (final p in pieces) p.text], ['Où ', 'est ', 'l’', 'ami\u00A0?']);
    expect([for (final g in unbrokenGroups(pieces)) [for (final (i, _) in g) i]], [[0], [1], [2, 3]]);
  });
}
