import 'package:cloud_firestore/cloud_firestore.dart';

/// Price rules stored in Firestore at customOptions/pricing.
class Pricing {
  final double baseWidth;
  final double baseDepth;
  final double perCmWidth;
  final double perCmDepth;
  final Map<String, double> materialPrices; // e.g. {'MDF': 120000, 'Oak': 300000}
  final double colorSurcharge;
  /// true when no pricing document exists yet (placeholder values).
  final bool isDefault;

  const Pricing({
    required this.baseWidth,
    required this.baseDepth,
    required this.perCmWidth,
    required this.perCmDepth,
    required this.materialPrices,
    required this.colorSurcharge,
    this.isDefault = false,
  });

  /// Placeholder rules used until an admin saves real ones.
  static const Pricing defaults = Pricing(
    baseWidth: 100,
    baseDepth: 50,
    perCmWidth: 2000,
    perCmDepth: 3000,
    materialPrices: {'MDF': 250000, 'Oak': 420000},
    colorSurcharge: 30000,
    isDefault: true,
  );

  Map<String, dynamic> toMap() => {
        'baseWidth': baseWidth,
        'baseDepth': baseDepth,
        'perCmWidth': perCmWidth,
        'perCmDepth': perCmDepth,
        'colorSurcharge': colorSurcharge,
        'materialPrices': materialPrices,
      };

  factory Pricing.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    final mats = <String, double>{};
    (d['materialPrices'] as Map<String, dynamic>? ?? {})
        .forEach((k, v) => mats[k] = (v as num).toDouble());
    return Pricing(
      baseWidth: (d['baseWidth'] ?? 100).toDouble(),
      baseDepth: (d['baseDepth'] ?? 50).toDouble(),
      perCmWidth: (d['perCmWidth'] ?? 0).toDouble(),
      perCmDepth: (d['perCmDepth'] ?? 0).toDouble(),
      materialPrices: mats,
      colorSurcharge: (d['colorSurcharge'] ?? 0).toDouble(),
    );
  }
}
