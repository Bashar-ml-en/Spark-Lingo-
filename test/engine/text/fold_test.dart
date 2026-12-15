import 'package:flutter_test/flutter_test.dart';
import 'package:spark_lingo/engine/text/fold.dart';

import 'fold_golden.g.dart';

void main() {
  test('the golden table shared with the content build', () {
    for (final (lang, given, want) in foldGolden) {
      expect(fold(given, lang), want, reason: '$lang: $given');
    }
  });

  test('folding a folded text changes nothing', () {
    for (final (lang, _, want) in foldGolden) {
      expect(fold(want, lang), want, reason: '$lang: $want');
    }
  });

  test('Turkish i is folded only for Turkish', () {
    expect(fold('IRMAK', 'tr'), 'ırmak');
    expect(fold('IRMAK', 'en'), 'irmak');
  });
}
