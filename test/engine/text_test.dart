import 'package:flutter_test/flutter_test.dart';
import 'package:spark_lingo/engine/text.dart';

import 'fixtures.dart';

/// Intl.Segmenter splits these with its dictionary (the name 王明 becomes
/// 王 + 明); Dart keeps the name whole. One sentence in all 15 courses.
const segmenterDictionary = {'Ich heiße 王明.'};

void main() {
  final f = fixture('text.json');
  final languages = (f['languages']! as Map).cast<String, Map<String, Object?>>();
  List<List> rows(Map<String, Object?> l, String key) => (l[key]! as List).cast<List>();
  List<Map<String, Object?>> items(Map<String, Object?> l, String key) => (l[key]! as List).cast<Map<String, Object?>>();

  test('all 15 languages are in the fixtures', () => expect(languages.length, 15));

  for (final MapEntry(key: code, value: l) in languages.entries) {
    group(code, () {
      test('normalize and fold match on course sentences and meanings', () {
        for (final x in [...items(l, 'shown'), ...items(l, 'typed')]) {
          expect(normalize(x['s']! as String, code), x['n'], reason: '${x['s']}');
          expect(fold(x['s']! as String, code), x['f'], reason: '${x['s']}');
        }
      });

      test('typed answers get the same grade', () {
        for (final r in rows(l, 'grades')) {
          expect(gradeTyped(r[0] as String, r[1] as String, code), r[2], reason: '"${r[0]}" for "${r[1]}"');
        }
      });

      if (!unspaced.contains(code)) {
        test('words are cut as Intl.Segmenter cuts them', () {
          for (final x in items(l, 'shown')) {
            if (segmenterDictionary.contains(x['s'])) continue;
            expect(tokenize(x['s']! as String, code), x['k'], reason: '${x['s']}');
          }
        });

        test('speech is matched the same way', () {
          for (final r in rows(l, 'spoken')) {
            if (segmenterDictionary.contains(r[1])) continue;
            final got = spokenMatch(r[0] as String, (r[2] as List).cast<String>(), code);
            final want = (r[3] as Map).cast<String, Object?>();
            expect([got.hit, got.total], [want['hit'], want['total']], reason: '"${r[0]}" for "${r[1]}"');
          }
        });
      } else {
        // Unspaced speech is cut with the sentence's own words (tokensUsing),
        // where the web re-cuts the transcript with Intl.Segmenter. They agree
        // wherever the web gives full credit; where the web under-credits a
        // correctly spoken sentence (Thai "ราคา50เยน" scores 0 there), Dart
        // gives full credit. Scrambled speech may differ by a word or two.
        test('speech is matched on the same words, and a correct answer gets full credit', () {
          for (final r in rows(l, 'spoken')) {
            final tokens = (r[2] as List).cast<String>();
            final got = spokenMatch(r[0] as String, tokens, code);
            final want = (r[3] as Map).cast<String, Object?>();
            final why = '"${r[0]}" for "${r[1]}"';
            expect(got.total, want['total'], reason: why);
            expect(got.hit, inInclusiveRange(0, got.total), reason: why);
            final correct = r[0] == r[1] || r[0] == joinTokens(tokens, code).toLowerCase();
            if (correct || want['hit'] == want['total']) expect(got.hit, got.total, reason: why);
          }
        });
      }
    });
  }

  test('edit distance counts a swap as one slip', () {
    for (final r in (f['distances']! as List).cast<List>()) {
      expect(levenshtein(r[0] as String, r[1] as String), r[2], reason: '${r[0]} / ${r[1]}');
    }
  });

  test('a voicing mark stays on its kana', () {
    expect(tokenize('Ich mag \u304B\u3099', 'de'), ['Ich', 'mag', '\u304B\u3099']);
  });

  test('ja, zh and th must use their stored tokens', () {
    for (final code in unspaced) {
      expect(() => tokenize('\u3053\u3053', code), throwsArgumentError);
    }
  });
}
