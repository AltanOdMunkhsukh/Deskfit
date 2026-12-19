import 'dart:async';
import 'package:flutter/material.dart';
import '../theme.dart';
import 'backgrounds.dart';

/// Full-screen background that crossfades between scenes (or your photos).
class BackgroundCarousel extends StatefulWidget {
  final List<String> images;
  final Duration interval;
  const BackgroundCarousel(
      {super.key,
      this.images = kBackgroundImages,
      this.interval = const Duration(seconds: 6)});

  @override
  State<BackgroundCarousel> createState() => _BackgroundCarouselState();
}

class _BackgroundCarouselState extends State<BackgroundCarousel> {
  int _i = 0;
  Timer? _timer;

  int get _count => widget.images.isEmpty ? 4 : widget.images.length;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(widget.interval, (_) {
      if (!mounted) return;
      setState(() => _i = (_i + 1) % _count);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Widget _slide(int i) {
    if (widget.images.isEmpty) return _Scene(index: i);
    return Image.asset(
      widget.images[i % widget.images.length],
      fit: BoxFit.cover,
      width: double.infinity,
      height: double.infinity,
      errorBuilder: (_, __, ___) => _Scene(index: i),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(fit: StackFit.expand, children: [
      AnimatedSwitcher(
        duration: const Duration(milliseconds: 1100),
        child: SizedBox.expand(key: ValueKey(_i), child: _slide(_i)),
      ),
      // keeps white text readable on any photo
      const DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0x80000A2B), Color(0x1A000A2B), Color(0x99000A2B)],
          ),
        ),
      ),
    ]);
  }
}

class _Scene extends StatelessWidget {
  final int index;
  const _Scene({required this.index});

  @override
  Widget build(BuildContext context) =>
      CustomPaint(painter: _ScenePainter(index % 4), size: Size.infinite);
}

void _ring(Canvas c, Offset center, double r, double stroke, Color color) {
  c.drawCircle(
    center,
    r,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..color = color,
  );
}

class _ScenePainter extends CustomPainter {
  final int v;
  _ScenePainter(this.v);

  static const _tops = [
    Color(0xFF07287F),
    Color(0xFF0B3AA6),
    Color(0xFF07287F),
    Color(0xFF0A1B52),
  ];
  static const _bottoms = [
    Color(0xFF0A1B52),
    Color(0xFF07287F),
    Color(0xFFC4602A),
    Color(0xFF07287F),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [_tops[v], _bottoms[v]],
        ).createShader(rect),
    );

    switch (v) {
      case 0: // rings from the logo
        _ring(canvas, Offset(w * 0.92, h * 0.16), w * 0.42, w * 0.09, Ds.ruler);
        _ring(canvas, Offset(w * 0.04, h * 0.8), w * 0.2, w * 0.04,
            Colors.white.withAlpha(40));
        break;
      case 1: // diagonal ruler band
        canvas.save();
        canvas.translate(w * 0.5, h * 0.74);
        canvas.rotate(-0.32);
        canvas.drawRect(
          Rect.fromCenter(center: Offset.zero, width: w * 2.4, height: 96),
          Paint()..color = Ds.ruler.withAlpha(80),
        );
        final tick = Paint()
          ..color = Colors.white.withAlpha(150)
          ..strokeWidth = 2;
        var n = 0;
        for (double x = -w * 1.2; x <= w * 1.2; x += 16, n++) {
          canvas.drawLine(
              Offset(x, -48), Offset(x, -48 + (n % 5 == 0 ? 40 : 22)), tick);
        }
        canvas.restore();
        _ring(canvas, Offset(w * 0.1, h * 0.14), w * 0.26, w * 0.05,
            Ds.ruler.withAlpha(200));
        break;
      case 2: // desk silhouette at sunset
        final floor = h * 0.86;
        final dw = w * 0.78;
        final left = (w - dw) / 2;
        final top = h * 0.56;
        final th = h * 0.03;
        final legW = w * 0.045;
        final dark = Paint()..color = Colors.white.withAlpha(28);
        canvas.drawRect(
            Rect.fromLTWH(left + dw * 0.07, top + th, legW, floor - top - th),
            dark);
        canvas.drawRect(
            Rect.fromLTWH(
                left + dw * 0.93 - legW, top + th, legW, floor - top - th),
            dark);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
              Rect.fromLTWH(left, top, dw, th), const Radius.circular(4)),
          Paint()..color = Colors.white.withAlpha(45),
        );
        canvas.drawLine(
          Offset(w * 0.06, floor),
          Offset(w * 0.94, floor),
          Paint()
            ..color = Colors.white.withAlpha(50)
            ..strokeWidth = 2,
        );
        _ring(canvas, Offset(w * 0.78, h * 0.26), w * 0.17, w * 0.025,
            Colors.white.withAlpha(120));
        break;
      default: // blueprint
        final g = Paint()
          ..color = Colors.white.withAlpha(20)
          ..strokeWidth = 1;
        for (double x = 0; x < w; x += 32) {
          canvas.drawLine(Offset(x, 0), Offset(x, h), g);
        }
        for (double y = 0; y < h; y += 32) {
          canvas.drawLine(Offset(0, y), Offset(w, y), g);
        }
        final dim = Paint()
          ..color = Ds.ruler
          ..strokeWidth = 2.5;
        final y = h * 0.3;
        canvas.drawLine(Offset(w * 0.14, y), Offset(w * 0.86, y), dim);
        canvas.drawLine(Offset(w * 0.14, y - 12), Offset(w * 0.14, y + 12), dim);
        canvas.drawLine(Offset(w * 0.86, y - 12), Offset(w * 0.86, y + 12), dim);
        _ring(canvas, Offset(w * 0.8, h * 0.82), w * 0.3, w * 0.06,
            Ds.ruler.withAlpha(90));
    }
  }

  @override
  bool shouldRepaint(covariant _ScenePainter old) => old.v != v;
}

