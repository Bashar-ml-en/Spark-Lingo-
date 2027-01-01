// Shelves with fixed numbers and two real Tatoeba sentences, for screen tests.
import 'package:spark_lingo/core/content/course.dart';
import 'package:spark_lingo/app/providers.dart';

const fakeShelves = [
  ShelfView(id: 'family', title: 'Family', language: 'en', sentences: 32, knownWords: 99, words: 101),
  ShelfView(id: 'food-and-drink', title: 'Food and drink', language: 'en', sentences: 33, knownWords: 97, words: 102),
  ShelfView(id: 'home', title: 'At home', language: 'en', sentences: 32, knownWords: 72, words: 101),
];

CourseItem _item(int id, String text, int translationId, String translation, List<(String, String?)> tokens) {
  var at = 0;
  return CourseItem(
    id: '$id',
    sentence: CreditedText(sentenceId: id, text: text, author: 'yazar', licence: 'CC BY 2.0 FR'),
    translation: CreditedText(sentenceId: translationId, text: translation, author: 'writer', licence: 'CC BY 2.0 FR'),
    tokens: [
      for (final (surface, word) in tokens)
        SentenceToken(start: at = text.indexOf(surface, at), end: at += surface.length, wordId: word, affixes: const []),
    ],
  );
}

final fakeReader = ReaderView(
  title: 'Food and drink',
  language: 'tr',
  baseLanguage: 'en',
  items: [
    _item(6035057, 'Kahve istiyorum, lütfen.', 1, "I'd like a coffee, please.", [
      ('Kahve', 'kahve'), ('istiyorum', 'iste'), (',', null), ('lütfen', 'lutfen'), ('.', null),
    ]),
    _item(2048691, 'Tom biraz su içti.', 2, 'Tom drank some water.', [
      ('Tom', null), ('biraz', 'biraz'), ('su', 'su'), ('içti', 'ic'), ('.', null),
    ]),
  ],
);

const fakeWord = (word: CourseWord(lemma: 'kahve', meanings: ['coffee']), source: 'English Wiktionary');
