import 'package:material_ui/material_ui.dart';

import 'theme.dart';
import 'tokens.dart';

/// A flat letter sheet: letter paper, a 1 px hairline, square corners, no shadow.
class LetterSheet extends StatelessWidget {
  const LetterSheet({super.key, required this.child, this.padding = const EdgeInsets.all(Space.s4)});

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final p = Airmail.of(context).palette;
    return DecoratedBox(
      decoration: BoxDecoration(color: p.letter, border: Border.all(color: p.line)),
      child: Padding(padding: padding, child: child),
    );
  }
}

/// The airmail chevron border (red, paper, blue, paper at -45°), 6 px wide,
/// round the whole sheet. Used only for the envelope hero and the postcard.
class AirmailEnvelope extends StatelessWidget {
  const AirmailEnvelope({super.key, required this.child, this.padding = const EdgeInsets.fromLTRB(20, 22, 20, 18)});

  final Widget child;
  final EdgeInsetsGeometry padding;

  static const double edge = 6;

  @override
  Widget build(BuildContext context) {
    final p = Airmail.of(context).palette;
    return CustomPaint(
      painter: AirmailEdgePainter(red: p.airmailRed, blue: p.airmailBlue, paper: p.letter),
      child: Padding(
        padding: const EdgeInsets.all(edge),
        child: ColoredBox(color: p.letter, child: Padding(padding: padding, child: child)),
      ),
    );
  }
}

/// Paints the chevron band: stripes of 10 red, 5 paper, 10 blue, 5 paper,
/// repeating every 30 px along the -45° diagonal, clipped to the border ring.
class AirmailEdgePainter extends CustomPainter {
  const AirmailEdgePainter({required this.red, required this.blue, required this.paper});

  final Color red;
  final Color blue;
  final Color paper;

  @override
  void paint(Canvas canvas, Size size) {
    const w = AirmailEnvelope.edge;
    final outer = Offset.zero & size;
    final ring = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(outer)
      ..addRect(outer.deflate(w));
    canvas.save();
    canvas.clipPath(ring);
    canvas.drawRect(outer, Paint()..color = paper);
    // A -45° gradient line: stripes run along x + y = constant.
    // CSS measures 10/5/10/5 px across the stripes; along x that is √2 longer.
    const k = 1.4142135623730951;
    const period = 30.0 * k;
    final diag = size.width + size.height;
    final red = Paint()..color = this.red;
    final blue = Paint()..color = this.blue;
    for (double o = -period; o < diag + period; o += period) {
      _band(canvas, o, o + 10 * k, size, red);
      _band(canvas, o + 15 * k, o + 25 * k, size, blue);
    }
    canvas.restore();
  }

  // Fills the strip between the lines x + y = a and x + y = b.
  void _band(Canvas canvas, double a, double b, Size size, Paint paint) {
    final path = Path()
      ..moveTo(a, 0)
      ..lineTo(b, 0)
      ..lineTo(b - size.height, size.height)
      ..lineTo(a - size.height, size.height)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(AirmailEdgePainter old) => old.red != red || old.blue != blue || old.paper != paper;
}

/// The course stamp: accent paper with a dashed inner perforation.
class Stamp extends StatelessWidget {
  const Stamp({super.key, required this.label, this.semanticLabel});

  final String label;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final a = Airmail.of(context);
    final onAccent = Theme.of(context).colorScheme.onPrimary;
    return Semantics(
      container: semanticLabel != null,
      label: semanticLabel,
      excludeSemantics: semanticLabel != null,
      child: CustomPaint(
        foregroundPainter: _PerforationPainter(a.palette.letter),
        child: Container(
          width: 46,
          height: 54,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: a.accent, borderRadius: BorderRadius.circular(6)),
          child: Text(label, style: withWeight(TextStyle(fontFamily: displayFont, color: onAccent, fontWeight: FontWeight.w700, fontSize: 18, height: 1))),
        ),
      ),
    );
  }
}

class _PerforationPainter extends CustomPainter {
  const _PerforationPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2;
    final r = (Offset.zero & size).deflate(4);
    void dashes(Offset from, Offset to) {
      final len = (to - from).distance;
      final dir = (to - from) / len;
      for (double d = 0; d < len; d += 6) {
        canvas.drawLine(from + dir * d, from + dir * (d + 3).clamp(0, len), paint);
      }
    }

    dashes(r.topLeft, r.topRight);
    dashes(r.topRight, r.bottomRight);
    dashes(r.bottomRight, r.bottomLeft);
    dashes(r.bottomLeft, r.topLeft);
  }

  @override
  bool shouldRepaint(_PerforationPainter old) => old.color != color;
}

/// A ruled list of label and figure, like the web app's `dl.records`.
/// Every value passed in must come from the learner's own activity.
class RecordsList extends StatelessWidget {
  const RecordsList({super.key, required this.rows});

  final List<(String label, String value)> rows;

  @override
  Widget build(BuildContext context) {
    final p = Airmail.of(context).palette;
    final rule = BorderSide(color: p.line);
    return DecoratedBox(
      decoration: BoxDecoration(border: Border(top: rule)),
      child: Column(
        children: [
          for (final (label, value) in rows)
            DecoratedBox(
              decoration: BoxDecoration(border: Border(bottom: rule)),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 2),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Expanded(child: Text(label, style: withWeight(TextStyle(fontFamily: bodyFont, color: p.ink2, fontWeight: FontWeight.w600)))),
                    Text(
                      value,
                      style: withWeight(const TextStyle(fontFamily: displayFont, fontSize: 22, fontWeight: FontWeight.w700, height: 1.1, letterSpacing: -0.2, fontFeatures: [FontFeature.tabularFigures()])),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// A small sender line under a sheet: who wrote it, or where data lives.
class SenderLine extends StatelessWidget {
  const SenderLine(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) =>
      Text(text, style: TextStyle(fontFamily: bodyFont, fontSize: 13, color: Airmail.of(context).palette.ink3));
}
