import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme.dart';
import 'ring.dart';
import '../l10n/strings.dart';
import '../providers/locale_provider.dart';

/// Hero result: the recommended desk height on an orange ruler.
class HeightRuler extends StatelessWidget {
  final double target; // cm
  const HeightRuler({super.key, required this.target});

  static const double minCm = 55;
  static const double maxCm = 95;

  @override
  Widget build(BuildContext context) {
    context.watch<LocaleProvider>();
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
          color: Ds.ink, borderRadius: BorderRadius.circular(24)),
      child: Stack(children: [
        const Positioned(
            right: -46,
            top: -46,
            child: LogoRing(size: 150, stroke: 26, color: Color(0x40FF914D))),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(S.t('ruler_title'),
                style:
                    const TextStyle(fontSize: 13, color: Colors.white70)),
            const SizedBox(height: 2),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(target.toStringAsFixed(1),
                    style: const TextStyle(
                        fontSize: 58,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        height: 1.05,
                        letterSpacing: -2)),
                const SizedBox(width: 8),
                Text(S.t('cm'),
                    style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: Ds.ruler)),
              ],
            ),
            const SizedBox(height: 14),
            SizedBox(
              height: 46,
              width: double.infinity,
              child: CustomPaint(painter: _RulerPainter(target)),
            ),
          ]),
        ),
      ]),
    );
  }
}

class _RulerPainter extends CustomPainter {
  final double target;
  _RulerPainter(this.target);

  @override
  void paint(Canvas canvas, Size size) {
    const minCm = HeightRuler.minCm;
    const maxCm = HeightRuler.maxCm;
    double xOf(double cm) => (cm - minCm) / (maxCm - minCm) * size.width;

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(0, 14, size.width, size.height - 14),
        const Radius.circular(6),
      ),
      Paint()..color = Ds.ruler,
    );

    final tick = Paint()
      ..color = Ds.ink
      ..strokeWidth = 1.2;
    for (var cm = minCm.toInt(); cm <= maxCm.toInt(); cm++) {
      final x = xOf(cm.toDouble());
      final len = cm % 10 == 0 ? 16.0 : (cm % 5 == 0 ? 11.0 : 6.0);
      canvas.drawLine(Offset(x, 14), Offset(x, 14 + len), tick);
      if (cm % 10 == 0) {
        final tp = TextPainter(
          text: TextSpan(
              text: '$cm',
              style: const TextStyle(
                  color: Ds.ink, fontSize: 10, fontWeight: FontWeight.w800)),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, Offset(x - tp.width / 2, 32));
      }
    }

    final tx = xOf(target.clamp(minCm, maxCm).toDouble());
    canvas.drawLine(
      Offset(tx, 0),
      Offset(tx, size.height),
      Paint()
        ..color = Colors.white
        ..strokeWidth = 3,
    );
    final tri = Path()
      ..moveTo(tx - 7, 0)
      ..lineTo(tx + 7, 0)
      ..lineTo(tx, 10)
      ..close();
    canvas.drawPath(tri, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant _RulerPainter old) => old.target != target;
}
