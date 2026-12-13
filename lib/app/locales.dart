// The interface's locales. Flutter's own text (back-button labels, screen
// reader hints, text direction) follows the learner's interface language.

import 'dart:ui' show Locale;

import '../engine/model/interface_languages.dart';

export '../engine/model/interface_languages.dart';

final supportedLocales = [for (final c in interfaceLanguages) Locale(c)];
