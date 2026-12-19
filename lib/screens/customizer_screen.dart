import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../l10n/strings.dart';
import '../models/pricing.dart';
import '../providers/cart_provider.dart';
import '../providers/locale_provider.dart';
import '../providers/profile_provider.dart';
import '../services/product_service.dart';
import '../theme.dart';
import '../utils/fit_calculator.dart';
import '../utils/price_calculator.dart';
import '../widgets/backdrop.dart';
import '../widgets/desk_sketch.dart';

const double _minW = 60, _maxW = 240, _stepW = 5;
const double _minD = 40, _maxD = 100, _stepD = 5;
const double _minH = 60, _maxH = 90;

double _snap(double v, double min, double max, double step) {
  final c = v.clamp(min, max).toDouble();
  return ((c - min) / step).round() * step + min;
}

class CustomizerScreen extends StatefulWidget {
  /// Optional starting size (for example the user's available space).
  final double? width;
  final double? depth;
  const CustomizerScreen({super.key, this.width, this.depth});

  @override
  State<CustomizerScreen> createState() => _CustomizerScreenState();
}

class _CustomizerScreenState extends State<CustomizerScreen> {
  late final Future<Pricing> _pricingF = ProductService().getPricing();
  late double _w;
  late double _d;
  late double _h;
  String? _material;
  bool _coloured = false;

  @override
  void initState() {
    super.initState();
    _w = _snap(widget.width ?? 120, _minW, _maxW, _stepW);
    _d = _snap(widget.depth ?? 60, _minD, _maxD, _stepD);
    final userH = context.read<ProfileProvider>().profile?.heightCm;
    _h = userH == null
        ? 72
        : recommendedDeskHeight(userH)
            .roundToDouble()
            .clamp(_minH, _maxH)
            .toDouble();
  }

  Widget _slider(String label, double value, double min, double max,
      int divisions, ValueChanged<double> onChanged) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Expanded(
            child: Text(label,
                style: const TextStyle(
                    fontSize: 14, fontWeight: FontWeight.w700, color: Ds.ink))),
        Text('${value.toStringAsFixed(0)} ${S.t('cm')}',
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
      ]),
      Slider(
        value: value,
        min: min,
        max: max,
        divisions: divisions,
        onChanged: onChanged,
      ),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    context.watch<LocaleProvider>();
    return DeskScaffold(
      appBar: AppBar(title: Text(S.t('cz_title'))),
      body: FutureBuilder<Pricing>(
        future: _pricingF,
        builder: (context, snap) {
          if (snap.hasError) {
            return Center(
                child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(S.t('cz_load_error', {'e': '${snap.error}'}),
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Ds.error)),
            ));
          }
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final pr = snap.data!;
          final materials = pr.materialPrices.keys.toList();
          if (_material == null || !materials.contains(_material)) {
            _material = materials.first;
          }
          final price = customPrice(
            width: _w,
            depth: _d,
            materialPrice: pr.materialPrices[_material]!,
            coloured: _coloured,
            rules: pr,
          );
          return ListView(padding: const EdgeInsets.all(16), children: [
            if (pr.isDefault)
              Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(12),
                decoration: deskPanel(),
                child: Text(S.t('cz_default_note'),
                    style: const TextStyle(fontSize: 13, color: Ds.muted)),
              ),
            Container(
              height: 170,
              alignment: Alignment.center,
              decoration: deskPanel(),
              child: DeskSketch(
                widthCm: _w,
                heightCm: _h,
                size: 130,
                topColor: _coloured ? Ds.ruler : Colors.white,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: deskPanel(),
              child: Column(children: [
                _slider(S.t('cz_width'), _w, _minW, _maxW,
                    ((_maxW - _minW) / _stepW).round(),
                    (v) => setState(() => _w = v)),
                _slider(S.t('cz_depth'), _d, _minD, _maxD,
                    ((_maxD - _minD) / _stepD).round(),
                    (v) => setState(() => _d = v)),
                _slider(S.t('cz_height'), _h, _minH, _maxH,
                    (_maxH - _minH).round(), (v) => setState(() => _h = v)),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(S.t('cz_height_note'),
                      style: const TextStyle(fontSize: 12, color: Ds.muted)),
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<String>(
                  value: _material,
                  decoration: deskInput(S.t('cz_material')),
                  items: [
                    for (final m in materials)
                      DropdownMenuItem(
                          value: m,
                          child: Text('$m — ${money(pr.materialPrices[m]!)}')),
                  ],
                  onChanged: (v) => setState(() => _material = v),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(S.t('cz_colored')),
                  subtitle: Text(
                      S.t('cz_colored_sub', {'p': money(pr.colorSurcharge)})),
                  value: _coloured,
                  onChanged: (v) => setState(() => _coloured = v),
                ),
              ]),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: deskPanel(),
              child: Row(children: [
                Expanded(
                    child: Text(S.t('cz_price'),
                        style:
                            const TextStyle(fontSize: 15, color: Ds.muted))),
                Text(money(price),
                    style: const TextStyle(
                        fontSize: 24, fontWeight: FontWeight.w900)),
              ]),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              icon: const Icon(Icons.add_shopping_cart),
              label: Text(S.t('cz_add')),
              onPressed: () {
                context.read<CartProvider>().add(CartItem(
                      name: S.t('cz_desk_name'),
                      price: price,
                      details: {
                        'custom': true,
                        'widthCm': _w,
                        'depthCm': _d,
                        'heightCm': _h,
                        'material': _material,
                        'coloured': _coloured,
                      },
                    ));
                ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(S.t('added_to_cart'))));
              },
            ),
          ]);
        },
      ),
    );
  }
}
