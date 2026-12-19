import 'package:flutter_test/flutter_test.dart';
import 'package:deskfit/models/pricing.dart';
import 'package:deskfit/utils/price_calculator.dart';

void main() {
  const rules = Pricing(
    baseWidth: 100,
    baseDepth: 50,
    perCmWidth: 2000,
    perCmDepth: 3000,
    materialPrices: {'MDF': 250000},
    colorSurcharge: 30000,
  );

  double price(double w, double d, {bool coloured = false}) => customPrice(
      width: w,
      depth: d,
      materialPrice: 250000,
      coloured: coloured,
      rules: rules);

  test('base size costs only the material price', () {
    expect(price(100, 50), 250000);
  });

  test('smaller than base size never gives a discount', () {
    expect(price(80, 40), 250000);
  });

  test('extra width and depth are charged per cm', () {
    expect(price(120, 60), 250000 + 20 * 2000 + 10 * 3000);
  });

  test('colour adds the surcharge', () {
    expect(price(100, 50, coloured: true), 280000);
  });

  test('placeholder defaults are flagged and usable', () {
    expect(Pricing.defaults.isDefault, isTrue);
    expect(Pricing.defaults.materialPrices, isNotEmpty);
    expect(rules.isDefault, isFalse);
  });
}
