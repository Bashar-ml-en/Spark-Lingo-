// The "Seed packet" design (docs/SPEC.md, section 10): the colours, the type
// (Bitter, Golos Text) and the primary action.
import 'package:material_ui/material_ui.dart';

/// The four Seed packet colours for one brightness.
class SeedPacket {
  const SeedPacket._({
    required this.pine,
    required this.sage,
    required this.marigold,
    required this.umber,
  });

  /// The band at the top of each main screen.
  final Color pine;

  /// The ground behind everything else.
  final Color sage;

  /// The primary action and practised days.
  final Color marigold;

  /// Only to locate a word that needs another look. Mistakes are never red.
  final Color umber;

  static const light = SeedPacket._(
    pine: Color(0xFF24432F),
    sage: Color(0xFFE8EEE4),
    marigold: Color(0xFFD99A1A),
    umber: Color(0xFFB5651D),
  );

  static const dark = SeedPacket._(
    pine: Color(0xFF2D5A3D),
    sage: Color(0xFF16201A),
    marigold: Color(0xFFE9AD35),
    umber: Color(0xFFF0A35E),
  );

  static SeedPacket of(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? dark : light;
}

/// WCAG contrast ratio between two colours (1 to 21).
double contrast(Color a, Color b) {
  final (hi, lo) = a.computeLuminance() >= b.computeLuminance()
      ? (a.computeLuminance(), b.computeLuminance())
      : (b.computeLuminance(), a.computeLuminance());
  return (hi + 0.05) / (lo + 0.05);
}

/// Text on the pine band: 10.9:1 on light pine, 8.0:1 on dark pine.
const onPine = Color(0xFFFFFFFF);

/// Text and icons on marigold (the primary action): the dark sage, which
/// reaches AA contrast (6.8:1 and more) on marigold in both themes.
const onMarigold = Color(0xFF16201A);

/// Bitter (slab serif) for titles and large numbers; Golos Text for
/// everything else (spec 10). Both are bundled in assets/fonts.
const titleFont = 'Bitter';
const bodyFont = 'GolosText';

/// The app theme: platform controls coloured by the Seed packet, marigold for
/// the primary action, and the two bundled fonts.
/// With [still], pages change without moving.
ThemeData seedPacketTheme({required bool dark, bool still = false}) {
  final p = dark ? SeedPacket.dark : SeedPacket.light;
  final scheme =
      ColorScheme.fromSeed(
        seedColor: p.pine,
        brightness: dark ? Brightness.dark : Brightness.light,
      ).copyWith(
        surface: p.sage,
        secondary: p.marigold,
        onSecondary: onMarigold,
        tertiary: p.umber,
      );
  final base = ThemeData(colorScheme: scheme, fontFamily: bodyFont);
  TextStyle? title(TextStyle? s) => s?.copyWith(fontFamily: titleFont);
  final text = base.textTheme;
  return base.copyWith(
    scaffoldBackgroundColor: p.sage,
    pageTransitionsTheme: still
        ? PageTransitionsTheme(builders: {for (final p in TargetPlatform.values) p: const _NoTransition()})
        : null,
    textTheme: text.copyWith(
      displayLarge: title(text.displayLarge),
      displayMedium: title(text.displayMedium),
      displaySmall: title(text.displaySmall),
      headlineLarge: title(text.headlineLarge),
      headlineMedium: title(text.headlineMedium),
      headlineSmall: title(text.headlineSmall),
      titleLarge: title(text.titleLarge),
      // Nothing under 13 px: the credit line is a licence credit (spec 11).
      bodySmall: text.bodySmall?.copyWith(fontSize: 13),
    ),
    // Tab labels: never under 13 px (spec 11).
    navigationBarTheme: NavigationBarThemeData(
      labelTextStyle: WidgetStatePropertyAll(
        text.labelMedium?.copyWith(fontSize: 13, fontFamily: bodyFont),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(minimumSize: const Size(64, 48)),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: p.marigold,
        foregroundColor: onMarigold,
        minimumSize: const Size(64, 48),
        textStyle: const TextStyle(
          fontFamily: bodyFont,
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
  );
}

class _NoTransition extends PageTransitionsBuilder {
  const _NoTransition();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => child;
}
