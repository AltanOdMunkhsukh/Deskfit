import 'dart:math';
import '../models/pricing.dart';

double customPrice({
  required double width,
  required double depth,
  required double materialPrice,
  required bool coloured,
  required Pricing rules,
}) {
  final extraW = max(0.0, width - rules.baseWidth);
  final extraD = max(0.0, depth - rules.baseDepth);
  return materialPrice +
      (coloured ? rules.colorSurcharge : 0) +
      extraW * rules.perCmWidth +
      extraD * rules.perCmDepth;
}
