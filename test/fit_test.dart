import 'package:flutter_test/flutter_test.dart';
import 'package:deskfit/models/product.dart';
import 'package:deskfit/models/user_profile.dart';
import 'package:deskfit/utils/fit_calculator.dart';

Product _p(String id, double w, double d, double minH, double maxH) => Product(
    id: id, name: id, description: '', widthCm: w, depthCm: d,
    minHeightCm: minH, maxHeightCm: maxH, material: 'MDF', basePrice: 100000);

void main() {
  test('recommended height for 160 cm is 67.2 cm', () {
    expect(recommendedDeskHeight(160), closeTo(67.2, 0.001));
  });

  test('filters by space and ranks by height fit', () {
    final user = const UserProfile(
        uid: 'u', name: 'n', email: 'e',
        heightCm: 160, wallWidthCm: 120, wallDepthCm: 60);
    final result = recommend([
      _p('tooWide', 150, 60, 60, 75),
      _p('badHeight', 110, 55, 74, 80),
      _p('good', 110, 55, 62, 75),
    ], user);
    expect(result.map((p) => p.id), ['good', 'badHeight']);
  });
}
