/// One normalisation for comparing text, the same steps as the content build
/// (tool/content/spark_content/fold.py); both are checked against one golden
/// table. Only for comparing (a typed answer with a sentence); stored
/// sentence text is never folded or changed.
library;

import 'fold_tables.g.dart';

/// [text] folded for comparison in language [lang] (the app's two-letter code).
String fold(String text, String lang) {
  var s = _compose(text);
  s = _mapEach(s, apostrophes, "'");
  s = _mapEach(s, hyphens, '-');
  if (lang == 'tr') s = s.replaceAll('I', '\u0131');
  // Dotted capital I lowercases to one character on the Dart VM but to two in
  // JavaScript and Python, so it is mapped before lowercasing, for every language.
  s = s.replaceAll('\u0130', 'i');
  s = s.toLowerCase();
  if (lang == 'ru') s = s.replaceAll('\u0451', '\u0435');
  if (lang == 'de') s = s.replaceAll('\u00df', 'ss');
  s = _mapEach(s, punctuation, ' ');
  s = _mapEach(s, whitespace, ' ');
  return s.split(' ').where((w) => w.isNotEmpty).join(' ');
}

String _mapEach(String s, String chars, String to) {
  for (final c in chars.runes) {
    s = s.replaceAll(String.fromCharCode(c), to);
  }
  return s;
}

/// Joins a letter and a following combining mark into one letter where
/// Unicode has one (canonical composition for the launch languages' letters).
String _compose(String text) {
  final out = <int>[];
  for (final r in text.runes) {
    if (out.isNotEmpty && combiningMarks.contains(r)) {
      final composed = composeTable[out.last * 0x110000 + r];
      if (composed != null) {
        out[out.length - 1] = composed;
        continue;
      }
    }
    out.add(r);
  }
  return String.fromCharCodes(out);
}
