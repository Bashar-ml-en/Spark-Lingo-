import 'package:flutter_test/flutter_test.dart';
import 'package:spark_lingo/engine/pairs.dart';

import 'fixtures.dart';

void main() {
  final f = fixture('pairs.json');

  test('course keys, files and pairs match for all 225 combinations', () {
    final keys = (f['keys']! as List).cast<Map<String, Object?>>();
    final codes = {for (final k in keys) k['native']! as String}.toList();
    expect(keys.length, 225);
    for (final k in keys) {
      final n = k['native']! as String, t = k['target']! as String;
      expect([courseKey(n, t), courseUrl(n, t), isPair(n, t, codes)], [k['key'], k['url'], k['isPair']], reason: '$n-$t');
    }
    expect([courseKey(null, 'es'), courseKey('en', '')], f['nulls']);
  });

  test('saved course keys are read back to the same pair', () {
    for (final p in (f['parsed']! as List).cast<Map<String, Object?>>()) {
      final got = parseKey(p['key']! as String);
      expect([got.target, got.native], [p['target'], p['native']]);
    }
  });

  test('letter meanings are hidden from other native languages', () {
    final letters = (f['letters']! as Map).cast<String, Object?>();
    for (final c in (f['lettersFor']! as List).cast<Map<String, Object?>>()) {
      expect(sameJson(lettersFor(letters, c['native']! as String), c['out']), isTrue, reason: '${c['native']}');
    }
  });

  test('an unknown target still gives a course, as on the web', () {
    final catalog = {
      'languages': [
        {'code': 'en', 'locale': 'en-US', 'dir': 'ltr'},
      ],
    };
    final course = makeCourse(catalog, 'en', 'xx', null);
    expect([course['key'], course['native'], course['units']], ['xx', 'en', []]);
  });
}
