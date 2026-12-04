// The app's own text in the learner's language (port of app/i18n.js).
//
// The English text is the key, so missing text always falls back to English.
//   strings.tr('Text {name}', {'name': name})
// Course sentences, words, letters and the Explore guides never go through
// here. Translations live in content/ui/<code>.json, shared with the web app.
import 'dart:convert';

import 'package:flutter/services.dart' show AssetBundle, rootBundle;

/// Interface languages with a translation file (English is the key itself).
const uiLanguages = ['ar', 'de', 'es', 'fr', 'hi', 'it', 'ja', 'ko', 'ms', 'pt', 'ru', 'th', 'tl', 'zh'];

class UiStrings {
  const UiStrings({this.code = 'en', this.rtl = false, this.strings = const {}});

  final String code;
  final bool rtl;
  final Map<String, Object?> strings;

  static const english = UiStrings();

  /// Parses a content/ui/<code>.json document.
  factory UiStrings.fromJson(Map<String, Object?> json) => UiStrings(
        code: json['code'] as String? ?? 'en',
        rtl: json['dir'] == 'rtl' || json['code'] == 'ar',
        strings: (json['strings'] as Map?)?.cast<String, Object?>() ?? const {},
      );

  /// Loads the strings for [code]; English (no file) for anything else.
  static Future<UiStrings> load(String code, {AssetBundle? bundle}) async {
    if (!uiLanguages.contains(code)) return english;
    final raw = await (bundle ?? rootBundle).loadString('content/ui/$code.json');
    return UiStrings.fromJson(jsonDecode(raw) as Map<String, Object?>);
  }

  /// Translates [text] and fills its {placeholders} from [vars].
  String tr(String text, [Map<String, Object> vars = const {}]) {
    final s = strings[text];
    return _fill(s is String ? s : text, vars);
  }

  // Names and numbers inside a right-to-left sentence keep their own direction.
  String _isolate(Object v) => rtl ? '\u2068$v\u2069' : '$v';

  String _fill(String text, Map<String, Object> vars) => text.replaceAllMapped(
        RegExp(r'\{(\w+)\}'),
        (m) => vars.containsKey(m[1]) ? _isolate(vars[m[1]]!) : m[0]!,
      );
}
