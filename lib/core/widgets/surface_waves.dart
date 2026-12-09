import 'package:flutter/material.dart';

/// Decorative paths are static and require no animation or image decoding.
class SurfaceWaves extends CustomPainter {
  const SurfaceWaves(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    for (var layer = 0; layer < 2; layer++) {
      final path = Path()..moveTo(0, size.height * (.48 + layer * .24));
      path.cubicTo(
        size.width * .25,
        size.height * (.1 + layer * .7),
        size.width * .45,
        size.height * 1.25,
        size.width,
        size.height * .72,
      );
      path.lineTo(size.width, size.height);
      path.lineTo(0, size.height);
      path.close();
      canvas.drawPath(
        path,
        Paint()..color = color.withValues(alpha: layer == 0 ? .07 : .10),
      );
    }
  }

  @override
  bool shouldRepaint(covariant SurfaceWaves oldDelegate) =>
      oldDelegate.color != color;
}
