// The interface's locales. Flutter's own text (back-button labels, screen
// reader hints, text direction) follows the learner's interface language.

import 'dart:ui' show Locale;

/// The 11 interface languages in docs/SPEC.md: English and the 10 launch languages.
const interfaceLanguages = ['en', 'es', 'pt', 'fr', 'it', 'de', 'id', 'nl', 'tr', 'sv', 'ru'];

final supportedLocales = [for (final c in interfaceLanguages) Locale(c)];
