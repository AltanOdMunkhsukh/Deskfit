import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/strings.dart';
import '../models/product.dart';
import '../providers/locale_provider.dart';
import '../theme.dart';
import 'desk_sketch.dart';

class ProductCard extends StatelessWidget {
  final Product product;
  final VoidCallback onAdd;
  final VoidCallback? onTap;
  final String? note;

  const ProductCard({
    super.key,
    required this.product,
    required this.onAdd,
    this.onTap,
    this.note,
  });

  @override
  Widget build(BuildContext context) {
    final p = product;
    context.watch<LocaleProvider>();

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: deskPanel(),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Thumb(product: p),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (note != null)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: Ds.ruler,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              note!,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: Ds.ink,
                              ),
                            ),
                          ),
                        ),
                      Text(
                        p.name,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: Ds.ink,
                          letterSpacing: -0.3,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        S.t('size_height', {
                          'w': p.widthCm.toStringAsFixed(0),
                          'd': p.depthCm.toStringAsFixed(0),
                          'min': p.minHeightCm.toStringAsFixed(0),
                          'max': p.maxHeightCm.toStringAsFixed(0),
                        }),
                        style: const TextStyle(fontSize: 13, color: Ds.muted),
                      ),
                      if (p.material.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: Ds.woodSoft,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            p.material,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: Ds.ink,
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 7),
                      Text(
                        p.stock > 0
                            ? S.t('product_stock_count', {'n': p.stock})
                            : S.t('product_out_of_stock'),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: p.stock > 0 ? Ds.muted : Ds.error,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              money(p.basePrice),
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w900,
                                color: Ds.ink,
                                letterSpacing: -0.5,
                              ),
                            ),
                          ),
                          IconButton.filled(
                            onPressed: p.stock > 0 ? onAdd : null,
                            icon: const Icon(Icons.add_shopping_cart),
                            tooltip: S.t('add_to_cart'),
                            style: IconButton.styleFrom(
                              backgroundColor: Ds.ink,
                              foregroundColor: Ds.ruler,
                              disabledBackgroundColor: Ds.line,
                              disabledForegroundColor: Ds.muted,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Thumb extends StatelessWidget {
  final Product product;
  const _Thumb({required this.product});

  @override
  Widget build(BuildContext context) {
    final url = product.imageUrls.firstWhere(
      (u) => u.trim().isNotEmpty,
      orElse: () => '',
    );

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
          : Image.network(
              url,
              width: 92,
              height: 92,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => sketch,
            ),
    );
  }
}
