import 'dart:ui' show PlatformDispatcher;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/ui_strings.dart';

/// The interface language: the device language when a translation exists,
/// otherwise English. (Onboarding will let the learner choose; see Step 3.)
final uiLanguageProvider = Provider<String>((ref) {
  final device = PlatformDispatcher.instance.locale.languageCode;
  final code = device == 'fil' ? 'tl' : device;
  return uiLanguages.contains(code) ? code : 'en';
});

/// The loaded interface strings for [uiLanguageProvider].
final uiStringsProvider = FutureProvider<UiStrings>((ref) => UiStrings.load(ref.watch(uiLanguageProvider)));

/// The course being learned. Saved progress decides this once the store is ported (Step 2).
final courseProvider = Provider<String>((ref) => 'en');
