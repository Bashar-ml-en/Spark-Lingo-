// The one way the engine cuts a sentence into words, in every language.
//
// Spaced languages use the word rule in text.dart. Japanese, Chinese and Thai
// use assets/tokens/<code>.json (written by scripts/build_tokens.mjs with
// Intl.Segmenter, as the web app cuts them). Text that is not in that file,
// such as a sentence the learner saved from a correction, is cut with every word
// the file knows as the dictionary.

import 'text.dart';

class WordCutter {
  WordCutter._(this.code, this._stored, this._dictionary);

  /// A cutter for a spaced language; it needs no stored tokens.
  factory WordCutter.spaced(String code) {
    if (unspaced.contains(code)) throw ArgumentError.value(code, 'code', 'needs its token file');
    return WordCutter._(code, const {}, null);
  }

  /// A cutter for ja, zh or th from its token file.
  factory WordCutter.fromJson(Map<String, Object?> json) {
    final code = json['code']! as String;
    final stored = {
      for (final e in (json['tokens']! as Map).entries) e.key as String: List<String>.unmodifiable((e.value as List).cast<String>()),
    };
    return WordCutter._(code, stored, Dictionary([for (final words in stored.values) ...words]));
  }

  final String code;
  final Map<String, List<String>> _stored;
  final Dictionary? _dictionary;

  /// Whether [text] was cut by Intl.Segmenter (true for every course sentence).
  bool knows(String text) => !unspaced.contains(code) || _stored.containsKey(text);

  /// The words of [text], punctuation removed.
  List<String> of(String text) {
    if (!unspaced.contains(code)) return tokenize(text, code);
    return _stored[text] ?? _dictionary!.cut(text);
  }
}
