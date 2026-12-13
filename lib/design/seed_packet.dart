// The "Seed packet" design (docs/SPEC.md, section 10). Only the colours are
// here for now; Stage 5 adds the type (Bitter, Golos Text) and the rest.
import 'package:material_ui/material_ui.dart';

/// The four Seed packet colours for one brightness.
class SeedPacket {
  const SeedPacket._({required this.pine, required this.sage, required this.marigold, required this.umber});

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

  static SeedPacket of(BuildContext context) => Theme.of(context).brightness == Brightness.dark ? dark : light;
}

/// WCAG contrast ratio between two colours (1 to 21).
double contrast(Color a, Color b) {
  final (hi, lo) = a.computeLuminance() >= b.computeLuminance()
      ? (a.computeLuminance(), b.computeLuminance())
      : (b.computeLuminance(), a.computeLuminance());
  return (hi + 0.05) / (lo + 0.05);
}

/// The app theme: platform controls coloured by the Seed packet. Stage 5
/// makes marigold the primary action colour, as the spec says.
ThemeData seedPacketTheme({required bool dark}) {
  final p = dark ? SeedPacket.dark : SeedPacket.light;
  final scheme = ColorScheme.fromSeed(
    seedColor: p.pine,
    brightness: dark ? Brightness.dark : Brightness.light,
  ).copyWith(surface: p.sage, secondary: p.marigold, tertiary: p.umber);
  return ThemeData(colorScheme: scheme, scaffoldBackgroundColor: p.sage);
}
