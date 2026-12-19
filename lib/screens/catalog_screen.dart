import 'package:flutter/material.dart';
import '../widgets/backdrop.dart';
import 'package:provider/provider.dart';
import '../models/product.dart';
import '../providers/cart_provider.dart';
import '../services/product_service.dart';
import '../theme.dart';
import '../widgets/product_card.dart';

class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key});

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  final Stream<List<Product>> _stream = ProductService().watchAll();

  @override
  Widget build(BuildContext context) {
    return DeskScaffold(
      appBar: AppBar(title: const Text('Каталог')),
      body: StreamBuilder<List<Product>>(
        stream: _stream,
        builder: (context, snap) {
          if (snap.hasError) {
            return Center(
                child: Text('Каталогийг уншиж чадсангүй: ${snap.error}',
                    style: const TextStyle(color: Ds.error)));
          }
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final products = snap.data!;
          if (products.isEmpty) {
            return const Center(
                child: Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                  'Каталог хоосон байна. Ширээ нэмэгдсэний дараа энд харагдана.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Ds.muted)),
            ));
          }
          return ListView(padding: const EdgeInsets.all(16), children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Text('${products.length} ширээ',
                  style: const TextStyle(fontSize: 13, color: Ds.muted)),
            ),
            for (final p in products)
              ProductCard(
                product: p,
                onAdd: () {
                  context
                      .read<CartProvider>()
                      .add(CartItem(name: p.name, price: p.basePrice));
                  ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Сагсанд нэмэгдлээ')));
                },
              ),
          ]);
        },
      ),
    );
  }
}
