import 'package:flutter/material.dart';
import '../widgets/backdrop.dart';
import 'package:provider/provider.dart';
import '../models/product.dart';
import '../providers/cart_provider.dart';
import '../providers/profile_provider.dart';
import '../services/product_service.dart';
import '../theme.dart';
import '../utils/fit_calculator.dart';
import '../widgets/height_ruler.dart';
import '../widgets/product_card.dart';
import '../l10n/strings.dart';
import '../providers/locale_provider.dart';
import 'customizer_screen.dart';

class RecommendScreen extends StatefulWidget {
  const RecommendScreen({super.key});
  @override
  State<RecommendScreen> createState() => _RecommendScreenState();
}

class _RecommendScreenState extends State<RecommendScreen> {
  final _height = TextEditingController();
  final _wallW = TextEditingController();
  final _wallD = TextEditingController();
  final _products = ProductService();
  List<Product> _results = [];
  double? _target;
  String? _error;

  @override
  void initState() {
    super.initState();
    final p = context.read<ProfileProvider>().profile;
    if (p != null) {
      _height.text = p.heightCm?.toString() ?? '';
      _wallW.text = p.wallWidthCm?.toString() ?? '';
      _wallD.text = p.wallDepthCm?.toString() ?? '';
    }
  }

  Future<void> _find() async {
    final h = double.tryParse(_height.text);
    final w = double.tryParse(_wallW.text);
    final d = double.tryParse(_wallD.text);
    if (h == null || w == null || d == null || h < 80 || h > 230) {
      setState(() => _error = S.t('rec_input_error'));
      return;
    }
    final profiles = context.read<ProfileProvider>();
    await profiles.saveFit(h, w, d);
    final all = await _products.getAll();
    setState(() {
      _error = null;
      _target = recommendedDeskHeight(h);
      _results = recommend(all, profiles.profile!);
    });
  }

  @override
  Widget build(BuildContext context) {
    context.watch<LocaleProvider>();
    return DeskScaffold(
      appBar: AppBar(title: Text(S.t('rec_title'))),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        TextField(
            controller: _height,
            keyboardType: TextInputType.number,
            decoration: deskInput(S.t('my_height'), suffix: S.t('cm'))),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(
            child: TextField(
                controller: _wallW,
                keyboardType: TextInputType.number,
                decoration: deskInput(S.t('space_width'), suffix: S.t('cm'))),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: TextField(
                controller: _wallD,
                keyboardType: TextInputType.number,
                decoration: deskInput(S.t('space_depth'), suffix: S.t('cm'))),
          ),
        ]),
        if (_error != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(_error!, style: const TextStyle(color: Ds.error)),
          ),
        const SizedBox(height: 16),
        FilledButton(onPressed: _find, child: Text(S.t('recommend_btn'))),
        if (_target != null) ...[
          const SizedBox(height: 20),
          HeightRuler(target: _target!),
          const SizedBox(height: 16),
          if (_results.isEmpty)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: deskPanel(),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(S.t('rec_none')),
                    const SizedBox(height: 10),
                    OutlinedButton(
                      onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute(
                              builder: (_) => CustomizerScreen(
                                  width: double.tryParse(_wallW.text),
                                  depth: double.tryParse(_wallD.text)))),
                      child: Text(S.t('cz_rec_cta')),
                    ),
                  ]),
            )
          else
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Text(S.t('rec_fits'),
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w700)),
            ),
          for (var i = 0; i < _results.length; i++)
            ProductCard(
              product: _results[i],
              note: i == 0 ? S.t('best_fit') : null,
              onAdd: () {
                context.read<CartProvider>().add(CartItem(
                    name: _results[i].name,
                    price: _results[i].basePrice,
                    productId: _results[i].id));
                ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(S.t('added_to_cart'))));
              },
            ),
        ],
      ]),
    );
  }
}
