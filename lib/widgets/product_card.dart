import 'package:flutter/material.dart';
import '../models/product.dart';
import '../theme.dart';
import 'desk_sketch.dart';

class ProductCard extends StatelessWidget {
  final Product product;
  final VoidCallback onAdd;
  final String? note;
  const ProductCard(
      {super.key, required this.product, required this.onAdd, this.note});

  @override
  Widget build(BuildContext context) {
    final p = product;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: deskPanel(),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _Thumb(product: p),
        const SizedBox(width: 14),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            if (note != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                      color: Ds.ruler,
                      borderRadius: BorderRadius.circular(20)),
                  child: Text(note!,
                      style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: Ds.ink)),
                ),
              ),
            Text(p.name,
                style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: Ds.ink,
                    letterSpacing: -0.3)),
            const SizedBox(height: 4),
            Text(
                '${p.widthCm.toStringAsFixed(0)}×${p.depthCm.toStringAsFixed(0)} см, '
                'өндөр ${p.minHeightCm.toStringAsFixed(0)}–${p.maxHeightCm.toStringAsFixed(0)} см',
                style: const TextStyle(fontSize: 13, color: Ds.muted)),
            if (p.material.isNotEmpty) ...[
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                    color: Ds.woodSoft, borderRadius: BorderRadius.circular(6)),
                child: Text(p.material,
                    style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Ds.ink)),
              ),
            ],
            const SizedBox(height: 8),
            Row(children: [
              Expanded(
                child: Text(money(p.basePrice),
                    style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        color: Ds.ink,
                        letterSpacing: -0.5)),
              ),
              IconButton.filled(
                onPressed: onAdd,
                icon: const Icon(Icons.add_shopping_cart),
                tooltip: 'Сагсанд нэмэх',
                style: IconButton.styleFrom(
                    backgroundColor: Ds.ink, foregroundColor: Ds.ruler),
              ),
            ]),
          ]),
        ),
      ]),
    );
  }
}

class _Thumb extends StatelessWidget {
  final Product product;
  const _Thumb({required this.product});

  @override
  Widget build(BuildContext context) {
    final url = product.imageUrls
        .firstWhere((u) => u.trim().isNotEmpty, orElse: () => '');
    final sketch = Container(
      width: 92,
      height: 92,
      color: Ds.woodSoft,
      child: DeskSketch(
        size: 92,
        widthCm: product.widthCm,
        heightCm: (product.minHeightCm + product.maxHeightCm) / 2,
      ),
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: url.isEmpty
          ? sketch
          : Image.network(url,
              width: 92,
              height: 92,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => sketch),
    );
  }
}
