import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import '../l10n/strings.dart';
import '../providers/locale_provider.dart';
import '../theme.dart';
import '../utils/geo.dart';

/// Map with a movable pin. Tap the map to place the pin, or press
/// "use my current location". Reports the pin through [onChanged]
/// (null = no pin). Tiles come from OpenStreetMap (no API key needed).
class LocationPicker extends StatefulWidget {
  final LatLng? value;
  final ValueChanged<LatLng?> onChanged;
  const LocationPicker({super.key, required this.value, required this.onChanged});

  @override
  State<LocationPicker> createState() => _LocationPickerState();
}

class _LocationPickerState extends State<LocationPicker> {
  // Ulaanbaatar, used when there is no pin yet.
  static const _defaultCenter = LatLng(47.9186, 106.9177);
  final _map = MapController();
  bool _locating = false;
  String? _message;

  void _setPin(LatLng p, {bool move = false}) {
    widget.onChanged(p);
    if (move) _map.move(p, 16);
    setState(() => _message = null);
  }

  Future<void> _useMyLocation() async {
    if (_locating) return;
    setState(() {
      _locating = true;
      _message = null;
    });
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        setState(() => _message = S.t('loc_service_off'));
        return;
      }
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.denied) {
        setState(() => _message = S.t('loc_denied'));
        return;
      }
      if (perm == LocationPermission.deniedForever) {
        setState(() => _message = S.t('loc_denied_forever'));
        return;
      }
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 15),
        ),
      );
      if (!mounted) return;
      _setPin(LatLng(pos.latitude, pos.longitude), move: true);
    } catch (e) {
      if (mounted) setState(() => _message = S.t('loc_failed', {'e': e}));
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    context.watch<LocaleProvider>();
    final pin = widget.value;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: SizedBox(
          height: 260,
          child: FlutterMap(
            mapController: _map,
            options: MapOptions(
              initialCenter: pin ?? _defaultCenter,
              initialZoom: pin == null ? 12 : 15,
              onTap: (tap, point) => _setPin(point),
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.example.deskfit',
              ),
              if (pin != null)
                MarkerLayer(markers: [
                  Marker(
                    point: pin,
                    width: 40,
                    height: 40,
                    alignment: Alignment.topCenter,
                    child: const Icon(Icons.location_on,
                        color: Ds.error, size: 40),
                  ),
                ]),
              const RichAttributionWidget(attributions: [
                TextSourceAttribution('© OpenStreetMap contributors'),
              ]),
            ],
          ),
        ),
      ),
      const SizedBox(height: 8),
      Text(
        pin == null
            ? S.t('loc_tap_hint')
            : S.t('loc_coords', {'c': formatCoords(pin.latitude, pin.longitude)}),
        style: const TextStyle(fontSize: 12, color: Ds.muted),
      ),
      if (_message != null)
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text(_message!,
              style: const TextStyle(fontSize: 12, color: Ds.error)),
        ),
      const SizedBox(height: 8),
      Wrap(spacing: 8, runSpacing: 4, children: [
        OutlinedButton.icon(
          onPressed: _locating ? null : _useMyLocation,
          icon: _locating
              ? const SizedBox(
                  height: 16,
                  width: 16,
                  child: CircularProgressIndicator(strokeWidth: 2))
              : const Icon(Icons.my_location, size: 18),
          label: Text(_locating ? S.t('loc_locating') : S.t('loc_use_current')),
        ),
        if (pin != null)
          TextButton.icon(
            onPressed: () => widget.onChanged(null),
            icon: const Icon(Icons.clear, size: 18),
            label: Text(S.t('loc_clear')),
          ),
      ]),
    ]);
  }
}
