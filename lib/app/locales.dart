// The interface's locales. Flutter's own text (back-button labels, screen
// reader hints, text direction) follows the learner's interface language.

import 'dart:ui' show Locale;

import '../data/ui_strings.dart' show uiLanguages;

/// Chinese in the app is Simplified (zh-CN), so its glyphs are the mainland forms.
Locale interfaceLocale(String code) =>
    code == 'zh' ? const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hans', countryCode: 'CN') : Locale(code);

/// English plus every language with a translation file: the 15 languages.
final supportedLocales = [interfaceLocale('en'), for (final c in uiLanguages) interfaceLocale(c)];
