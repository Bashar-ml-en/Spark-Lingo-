import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:spark_lingo/engine/keyboard.dart';

import 'fixtures.dart';

List<Map<String, Object?>> _list(Object? v) => (v! as List).cast<Map<String, Object?>>();

/// Every sentence of a course file, as the exporter read them.
List<String> _sentences(String code) {
  final file = File('content/$code.json');
  if (!file.existsSync()) return ['abc'];
  final units = (jsonDecode(file.readAsStringSync()) as Map)['units'] as List;
  return [
    for (final u in units)
      for (final l in (u as Map)['lessons'] as List)
        for (final c in (l as Map)['cards'] as List) (c as Map)['t'] as String,
  ];
}

void main() {
  final f = fixture('keyboard.json');

  test('Korean letters join into blocks and come apart as on the web', () {
    for (final t in _list(f['typing'])) {
      var text = t['start']! as String;
      final keys = (t['keys']! as List).cast<String>();
      final after = <String>[for (final k in keys) text = press(text, k, 'ko')];
      expect(after, t['after'], reason: '${t['start']} + $keys');
      final erased = <String>[];
      while (text.isNotEmpty) {
        erased.add(text = backspace(text));
      }
      expect(erased, t['erased'], reason: 'erasing ${t['after']}');
    }
    for (final o in _list(f['other'])) {
      expect(press(o['t']! as String, o['k']! as String, o['code']! as String), o['out']);
      expect(backspace('${o['t']}${o['k']}'), o['back']);
    }
    expect(backspace(''), '');
  });

  test('each course gets the web app\'s letter keys', () {
    for (final k in _list(f['keys'])) {
      final code = k['code']! as String;
      final got = keysFor(code, _sentences(code));
      expect(got, k['out'], reason: code);
      expect(got?.map(keyLabel).toList(), k['labels'], reason: code);
    }
  });
}
