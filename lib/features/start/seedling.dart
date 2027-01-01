import 'package:material_ui/material_ui.dart';

import '../../design/seed_packet.dart';

/// The seedling on the front of the packet. A picture, not progress: it never
/// changes (spec 10), and screen readers pass over it.
class Seedling extends StatelessWidget {
  const Seedling({super.key});

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(
      size: const Size(132, 150),
      // The pine band is dark in both themes, so the leaves are always pale.
      painter: _SeedlingPainter(leaf: SeedPacket.light.sage, line: SeedPacket.of(context).marigold),
    ),
  );
}

/// Drawn on a 132 x 150 sheet, like an engraving: outlines, veins and roots.
class _SeedlingPainter extends CustomPainter {
  const _SeedlingPainter({required this.leaf, required this.line});

  final Color leaf;
  final Color line;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 132, size.height / 150);
    final fill = Paint()..color = leaf;
    Paint stroke(double width) => Paint()
      ..color = line
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // Roots.
    for (final root in [
      Path()..moveTo(66, 122)..quadraticBezierTo(50, 122, 36, 130),
      Path()..moveTo(66, 122)..quadraticBezierTo(82, 122, 97, 129),
      Path()..moveTo(66, 122)..quadraticBezierTo(62, 133, 54, 141),
      Path()..moveTo(66, 122)..quadraticBezierTo(69, 134, 77, 142),
      Path()..moveTo(66, 122)..lineTo(65, 146),
    ]) {
      canvas.drawPath(root, stroke(1.6));
    }

    // Stem.
    final stem = Path()
      ..moveTo(62.5, 123)
      ..cubicTo(67, 102, 68, 84, 62, 62)
      ..lineTo(68, 60)
      ..cubicTo(74, 84, 73, 104, 69.5, 123)
      ..close();
    canvas
      ..drawPath(stem, fill)
      ..drawPath(stem, stroke(2));

    // Two seed leaves, the right one a little higher.
    void drawLeaf(Path edge, Path rib, List<Path> veins) {
      canvas
        ..drawPath(edge, fill)
        ..drawPath(edge, stroke(2))
        ..drawPath(rib, stroke(1.6));
      for (final v in veins) {
        canvas.drawPath(v, stroke(1));
      }
    }

    drawLeaf(
      Path()
        ..moveTo(64, 63)
        ..cubicTo(56, 36, 32, 25, 6, 30)
        ..cubicTo(8, 54, 36, 66, 64, 63)
        ..close(),
      Path()..moveTo(64, 63)..cubicTo(50, 46, 32, 37, 15, 35),
      [
        Path()..moveTo(50, 50)..quadraticBezierTo(44, 42, 36, 35),
        Path()..moveTo(36, 42)..quadraticBezierTo(31, 36, 25, 33),
        Path()..moveTo(52, 52)..quadraticBezierTo(42, 54, 32, 53),
        Path()..moveTo(38, 43)..quadraticBezierTo(29, 46, 20, 44),
      ],
    );
    drawLeaf(
      Path()
        ..moveTo(66, 61)
        ..cubicTo(68, 32, 92, 12, 124, 12)
        ..cubicTo(126, 42, 98, 62, 66, 61)
        ..close(),
      Path()..moveTo(66, 61)..cubicTo(80, 40, 98, 26, 115, 19),
      [
        Path()..moveTo(80, 44)..quadraticBezierTo(83, 33, 90, 24),
        Path()..moveTo(94, 31)..quadraticBezierTo(98, 23, 105, 18),
        Path()..moveTo(77, 47)..quadraticBezierTo(89, 49, 100, 46),
        Path()..moveTo(92, 33)..quadraticBezierTo(102, 35, 113, 31),
      ],
    );
  }

  @override
  bool shouldRepaint(_SeedlingPainter old) => old.leaf != leaf || old.line != line;
}
