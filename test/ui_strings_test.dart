// Every interface string the Flutter app uses exists in all 14 translations,
// with the same {placeholders} as the English key (the check_ui rule).
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:spark_lingo/app/router.dart';
import 'package:spark_lingo/data/ui_strings.dart';

Set<String> placeholders(String s) => RegExp(r'\{(\w+)\}').allMatches(s).map((m) => m[1]!).toSet();

/// String literals passed to tr(...) in lib/, plus the tab labels.
Set<String> usedKeys() {
  final keys = <String>{for (final t in AppTab.values) t.label};
  final call = RegExp(r'''\.tr\(\s*(?:'((?:[^'\\]|\\.)*)'|"((?:[^"\\]|\\.)*)")''');
  for (final f in Directory('lib').listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.dart'))) {
    // Comments only describe tr(); they are not interface text.
    final code = f.readAsStringSync().replaceAll(RegExp(r'^\s*//.*$', multiLine: true), '');
    for (final m in call.allMatches(code)) {
      keys.add((m[1] ?? m[2]!).replaceAll(r"\'", "'").replaceAll(r'\"', '"'));
    }
  }
  return keys;
}

void main() {
  final used = usedKeys();

  test('the app uses at least the five tab labels', () {
    expect(used, containsAll(['Learn', 'Practice', 'Sparky', 'Explore', 'Profile']));
  });

  for (final code in uiLanguages) {
    test('$code has every string the app uses, with matching placeholders', () {
      final json = jsonDecode(File('content/ui/$code.json').readAsStringSync()) as Map<String, Object?>;
      expect(json['code'], code);
      final strings = (json['strings'] as Map).cast<String, Object?>();
      final missing = [for (final k in used) if (!strings.containsKey(k)) k];
      expect(missing, isEmpty, reason: 'missing in $code');
      for (final k in used) {
        final v = strings[k];
        if (v is String) expect(placeholders(v), placeholders(k), reason: '$code: $k');
      }
    });
  }

  test('tr fills placeholders and falls back to English', () {
    const ui = UiStrings(code: 'es', strings: {'Sound {n}': 'Sonido {n}'});
    expect(ui.tr('Sound {n}', {'n': 3}), 'Sonido 3');
    expect(ui.tr('Not translated {x}', {'x': 'y'}), 'Not translated y');
  });

  test('right-to-left text isolates inserted values', () {
    const ui = UiStrings(code: 'ar', rtl: true, strings: {'Sound {n}': 'صوت {n}'});
    expect(ui.tr('Sound {n}', {'n': 3}), 'صوت \u20683\u2069');
  });
}
