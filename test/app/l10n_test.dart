// Every interface string exists in all 11 interface languages, with the same
// placeholders, and none is unused (CLAUDE.md rules; docs/SPEC.md section 1).
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:spark_lingo/app/locales.dart';
import 'package:spark_lingo/l10n/app_localizations.dart';

Map<String, Object?> _arb(String code) =>
    jsonDecode(File('lib/l10n/app_$code.arb').readAsStringSync()) as Map<String, Object?>;

Set<String> _keys(Map<String, Object?> arb) => {
  for (final k in arb.keys)
    if (!k.startsWith('@')) k,
};

/// Argument names only: `{name}` or `{name, plural|select, ...}`. A branch
/// body such as `one{Satz}` or `male{er}` follows its key directly, so a `{`
/// right after a letter or digit is never a placeholder.
Set<String> _placeholders(Object? message) => {
  for (final m in RegExp(r'(?<![\w])\{\s*(\w+)\s*[,}]').allMatches('$message')) m[1]!,
};

void main() {
  final template = _arb('en');

  test('placeholder check sees arguments, not plural or select branches', () {
    expect(_placeholders('{count, plural, one{Satz} other{{count} Sätze}}'), {'count'});
    expect(_placeholders('{who, select, male{er} other{sie}} sagt {word}'), {'who', 'word'});
  });

  test('one ARB file per interface language, and no others', () {
    final files = Directory('lib/l10n').listSync().map((f) => f.uri.pathSegments.last).where((n) => n.endsWith('.arb'));
    expect({for (final n in files) n.substring(4, n.length - 4)}, interfaceLanguages.toSet());
    expect({for (final l in AppLocalizations.supportedLocales) l.languageCode}, interfaceLanguages.toSet());
  });

  test('every string is in every language, with the same placeholders', () {
    for (final code in interfaceLanguages) {
      final arb = _arb(code);
      expect(arb['@@locale'], code);
      expect(_keys(arb), _keys(template), reason: code);
      for (final k in _keys(template)) {
        expect(_placeholders(arb[k]), _placeholders(template[k]), reason: '$code: $k');
        expect('${arb[k]}'.trim(), isNotEmpty, reason: '$code: $k');
      }
    }
  });

  test('every string in the template is described for translators', () {
    for (final k in _keys(template)) {
      final meta = template['@$k'] as Map<String, Object?>?;
      expect(meta?['description'], isA<String>(), reason: k);
    }
  });

  test('Russian plurals give one, few, many and other', () {
    final ru = _arb('ru');
    for (final k in _keys(ru)) {
      final message = '${ru[k]}';
      if (!message.contains(', plural,')) continue;
      for (final form in ['one{', 'few{', 'many{', 'other{']) {
        expect(message, contains(form), reason: 'ru: $k');
      }
    }
  });

  test('no string is unused', () {
    final code = [
      for (final f in Directory('lib').listSync(recursive: true).whereType<File>())
        if (f.path.endsWith('.dart') && !f.path.startsWith('lib/l10n/')) f.readAsStringSync(),
    ].join('\n');
    for (final k in _keys(template)) {
      expect(code, contains('.$k'), reason: '$k is not used in lib/');
    }
  });
}
