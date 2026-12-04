// Airmail design tokens, carried over from app/styles.css and app/theme.js.
// Keep the two in step until the web app is removed.
import 'dart:math' as math;
import 'dart:ui' show Color;

/// The paper and ink of one theme (light or dark).
class AirmailPalette {
  const AirmailPalette({
    required this.envelope,
    required this.envelopeDeep,
    required this.letter,
    required this.line,
    required this.ink,
    required this.ink2,
    required this.ink3,
    required this.airmailRed,
    required this.airmailBlue,
    required this.good,
    required this.goodSoft,
    required this.bad,
    required this.badSoft,
  });

  /// The ground behind every sheet.
  final Color envelope;
  final Color envelopeDeep;

  /// A letter sheet: the lightest surface.
  final Color letter;

  /// 1 px hairlines and ruled lines.
  final Color line;
  final Color ink;
  final Color ink2;
  final Color ink3;
  final Color airmailRed;
  final Color airmailBlue;
  final Color good;
  final Color goodSoft;
  final Color bad;
  final Color badSoft;

  static const light = AirmailPalette(
    envelope: Color(0xFFF4EFE4),
    envelopeDeep: Color(0xFFE9E2D2),
    letter: Color(0xFFFBF8F1),
    line: Color(0xFFD6CDBB),
    ink: Color(0xFF22252E),
    ink2: Color(0xFF514E47),
    ink3: Color(0xFF5F5B52),
    airmailRed: Color(0xFFC8323C),
    airmailBlue: Color(0xFF1F4E9C),
    good: Color(0xFF1E7B4F),
    goodSoft: Color(0xFFE5F4EC),
    bad: Color(0xFFC2362B),
    badSoft: Color(0xFFFBEAE8),
  );

  static const dark = AirmailPalette(
    envelope: Color(0xFF15171D),
    envelopeDeep: Color(0xFF1C1F27),
    letter: Color(0xFF1F222B),
    line: Color(0xFF353946),
    ink: Color(0xFFEFEADF),
    ink2: Color(0xFFC3BDB1),
    ink3: Color(0xFFAAA498),
    airmailRed: Color(0xFFE0626A),
    airmailBlue: Color(0xFF7D9FE0),
    good: Color(0xFF5FCF96),
    goodSoft: Color(0xFF14301F),
    bad: Color(0xFFFF8F86),
    badSoft: Color(0xFF3A1B1A),
  );
}

/// One culturally grounded accent per course (app/theme.js ACCENTS).
/// Every accent reaches WCAG AA (4.5:1) on the light letter; the dark
/// variant is lightened until it does on the dark letter (test/design_test.dart).
const Map<String, Color> courseAccents = {
  'es': Color(0xFFB54708),
  'fr': Color(0xFF2F55C4),
  'de': Color(0xFF8A5A00),
  'it': Color(0xFF0E7490),
  'pt': Color(0xFF9A5B00),
  'ar': Color(0xFF0F766E),
  'ja': Color(0xFFC2410C),
  'zh': Color(0xFFA3122F),
  'ko': Color(0xFF1D4ED8),
  'ru': Color(0xFF3F4FA0),
  'hi': Color(0xFFAC4F08),
  'th': Color(0xFF8A6100),
  'ms': Color(0xFF1F5FA8),
  'tl': Color(0xFF2549B8),
  'en': Color(0xFF334155),
};

/// The language's own name in its own script (Learn hero typography).
const Map<String, String> scriptNames = {
  'es': 'Español', 'fr': 'Français', 'de': 'Deutsch', 'it': 'Italiano',
  'pt': 'Português', 'ar': 'العربية', 'ja': '日本語', 'zh': '中文',
  'ko': '한국어', 'ru': 'Русский', 'hi': 'हिन्दी', 'th': 'ไทย',
  'ms': 'Melayu', 'tl': 'Tagalog', 'en': 'English',
};

double _channel(double v) =>
    v <= 0.03928 ? v / 12.92 : math.pow((v + 0.055) / 1.055, 2.4).toDouble();

double _luminance(Color c) =>
    0.2126 * _channel(c.r) + 0.7152 * _channel(c.g) + 0.0722 * _channel(c.b);

/// WCAG contrast ratio between two opaque colours.
double contrast(Color a, Color b) {
  final la = _luminance(a), lb = _luminance(b);
  final hi = math.max(la, lb), lo = math.min(la, lb);
  return (hi + 0.05) / (lo + 0.05);
}

int _to8(double v) => (v * 255).round().clamp(0, 255);

/// Mix toward white in 2% steps until [hex] reaches [target] on [surface]
/// (the same walk as lightenFor in app/theme.js, rounded to 8-bit channels).
Color lightenFor(Color hex, {Color? surface, double target = 4.5}) {
  final s = surface ?? AirmailPalette.dark.letter;
  final base = [_to8(hex.r), _to8(hex.g), _to8(hex.b)];
  for (var i = 0; i <= 50; i++) {
    final t = i * 0.02;
    final m = base.map((v) => (v + (255 - v) * t).round()).toList();
    final mixed = Color.fromARGB(255, m[0], m[1], m[2]);
    if (contrast(mixed, s) >= target) return mixed;
  }
  return const Color(0xFFFFFFFF);
}

/// The course accent for a theme; unknown codes fall back to English.
Color accentFor(String code, {bool dark = false}) {
  final base = courseAccents[code] ?? courseAccents['en']!;
  return dark ? lightenFor(base) : base;
}

/// Layout: one 760 px reading column; side rail from 960 px (as app/styles.css).
const double contentMaxWidth = 760;
const double wideBreakpoint = 960;

/// Spacing scale (4/8 rhythm), as --space-* in the web app.
abstract final class Space {
  static const double s1 = 4, s2 = 8, s3 = 12, s4 = 16, s5 = 24, s6 = 32;
}

/// Motion: quiet chrome stays at or under 300 ms.
abstract final class Motion {
  static const press = Duration(milliseconds: 100);
  static const ui = Duration(milliseconds: 180);
  static const panel = Duration(milliseconds: 240);
  static const page = Duration(milliseconds: 280);
}
