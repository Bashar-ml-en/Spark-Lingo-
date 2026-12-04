import 'package:flutter_test/flutter_test.dart';
import 'dart:ui' show Color;
import 'package:spark_lingo/design/tokens.dart';

String hex(Color c) =>
    '#${[c.r, c.g, c.b].map((v) => (v * 255).round().toRadixString(16).padLeft(2, '0')).join().toUpperCase()}';

void main() {
  test('every course accent reaches AA (4.5:1) on the light letter', () {
    for (final MapEntry(:key, :value) in courseAccents.entries) {
      expect(contrast(value, AirmailPalette.light.letter), greaterThanOrEqualTo(4.5), reason: key);
    }
  });

  test('every dark accent reaches AA on the dark letter', () {
    for (final code in courseAccents.keys) {
      expect(contrast(accentFor(code, dark: true), AirmailPalette.dark.letter), greaterThanOrEqualTo(4.5), reason: code);
    }
  });

  // Expected values produced by app/theme.js accentFor(code, true), so the
  // Flutter app shows exactly the colours testers know from the web app.
  test('dark accents match the web app exactly', () {
    const fromJs = {
      'es': '#C77343', 'fr': '#6D88D6', 'de': '#A88542', 'it': '#4393A8', 'pt': '#B2823D',
      'ar': '#499791', 'ja': '#D16F46', 'zh': '#C87182', 'ko': '#6587E4', 'ru': '#7C87BE',
      'hi': '#C07943', 'th': '#A6873D', 'ms': '#5E8CC0', 'tl': '#6F87D0', 'en': '#818996',
    };
    for (final MapEntry(:key, :value) in fromJs.entries) {
      expect(hex(accentFor(key, dark: true)), value, reason: key);
    }
  });

  test('ink reaches AA on the letter in both themes', () {
    for (final p in [AirmailPalette.light, AirmailPalette.dark]) {
      expect(contrast(p.ink, p.letter), greaterThanOrEqualTo(4.5));
      expect(contrast(p.ink2, p.letter), greaterThanOrEqualTo(4.5));
      expect(contrast(p.ink3, p.letter), greaterThanOrEqualTo(4.5));
    }
  });

  test('unknown course codes fall back to English', () {
    expect(accentFor('xx'), courseAccents['en']);
  });
}
