import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/strings.dart';
import '../providers/locale_provider.dart';
import '../providers/profile_provider.dart';
import '../theme.dart';
import '../widgets/backdrop.dart';
import 'package:latlong2/latlong.dart';
import '../widgets/location_picker.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _location = TextEditingController();
  LatLng? _pin;
  final _height = TextEditingController();
  final _wallWidth = TextEditingController();
  final _wallDepth = TextEditingController();
  bool _saving = false;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    final profile = context.read<ProfileProvider>().profile;
    if (profile != null) {
      _name.text = profile.name;
      _location.text = profile.location;
      if (profile.hasPin) {
        _pin = LatLng(profile.locationLat!, profile.locationLng!);
      }
      _height.text = profile.heightCm?.toString() ?? '';
      _wallWidth.text = profile.wallWidthCm?.toString() ?? '';
      _wallDepth.text = profile.wallDepthCm?.toString() ?? '';
      // Only mark as filled once a profile exists; if it is still loading,
      // this runs again when it arrives.
      _initialized = true;
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _location.dispose();
    _height.dispose();
    _wallWidth.dispose();
    _wallDepth.dispose();
    super.dispose();
  }

  String? _validateName(String? value) {
    final name = value?.trim() ?? '';
    if (name.isEmpty) return S.t('profile_name_required');
    if (name.length < 2) return S.t('profile_name_short');
    return null;
  }

  String? _validateMeasurement(String? value, {required bool isHeight}) {
    final raw = value?.trim() ?? '';
    if (raw.isEmpty) return null;
    final number = double.tryParse(raw);
    if (number == null || !number.isFinite) {
      return S.t('profile_number_invalid');
    }
    if (isHeight && (number < 80 || number > 230)) {
      return S.t('profile_height_range');
    }
    if (!isHeight && (number < 1 || number > 1000)) {
      return S.t('profile_space_range');
    }
    return null;
  }

  double? _optionalNumber(TextEditingController controller) {
    final value = controller.text.trim();
    return value.isEmpty ? null : double.parse(value);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      await context.read<ProfileProvider>().saveProfile(
            name: _name.text.trim(),
            location: _location.text.trim(),
            locationLat: _pin?.latitude,
            locationLng: _pin?.longitude,
            heightCm: _optionalNumber(_height),
            wallWidthCm: _optionalNumber(_wallWidth),
            wallDepthCm: _optionalNumber(_wallDepth),
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(S.t('profile_saved'))),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(S.t('profile_save_error', {'e': '$e'}))),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    context.watch<LocaleProvider>();
    final profiles = context.watch<ProfileProvider>();
    final profile = profiles.profile;

    if (profile == null) {
      return DeskScaffold(
        appBar: AppBar(title: Text(S.t('profile_title'))),
        body: Center(
          child: profiles.loading
              ? const CircularProgressIndicator()
              : Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Text(
                      profiles.error == null
                          ? S.t('profile_not_found')
                          : S.t('profile_load_error', {'e': profiles.error!}),
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Ds.error),
                    ),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: () =>
                          context.read<ProfileProvider>().retry(),
                      child: Text(S.t('retry')),
                    ),
                  ]),
                ),
        ),
      );
    }

    return DeskScaffold(
      appBar: AppBar(title: Text(S.t('profile_title'))),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: deskPanel(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    S.t('profile_details'),
                    style: const TextStyle(
                      color: Ds.ink,
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _name,
                    textCapitalization: TextCapitalization.words,
                    validator: _validateName,
                    decoration: deskInput(S.t('name')),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    initialValue: profile.email,
                    readOnly: true,
                    decoration: deskInput(S.t('email')).copyWith(
                      suffixIcon: const Icon(Icons.lock_outline),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    S.t('profile_email_note'),
                    style: const TextStyle(color: Ds.muted, fontSize: 12),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _location,
                    maxLines: 2,
                    validator: (v) => (v ?? '').trim().length > 200
                        ? S.t('profile_location_long')
                        : null,
                    decoration: deskInput(S.t('profile_location')),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    S.t('profile_location_note'),
                    style: const TextStyle(color: Ds.muted, fontSize: 12),
                  ),
                  const SizedBox(height: 14),
                  LocationPicker(
                    value: _pin,
                    onChanged: (p) => setState(() => _pin = p),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: deskPanel(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    S.t('profile_fit_details'),
                    style: const TextStyle(
                      color: Ds.ink,
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    S.t('profile_optional'),
                    style: const TextStyle(color: Ds.muted, fontSize: 12),
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _height,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    validator: (value) => _validateMeasurement(value, isHeight: true),
                    decoration: deskInput(S.t('my_height'), suffix: S.t('cm')),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _wallWidth,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    validator: (value) => _validateMeasurement(value, isHeight: false),
                    decoration: deskInput(S.t('space_width'), suffix: S.t('cm')),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _wallDepth,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    validator: (value) => _validateMeasurement(value, isHeight: false),
                    decoration: deskInput(S.t('space_depth'), suffix: S.t('cm')),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: _saving ? null : _save,
              icon: _saving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.save_outlined),
              label: Text(_saving ? S.t('profile_saving') : S.t('profile_save')),
            ),
          ],
        ),
      ),
    );
  }
}
