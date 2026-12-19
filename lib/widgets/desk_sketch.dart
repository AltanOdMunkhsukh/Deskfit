import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme.dart';

/// Front view of a desk, drawn at a fixed scale so bigger/taller desks
/// look bigger. Used as the product picture when there is no photo.
class DeskSketch extends StatelessWidget {
  final double widthCm;
  final double heightCm;
  final double size;
  final Color topColor;
  final Color legColor;
  const DeskSketch({
    super.key,
    required this.widthCm,
    required this.heightCm,
    this.size = 88,
    this.topColor = Ds.ruler,
    this.legColor = Ds.ink,
  });

  @override
  Widget build(BuildContext context) => SizedBox(
        width: size,
        height: size,
        child: CustomPaint(
            painter: _DeskPainter(widthCm, heightCm, topColor, legColor)),
      );
}

class _DeskPainter extends CustomPainter {
  final double widthCm, heightCm;
  final Color topColor, legColor;
  _DeskPainter(this.widthCm, this.heightCm, this.topColor, this.legColor);

  @override
  void paint(Canvas canvas, Size size) {
    final w = widthCm <= 0 ? 100.0 : widthCm;
    final h = heightCm <= 0 ? 72.0 : heightCm;
    final scale = [
      size.width * 0.0052,
      (size.width - size.width * 0.18) / w,
      (size.height - size.height * 0.34) / (h + 4),
    ].reduce(math.min);
    final dw = w * scale;
    final dh = h * scale;
    final th = math.max(4.0, 3.5 * scale);
    final legW = math.max(3.0, 4.5 * scale);
    final left = (size.width - dw) / 2;
    final floor = size.height - size.height * 0.14;
    final top = floor - dh;

    // floor
    canvas.drawLine(
      Offset(size.width * 0.08, floor),
      Offset(size.width * 0.92, floor),
      Paint()
        ..color = legColor.withAlpha(70)
        ..strokeWidth = 1.5,
    );
    // legs
    final legPaint = Paint()..color = legColor;
    canvas.drawRect(
        Rect.fromLTWH(left + 6 * scale, top + th, legW, dh - th), legPaint);
    canvas.drawRect(
        Rect.fromLTWH(left + dw - 6 * scale - legW, top + th, legW, dh - th),
        legPaint);
    // tabletop
    canvas.drawRRect(
      RRect.fromRectAndRadius(
          Rect.fromLTWH(left, top, dw, th), const Radius.circular(2)),
      Paint()..color = topColor,
    );
    // height dimension line
    final x = math.min(left + dw + 6, size.width - 3);
    final dim = Paint()
      ..color = legColor.withAlpha(140)
      ..strokeWidth = 1;
    canvas.drawLine(Offset(x, top), Offset(x, floor), dim);
    canvas.drawLine(Offset(x - 3, top), Offset(x + 3, top), dim);
    canvas.drawLine(Offset(x - 3, floor), Offset(x + 3, floor), dim);
  }

  @override
  bool shouldRepaint(covariant _DeskPainter old) =>
      old.widthCm != widthCm ||
      old.heightCm != heightCm ||
      old.topColor != topColor ||
      old.legColor != legColor;
}
