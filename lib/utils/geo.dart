/// Small helpers for saved map locations (pure functions, unit-tested).

bool isValidLatLng(double? lat, double? lng) =>
    lat != null &&
    lng != null &&
    lat >= -90 &&
    lat <= 90 &&
    lng >= -180 &&
    lng <= 180;

String formatCoords(double lat, double lng) =>
    '${lat.toStringAsFixed(5)}, ${lng.toStringAsFixed(5)}';

/// OpenStreetMap link that opens a map with a marker at the point.
String osmLink(double lat, double lng) {
  final a = lat.toStringAsFixed(6);
  final b = lng.toStringAsFixed(6);
  return 'https://www.openstreetmap.org/?mlat=$a&mlon=$b#map=17/$a/$b';
}
