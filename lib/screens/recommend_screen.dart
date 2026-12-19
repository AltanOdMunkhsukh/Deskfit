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
    if (p != null && p.hasFitData) {
      _height.text = p.heightCm!.toString();
      _wallW.text = p.wallWidthCm!.toString();
      _wallD.text = p.wallDepthCm!.toString();
    }
  }

  Future<void> _find() async {
    final h = double.tryParse(_height.text);
    final w = double.tryParse(_wallW.text);
    final d = double.tryParse(_wallD.text);
    if (h == null || w == null || d == null || h < 80 || h > 230) {
      setState(() => _error = 'Өндөр, өргөн, гүнийг зөв оруулна уу.');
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
    return DeskScaffold(
      appBar: AppBar(title: const Text('Надад тохирох ширээ')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        TextField(
            controller: _height,
            keyboardType: TextInputType.number,
            decoration: deskInput('Миний өндөр', suffix: 'см')),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(
            child: TextField(
                controller: _wallW,
                keyboardType: TextInputType.number,
                decoration: deskInput('Зайн өргөн', suffix: 'см')),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: TextField(
                controller: _wallD,
                keyboardType: TextInputType.number,
                decoration: deskInput('Зайн гүн', suffix: 'см')),
          ),
        ]),
        if (_error != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(_error!, style: const TextStyle(color: Ds.error)),
          ),
        const SizedBox(height: 16),
        FilledButton(onPressed: _find, child: const Text('Санал болгох')),
        if (_target != null) ...[
          const SizedBox(height: 20),
          HeightRuler(target: _target!),
          const SizedBox(height: 16),
          if (_results.isEmpty)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: deskPanel(),
              child: const Text(
                  'Таны зайд багтах бэлэн ширээ олдсонгүй. Захиалгаар хийлгэх боломжтой.'),
            )
          else
            const Padding(
              padding: EdgeInsets.only(bottom: 10),
              child: Text('Таны зайд багтах ширээ',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            ),
          for (var i = 0; i < _results.length; i++)
            ProductCard(
              product: _results[i],
              note: i == 0 ? 'Хамгийн тохиромжтой' : null,
              onAdd: () {
                context.read<CartProvider>().add(CartItem(
                    name: _results[i].name, price: _results[i].basePrice));
                ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Сагсанд нэмэгдлээ')));
              },
            ),
        ],
      ]),
    );
  }
}
