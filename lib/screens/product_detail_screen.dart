import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/strings.dart';
import '../models/product.dart';
import '../providers/cart_provider.dart';
import '../providers/locale_provider.dart';
import '../theme.dart';
import '../widgets/backdrop.dart';
import '../widgets/desk_sketch.dart';
import '../widgets/product_image.dart';

class ProductDetailScreen extends StatelessWidget {
  final Product product;

  const ProductDetailScreen({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    context.watch<LocaleProvider>();

    final imageUrls = product.imageUrls
        .map((url) => url.trim())
        .where((url) => url.isNotEmpty)
        .toList();
    final averageHeight = (product.minHeightCm + product.maxHeightCm) / 2;

    return DeskScaffold(
      appBar: AppBar(title: Text(S.t('product_details'))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
        children: [
          _ProductGallery(
            product: product,
            imageUrls: imageUrls,
            averageHeight: averageHeight,
          ),
          const SizedBox(height: 18),
          Text(
            product.name,
            style: const TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w900,
              color: Ds.ink,
              letterSpacing: -0.8,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            money(product.basePrice),
            style: const TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.w900,
              color: Ds.ink,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 22),
          _SectionTitle(title: S.t('product_specifications')),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: deskPanel(),
            child: Column(
              children: [
                _SpecRow(
                  label: S.t('product_width'),
                  value: '${product.widthCm.toStringAsFixed(0)} ${S.t('cm')}',
                ),
                const Divider(height: 20, color: Ds.line),
                _SpecRow(
                  label: S.t('product_depth'),
                  value: '${product.depthCm.toStringAsFixed(0)} ${S.t('cm')}',
                ),
                const Divider(height: 20, color: Ds.line),
                _SpecRow(
                  label: S.t('product_height_range'),
                  value:
                      '${product.minHeightCm.toStringAsFixed(0)}–${product.maxHeightCm.toStringAsFixed(0)} ${S.t('cm')}',
                ),
                const Divider(height: 20, color: Ds.line),
                _SpecRow(
                  label: S.t('product_material'),
                  value: product.material.trim().isEmpty
                      ? S.t('product_no_material')
                      : product.material,
                ),
                const Divider(height: 20, color: Ds.line),
                _SpecRow(
                  label: S.t('product_stock'),
                  value: S.t('product_stock_count', {'n': product.stock}),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          _SectionTitle(title: S.t('product_description')),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: deskPanel(),
            child: Text(
              product.description.trim().isEmpty
                  ? S.t('product_no_description')
                  : product.description.trim(),
              style: const TextStyle(
                fontSize: 15,
                height: 1.55,
                color: Ds.ink,
              ),
            ),
          ),
          const SizedBox(height: 22),
          FilledButton.icon(
            onPressed: product.stock > 0
                ? () {
                    context.read<CartProvider>().add(
                          CartItem(
                            name: product.name,
                            price: product.basePrice,
                            productId: product.id,
                          ),
                        );
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(S.t('added_to_cart'))),
                    );
                  }
                : null,
            icon: Icon(
              product.stock > 0
                  ? Icons.add_shopping_cart
                  : Icons.remove_shopping_cart,
            ),
            label: Text(
              product.stock > 0
                  ? S.t('add_to_cart')
                  : S.t('product_out_of_stock'),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProductGallery extends StatelessWidget {
  final Product product;
  final List<String> imageUrls;
  final double averageHeight;

  const _ProductGallery({
    required this.product,
    required this.imageUrls,
    required this.averageHeight,
  });

  @override
  Widget build(BuildContext context) {
    final fallback = Container(
      color: Ds.woodSoft,
      alignment: Alignment.center,
      child: DeskSketch(
        size: 230,
        widthCm: product.widthCm,
        heightCm: averageHeight,
      ),
    );

    return Container(
      height: 270,
      decoration: deskPanel(),
      clipBehavior: Clip.antiAlias,
      child: imageUrls.isEmpty
          ? fallback
          : PageView.builder(
              itemCount: imageUrls.length,
              itemBuilder: (context, index) => ProductImage(
                imageUrls[index],
                fit: BoxFit.contain,
                fallback: fallback,
              ),
            ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) => Text(
        title,
        style: const TextStyle(
          fontSize: 19,
          fontWeight: FontWeight.w900,
          color: Ds.ink,
          letterSpacing: -0.4,
        ),
      );
}

class _SpecRow extends StatelessWidget {
  final String label;
  final String value;

  const _SpecRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                color: Ds.muted,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(
                fontSize: 14,
                color: Ds.ink,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      );
}
