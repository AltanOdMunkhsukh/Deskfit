import 'package:flutter/material.dart';
import 'ring.dart';

/// Soft blue backdrop with faint rings and a blueprint grid,
/// for the inner screens (lists, cart, forms).
class PageBackdrop extends StatelessWidget {
  const PageBackdrop({super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(fit: StackFit.expand, children: const [
      DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFEAF0FC), Color(0xFFCFDBF4)],
          ),
        ),
      ),
      CustomPaint(painter: _GridPainter()),
      Positioned(
          left: -70,
          top: 120,
          child: LogoRing(size: 200, stroke: 30, color: Color(0x1A07287F))),
      Positioned(
          right: -60,
          bottom: 40,
          child: LogoRing(size: 220, stroke: 36, color: Color(0x33FF914D))),
    ]);
  }
}

class _GridPainter extends CustomPainter {
  const _GridPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = const Color(0x1207287F)
      ..strokeWidth = 1;
    for (double x = 0; x < size.width; x += 28) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), p);
    }
    for (double y = 0; y < size.height; y += 28) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), p);
    }
  }

  @override
  bool shouldRepaint(covariant _GridPainter old) => false;
}

/// Scaffold that draws [PageBackdrop] behind its body.
class DeskScaffold extends StatelessWidget {
  final PreferredSizeWidget? appBar;
  final Widget body;
  const DeskScaffold({super.key, this.appBar, required this.body});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: appBar,
      body: Stack(children: [
        const Positioned.fill(child: PageBackdrop()),
        Positioned.fill(child: body),
      ]),
    );
  }
}
