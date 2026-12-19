import '../models/product.dart';
import '../models/user_profile.dart';

/// Rule of thumb: desk height ~ 0.42 x body height.
/// Verify the coefficient against an ergonomics source and cite it in the report.
const double deskHeightRatio = 0.42;

double recommendedDeskHeight(double userHeightCm) =>
    userHeightCm * deskHeightRatio;

bool fitsSpace(Product p, double wallWidthCm, double wallDepthCm) =>
    p.widthCm <= wallWidthCm && p.depthCm <= wallDepthCm;

/// 0 when the target height is inside the product's height range,
/// otherwise the distance to the nearest end of the range.
double heightGap(Product p, double target) {
  if (target < p.minHeightCm) return p.minHeightCm - target;
  if (target > p.maxHeightCm) return target - p.maxHeightCm;
  return 0;
}

/// Filters by available space, then ranks by how close the height range is.
List<Product> recommend(List<Product> all, UserProfile user) {
  if (!user.hasFitData) return [];
  final target = recommendedDeskHeight(user.heightCm!);
  final fitting = all
      .where((p) => fitsSpace(p, user.wallWidthCm!, user.wallDepthCm!))
      .toList();
  fitting.sort((a, b) => heightGap(a, target).compareTo(heightGap(b, target)));
  return fitting;
}
