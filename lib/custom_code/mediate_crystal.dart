import 'package:flutter/material.dart';

/// CR round 1 (Dashboard, "icon is different – this is on all the pages"):
/// the centre "Mediate" button in every mockup is a faceted pink crystal
/// (an octahedron covered in a fine triangle lattice), not the glowing ring
/// in assets/images/12.png. The Figma "mediate buttonm" frame holds it only
/// as a raster, so it is drawn here instead of shipping another PNG.
class MediateCrystal extends StatelessWidget {
  const MediateCrystal({super.key, this.size = 45.0});

  final double size;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: size,
        height: size,
        child: const CustomPaint(painter: _CrystalPainter()),
      );
}

class _CrystalPainter extends CustomPainter {
  const _CrystalPainter();

  static const _divisions = 5;

  @override
  void paint(Canvas canvas, Size size) {
    Offset p(double x, double y) => Offset(x * size.width, y * size.height);

    // Silhouette: apex, a wide waist a little below the middle, a lower tip.
    // The front vertex sits slightly right of centre so two faces read
    // brighter than the others, like the lit side in the mockup.
    final top = p(0.50, 0.02);
    final left = p(0.06, 0.52);
    final right = p(0.94, 0.52);
    final front = p(0.56, 0.60);
    final bottom = p(0.50, 0.98);

    final faces = <(List<Offset>, Color, Color)>[
      ([top, left, front], const Color(0xFFF3DDF6), const Color(0xFFC79BD0)),
      ([top, front, right], const Color(0xFFE2BFEA), const Color(0xFFA77AB5)),
      ([left, bottom, front], const Color(0xFFB98AC6), const Color(0xFF7E5590)),
      ([front, bottom, right], const Color(0xFF9A6CAA), const Color(0xFF5E3F6E)),
    ];

    final lattice = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width / 90
      ..color = const Color(0xCCFFFFFF);

    for (final (pts, light, dark) in faces) {
      final path = Path()..addPolygon(pts, true);
      final bounds = path.getBounds();
      canvas.drawPath(
        path,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [light, dark],
          ).createShader(bounds),
      );
      _drawLattice(canvas, pts[0], pts[1], pts[2], lattice);
    }

    // Brighter outline so the edge holds against the black orb.
    canvas.drawPath(
      Path()..addPolygon([top, right, bottom, left], true),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = size.width / 60
        ..color = Colors.white,
    );
  }

  /// Splits triangle a-b-c into a regular lattice of smaller triangles by
  /// drawing lines parallel to each of its three sides.
  void _drawLattice(Canvas canvas, Offset a, Offset b, Offset c, Paint paint) {
    for (var i = 1; i < _divisions; i++) {
      final t = i / _divisions;
      // Parallel to b-c.
      canvas.drawLine(Offset.lerp(a, b, t)!, Offset.lerp(a, c, t)!, paint);
      // Parallel to a-c.
      canvas.drawLine(Offset.lerp(b, a, t)!, Offset.lerp(b, c, t)!, paint);
      // Parallel to a-b.
      canvas.drawLine(Offset.lerp(c, a, t)!, Offset.lerp(c, b, t)!, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _CrystalPainter oldDelegate) => false;
}
