// Spec 3 (first lesson), 5.1 (tiles), 5.2 (locate, one retry, reveal) and the
// owner's 2026-12-22 rows: the choice's wrong options are other human
// translations from the same unit; tiles are only the sentence's own words,
// but a one-word sentence gets wrong tiles too (owner, 2026-12-31).
import 'package:flutter_test/flutter_test.dart';
import 'package:spark_lingo/engine/lesson/lesson.dart';

void main() {
  group('choice options', () {
    const right = 'Everyone was satisfied.';
    const others = ['How did you know?', 'Tom was not pleased.', 'I have not met Tom yet.', 'I like it.', 'Go.'];

    test('hold the right answer and three other translations', () {
      final options = choiceOptions(right, others, seed: 'tr-en/1');
      expect(options, hasLength(4));
      expect(options, contains(right));
      expect(options.where(others.contains), hasLength(3));
    });

    test('are the same for the same seed and differ across seeds', () {
      expect(choiceOptions(right, others, seed: 'a'), choiceOptions(right, others, seed: 'a'));
      final orders = {for (var i = 0; i < 20; i++) choiceOptions(right, others, seed: 's$i').join('|')};
      expect(orders.length, greaterThan(1));
    });

    test('put the right answer in every position over many seeds', () {
      final places = {for (var i = 0; i < 200; i++) choiceOptions(right, others, seed: 'p$i').indexOf(right)};
      expect(places, {0, 1, 2, 3});
    });

    test('never repeat an option or offer the answer twice in other words', () {
      final options = choiceOptions(right, [...others, right, 'everyone was satisfied', others.first], seed: 'x', lang: 'en');
      expect(options.toSet(), hasLength(options.length));
      expect(options.where((o) => sameText(o, right, 'en')), hasLength(1));
    });

    test('offer fewer options when the unit has fewer other sentences', () {
      expect(choiceOptions(right, ['Go.'], seed: 'x'), unorderedEquals([right, 'Go.']));
      expect(choiceOptions(right, const [], seed: 'x'), [right]);
    });
  });

  group('tiles', () {
    const words = ['Tom', 'memnun', 'değildi'];

    test('are exactly the sentence words, shuffled', () {
      final tiles = shuffledTiles(words, seed: 'tr-en/5');
      expect(tiles, unorderedEquals(words));
      expect(tiles, isNot(orderedEquals(words)));
    });

    test('are the same for the same seed', () {
      expect(shuffledTiles(words, seed: 'k'), shuffledTiles(words, seed: 'k'));
    });

    test('a single word or identical words cannot be out of order', () {
      expect(shuffledTiles(['Gel'], seed: 'k'), ['Gel']);
      expect(shuffledTiles(['evet', 'evet'], seed: 'k'), ['evet', 'evet']);
    });

    group('of a one-word sentence', () {
      const unit = [
        ['Merhaba'], ['Selam'], ['İyi', 'akşamlar'], ['İyi', 'geceler'], ['Çok', 'teşekkür', 'ederim'], //
        ['Benim', 'adım', 'Tom'], ['Senin', 'adın', 'ne'], ['Selam', 'Tom'],
      ];
      List<String> wrong(String right, {List<List<String>> peers = unit, String seed = 'k'}) =>
          wrongTiles(right, peers, seed: seed, lang: 'tr');

      test('are three first words of longer sentences, so a capital letter gives nothing away', () {
        for (var i = 0; i < 50; i++) {
          final tiles = wrong('Merhaba', seed: 's$i');
          expect(tiles, hasLength(3));
          expect(tiles.toSet(), hasLength(3), reason: 'İyi starts two sentences');
          expect(['İyi', 'Çok', 'Benim', 'Senin'], containsAll(tiles));
        }
      });

      test('never offer a word that is a whole sentence: it could be a right answer too', () {
        for (var i = 0; i < 50; i++) {
          expect(wrong('Merhaba', seed: 's$i'), isNot(contains('Selam')), reason: 'Selam also means hello');
        }
      });

      test('never repeat the answer, however it is written', () {
        expect(wrong('İyi', peers: [['İYİ', 'akşamlar'], ['Çok', 'iyi']]), ['Çok']);
      });

      test('are the same for the same seed, and fewer when the unit has fewer', () {
        expect(wrong('Merhaba'), wrong('Merhaba'));
        expect(wrong('Merhaba', peers: [['Çok', 'iyi']]), ['Çok']);
        expect(wrong('Merhaba', peers: const []), isEmpty);
      });
    });

    test('words of a sentence leave punctuation out', () {
      expect(tileWords(['Herkes', 'memnundu', '.']), ['Herkes', 'memnundu']);
      expect(tileWords(['Nasıl', 'bildin', '?']), ['Nasıl', 'bildin']);
      expect(tileWords(["Tom'la", 'henüz', 'tanışmadım', '.']), ["Tom'la", 'henüz', 'tanışmadım']);
    });
  });

  group('locating the first wrong word', () {
    const target = "Tom'la henüz tanışmadım.";

    test('a right answer has no wrong word, whatever its case and punctuation', () {
      expect(firstWrongWord(["tom'la", 'Henüz', 'tanışmadım'], target, 'tr'), isNull);
      expect(firstWrongWord(['TOM’LA', 'HENÜZ', 'TANIŞMADIM'], target, 'tr'), isNull);
    });

    test('marks the first word that differs', () {
      expect(firstWrongWord(["Tom'la", 'tanışmadım', 'henüz'], target, 'tr'), 1);
      expect(firstWrongWord(['Tom', 'henüz', 'tanışmadım'], target, 'tr'), 0);
    });

    test('a missing word is marked where it should start', () {
      expect(firstWrongWord(["Tom'la", 'henüz'], target, 'tr'), 2);
    });

    test('an extra word is marked', () {
      expect(firstWrongWord(["Tom'la", 'henüz', 'tanışmadım', 'ben'], target, 'tr'), 3);
    });

    test('accents count (spec 2026-12-15 answer matching)', () {
      expect(firstWrongWord(["Tom'la", 'henuz', 'tanışmadım'], target, 'tr'), 1);
    });
  });

  test('the wrong word is counted in the answer words, not folded pieces', () {
    // From the real course: one tile folds into several words.
    const target = "2.30'a kadar sana vereceğim.";
    expect(firstWrongWord(["2.30'a", 'sana', 'kadar', 'vereceğim'], target, 'tr'), 1);
    expect(firstWrongWord(["2.30'a", 'kadar', 'sana', 'vereceğim'], target, 'tr'), isNull);
    // A stray mark folds to nothing and shifts nothing.
    expect(firstWrongWord(['Nasıl', '?', 'bildn'], 'Nasıl bildin?', 'tr'), 2);
    expect(firstWrongWord(['Nasıl'], 'Nasıl bildin?', 'tr'), 1);
  });

  test('the shuffle is pinned, so every device and browser gets the same order', () {
    expect(shuffledTiles(['a', 'b', 'c', 'd', 'e'], seed: 'tr-en/1'), ['e', 'b', 'c', 'a', 'd']);
  });
}
