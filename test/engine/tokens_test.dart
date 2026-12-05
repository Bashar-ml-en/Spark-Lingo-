import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:spark_lingo/engine/text.dart';
import 'package:spark_lingo/engine/tokens.dart';

Map<String, Object?> _read(String path) => jsonDecode(File(path).readAsStringSync()) as Map<String, Object?>;

Iterable<String> _sentences(Map<String, Object?> file) sync* {
  for (final u in (file['units'] as List? ?? const [])) {
    for (final l in ((u as Map)['lessons'] as List? ?? const [])) {
      for (final c in ((l as Map)['cards'] as List? ?? const [])) {
        final t = (c as Map)['t'];
        if (t is String && t.isNotEmpty) yield t;
      }
    }
  }
}

void main() {
  for (final code in unspaced) {
    group(code, () {
      final file = _read('assets/tokens/$code.json');
      final stored = (file['tokens']! as Map).cast<String, Object?>();
      final cutter = WordCutter.fromJson(file);

      test('every course sentence and word-list entry has its tokens (run scripts/build_tokens.mjs if not)', () {
        final texts = <String>{..._sentences(_read('content/$code.json'))};
        for (final f in Directory('content/pairs').listSync().whereType<File>().where((f) => f.path.endsWith('-$code.json'))) {
          texts.addAll(_sentences(_read(f.path)));
        }
        texts.addAll([for (final t in texts) t.toLowerCase()]);
        for (final g in (_read('content/words/$code.json')['groups']! as List)) {
          for (final i in ((g as Map)['items'] as List)) {
            texts.add(((i as Map)['t'] as String).toLowerCase());
          }
        }
        final missing = [for (final t in texts) if (!stored.containsKey(t)) t];
        expect(missing, isEmpty);
        expect(texts.every(cutter.knows), isTrue);
      });

      test('stored tokens are pieces of their text, in order', () {
        for (final MapEntry(key: text, value: words) in stored.entries) {
          var at = 0;
          for (final w in (words! as List).cast<String>()) {
            final i = text.indexOf(w, at);
            expect(i, greaterThanOrEqualTo(0), reason: '"$w" in "$text"');
            at = i + w.length;
          }
        }
      });

      test('a sentence not in the file (from Sparky) is cut with the known words, mostly as the web cuts it', () {
        // Leave out every 10th sentence, cut it with the words of the rest,
        // and compare with Intl.Segmenter's cut.
        final keys = stored.keys.toList()..sort();
        final held = [for (var i = 0; i < keys.length; i += 10) keys[i]];
        final rest = {for (var i = 0; i < keys.length; i++) if (i % 10 != 0) keys[i]: stored[keys[i]]};
        final partial = WordCutter.fromJson({'code': code, 'tokens': rest});
        var same = 0;
        for (final t in held) {
          if (partial.of(t).join('|') == (stored[t]! as List).join('|')) same++;
        }
        final rate = same / held.length;
        // ignore: avoid_print
        print('$code: ${(rate * 100).toStringAsFixed(1)}% of ${held.length} unseen sentences cut exactly as Intl.Segmenter');
        // Measured on 2026-12-05: ja 69.7%, zh 68.8%, th 80.7%. A drop means the cut got worse.
        expect(rate, greaterThanOrEqualTo(const {'ja': 0.69, 'zh': 0.68, 'th': 0.80}[code]!));
      });
    });
  }

  test('known text uses the stored cut; spaced languages use the word rule', () {
    final ja = WordCutter.fromJson({
      'code': 'ja',
      'tokens': {
        'ここでタクシーを。': ['ここ', 'で', 'タクシー', 'を'],
      },
    });
    expect(ja.of('ここでタクシーを。'), ['ここ', 'で', 'タクシー', 'を']);
    expect(ja.of('タクシーはここ'), ['タクシー', 'は', 'ここ']);
    expect(WordCutter.spaced('es').of('¡Hola, Ana!'), ['Hola', 'Ana']);
    expect(() => WordCutter.spaced('th'), throwsArgumentError);
  });
}
