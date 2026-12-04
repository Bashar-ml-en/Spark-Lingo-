import 'package:material_ui/material_ui.dart';

import 'tokens.dart';

/// Gives widgets the Airmail paper of the current theme.
class Airmail extends ThemeExtension<Airmail> {
  const Airmail({required this.palette, required this.accent});

  final AirmailPalette palette;

  /// The course accent: only for the main action and the stamp.
  final Color accent;

  static Airmail of(BuildContext context) => Theme.of(context).extension<Airmail>()!;

  @override
  Airmail copyWith({AirmailPalette? palette, Color? accent}) =>
      Airmail(palette: palette ?? this.palette, accent: accent ?? this.accent);

  @override
  Airmail lerp(Airmail? other, double t) => t < 0.5 ? this : (other ?? this);
}

/// The web app's faces: Plus Jakarta Sans for text, Bricolage Grotesque for display.
const bodyFont = 'PlusJakartaSans';
const displayFont = 'BricolageGrotesque';

/// Variable fonts follow the `wght` axis, so each weight is set explicitly.
TextStyle withWeight(TextStyle s) {
  final w = (s.fontWeight ?? FontWeight.w400).value.toDouble();
  return s.copyWith(fontVariations: [FontVariation('wght', w)]);
}

TextTheme _brandText(TextTheme t) {
  TextStyle display(TextStyle? s) =>
      withWeight((s ?? const TextStyle()).copyWith(fontFamily: displayFont, fontWeight: FontWeight.w700, letterSpacing: -0.4));
  TextStyle body(TextStyle? s) => withWeight(s ?? const TextStyle());
  return t.copyWith(
    displayLarge: display(t.displayLarge),
    displayMedium: display(t.displayMedium),
    displaySmall: display(t.displaySmall),
    headlineLarge: display(t.headlineLarge),
    headlineMedium: display(t.headlineMedium),
    headlineSmall: display(t.headlineSmall),
    titleLarge: display(t.titleLarge),
    titleMedium: body(t.titleMedium),
    titleSmall: body(t.titleSmall),
    bodyLarge: body(t.bodyLarge),
    bodyMedium: body(t.bodyMedium),
    bodySmall: body(t.bodySmall),
    labelLarge: body(t.labelLarge),
    labelMedium: body(t.labelMedium),
    labelSmall: body(t.labelSmall),
  );
}

/// Builds the light or dark theme for the course [lang].
ThemeData airmailTheme({required bool dark, String lang = 'en'}) {
  final p = dark ? AirmailPalette.dark : AirmailPalette.light;
  final accent = accentFor(lang, dark: dark);
  final onAccent = dark ? p.envelope : const Color(0xFFFFFFFF);
  final scheme = ColorScheme(
    brightness: dark ? Brightness.dark : Brightness.light,
    primary: accent,
    onPrimary: onAccent,
    secondary: p.airmailBlue,
    onSecondary: onAccent,
    error: p.bad,
    onError: onAccent,
    surface: p.letter,
    onSurface: p.ink,
    onSurfaceVariant: p.ink2,
    outline: p.line,
    outlineVariant: p.line,
  );
  // Square corners and hairlines; no shadows anywhere.
  const square = RoundedRectangleBorder(borderRadius: BorderRadius.zero);
  final base = ThemeData(
    useMaterial3: true,
    fontFamily: bodyFont,
    colorScheme: scheme,
    scaffoldBackgroundColor: p.envelope,
    dividerColor: p.line,
    shadowColor: const Color(0x00000000),
    splashFactory: NoSplash.splashFactory,
    extensions: [Airmail(palette: p, accent: accent)],
  );
  return base.copyWith(
    textTheme: _brandText(base.textTheme.apply(bodyColor: p.ink, displayColor: p.ink)),
    cardTheme: CardThemeData(
      color: p.letter,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: square.copyWith(side: BorderSide(color: p.line)),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(48, 48),
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(6))),
        textStyle: withWeight(const TextStyle(fontFamily: bodyFont, fontWeight: FontWeight.w700)),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: p.letter,
      elevation: 0,
      indicatorColor: accent.withValues(alpha: 0.12),
      indicatorShape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(6))),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (s) => withWeight(TextStyle(
          fontFamily: bodyFont,
          color: s.contains(WidgetState.selected) ? p.ink : p.ink3,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        )),
      ),
      iconTheme: WidgetStateProperty.resolveWith(
        (s) => IconThemeData(color: s.contains(WidgetState.selected) ? accent : p.ink2),
      ),
    ),
    navigationRailTheme: NavigationRailThemeData(
      backgroundColor: p.letter,
      elevation: 0,
      indicatorColor: accent.withValues(alpha: 0.12),
      indicatorShape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(6))),
      selectedIconTheme: IconThemeData(color: accent),
      unselectedIconTheme: IconThemeData(color: p.ink2),
      selectedLabelTextStyle: withWeight(TextStyle(fontFamily: bodyFont, color: p.ink, fontSize: 15, fontWeight: FontWeight.w600)),
      unselectedLabelTextStyle: withWeight(TextStyle(fontFamily: bodyFont, color: p.ink3, fontSize: 15, fontWeight: FontWeight.w600)),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: p.envelope,
      foregroundColor: p.ink,
      elevation: 0,
      scrolledUnderElevation: 0,
      surfaceTintColor: const Color(0x00000000),
    ),
  );
}
