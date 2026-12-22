// The Seed packet colours are the ones approved in docs/SPEC.md, section 10.
import 'dart:ui' show Color;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show Colors;
import 'package:spark_lingo/design/seed_packet.dart';

String hex(Color c) =>
    '#${[c.r, c.g, c.b].map((v) => (v * 255).round().toRadixString(16).padLeft(2, '0')).join().toUpperCase()}';

void main() {
  test('the colours match the spec', () {
    final l = SeedPacket.light, d = SeedPacket.dark;
    expect([hex(l.pine), hex(l.sage), hex(l.marigold), hex(l.umber)], ['#24432F', '#E8EEE4', '#D99A1A', '#B5651D']);
    expect([hex(d.pine), hex(d.sage), hex(d.marigold), hex(d.umber)], ['#2D5A3D', '#16201A', '#E9AD35', '#F0A35E']);
  });

  test('white text on the pine band reaches AA (4.5:1) in both themes', () {
    for (final p in [SeedPacket.light, SeedPacket.dark]) {
      expect(contrast(Colors.white, p.pine), greaterThanOrEqualTo(4.5));
    }
  });

  test('the theme grounds every screen in sage', () {
    expect(seedPacketTheme(dark: false).scaffoldBackgroundColor, SeedPacket.light.sage);
    expect(seedPacketTheme(dark: true).scaffoldBackgroundColor, SeedPacket.dark.sage);
  });

  test('text on the marigold action reaches AA (4.5:1) in both themes', () {
    for (final p in [SeedPacket.light, SeedPacket.dark]) {
      expect(contrast(onMarigold, p.marigold), greaterThanOrEqualTo(4.5));
    }
  });

  test('the umber mark that locates a word stands out from sage (3:1, non-text)', () {
    for (final p in [SeedPacket.light, SeedPacket.dark]) {
      expect(contrast(p.umber, p.sage), greaterThanOrEqualTo(3));
    }
  });

  test('titles use Bitter and everything else Golos Text', () {
    final t = seedPacketTheme(dark: false).textTheme;
    expect(t.headlineMedium?.fontFamily, titleFont);
    expect(t.titleLarge?.fontFamily, titleFont);
    expect(t.bodyLarge?.fontFamily, bodyFont);
    expect(t.labelLarge?.fontFamily, bodyFont);
    expect(t.bodySmall!.fontSize, greaterThanOrEqualTo(13));
  });
}
