import 'package:flutter_test/flutter_test.dart';
import 'package:spark_lingo/engine/exercise_rules.dart';
import 'package:spark_lingo/engine/random.dart';

import 'fixtures.dart';
import 'lessons_test.dart' show indexOf;

List<Map<String, Object?>> _list(Object? v) => (v! as List).cast<Map<String, Object?>>();

void main() {
  final f = fixture('rules.json');

  test('rounds and typed answers count as on the web', () {
    for (final r in _list(f['rounds'])) {
      expect(roundResult(r['ok']! as int, r['n']! as int), r['out'], reason: '$r');
    }
    for (final t in _list(f['typed'])) {
      expect(typedResult(t['g']! as String), t['out'], reason: '$t');
    }
  });

  test('spelling, finish it and fix it grade as on the web', () {
    for (final s in _list(f['spells'])) {
      expect(spellCorrect(s['mine']! as String, (s['answer']! as List).cast<String>(), s['code']! as String), s['out'], reason: '${s['code']} ${s['mine']}');
    }
    for (final g in _list(f['grades'])) {
      final code = g['code']! as String;
      final value = g['value']! as String;
      expect(finishItGrade(value, g['rest']! as String, g['whole']! as String, code), g['finish'], reason: '$code finish "$value"');
      expect(fixItGrade(value, g['shown']! as String, g['whole']! as String, code), g['fix'], reason: '$code fix "$value"');
    }
  });

  test('order by ear and the true-or-false sentence match the web', () {
    for (final o in _list(f['orders'])) {
      expect(orderScore(o['picked']! as List, o['heard']! as List), o['out'], reason: '$o');
    }
    for (final o in _list(f['others'])) {
      final code = o['code']! as String;
      final pool = indexOf(code).cards.values.take(30).toList();
      final card = pool.firstWhere((c) => c.id == o['card']);
      final got = otherSentence(pool.take(o['size']! as int), card, 'en', code, rng(o['seed']! as int));
      expect(got?.id, o['out'], reason: '$code ${o['card']} ${o['size']}');
    }
  });
}
