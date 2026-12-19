import 'package:flutter/material.dart';

/// The thick circle from the DeskFit logo, used as a repeating shape.
class LogoRing extends StatelessWidget {
  final double size;
  final double stroke;
  final Color color;
  const LogoRing(
      {super.key,
      required this.size,
      required this.stroke,
      required this.color});

  @override
  Widget build(BuildContext context) => SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _RingPainter(stroke, color)));
}

class _RingPainter extends CustomPainter {
  final double stroke;
  final Color color;
  _RingPainter(this.stroke, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawCircle(
      size.center(Offset.zero),
      (size.width - stroke) / 2,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(covariant _RingPainter old) =>
      old.stroke != stroke || old.color != color;
}
