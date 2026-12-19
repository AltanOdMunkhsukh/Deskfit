import 'package:flutter_test/flutter_test.dart';
import 'package:deskfit/utils/geo.dart';

void main() {
  test('isValidLatLng accepts real coordinates and rejects bad ones', () {
    expect(isValidLatLng(47.9186, 106.9177), isTrue);
    expect(isValidLatLng(null, 106.9), isFalse);
    expect(isValidLatLng(47.9, null), isFalse);
    expect(isValidLatLng(91, 0), isFalse);
    expect(isValidLatLng(0, 181), isFalse);
    expect(isValidLatLng(-90, -180), isTrue);
  });

  test('formatCoords uses 5 decimals', () {
    expect(formatCoords(47.918612, 106.917734), '47.91861, 106.91773');
  });

  test('osmLink builds an OpenStreetMap marker link', () {
    expect(osmLink(47.9186, 106.9177),
        'https://www.openstreetmap.org/?mlat=47.918600&mlon=106.917700#map=17/47.918600/106.917700');
  });
}
