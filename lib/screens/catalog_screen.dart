import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/strings.dart';
import '../models/product.dart';
import '../providers/cart_provider.dart';
import '../providers/locale_provider.dart';
import '../services/product_service.dart';
import '../theme.dart';
import '../widgets/backdrop.dart';
import '../widgets/product_card.dart';
import 'product_detail_screen.dart';

class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key});

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  final Stream<List<Product>> _stream = ProductService().watchAll();

  String _searchText = '';
  String? _selectedMaterial;
  String _sortOrder = 'default';

  List<Product> _filterAndSort(List<Product> products) {
    final query = _searchText.trim().toLowerCase();

    final filtered = products.where((product) {
      final matchesName =
          query.isEmpty || product.name.toLowerCase().contains(query);
      final matchesMaterial = _selectedMaterial == null ||
          product.material.trim() == _selectedMaterial;
      return matchesName && matchesMaterial;
    }).toList();

    if (_sortOrder == 'price_ascending') {
      filtered.sort((a, b) => a.basePrice.compareTo(b.basePrice));
    } else if (_sortOrder == 'price_descending') {
      filtered.sort((a, b) => b.basePrice.compareTo(a.basePrice));
    }

    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    context.watch<LocaleProvider>();

    return DeskScaffold(
      appBar: AppBar(title: Text(S.t('catalog'))),
      body: StreamBuilder<List<Product>>(
        stream: _stream,
        builder: (context, snap) {
          if (snap.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  S.t('catalog_load_error', {'e': '${snap.error}'}),
                  style: const TextStyle(color: Ds.error),
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final products = snap.data!;
          if (products.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  S.t('catalog_empty'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Ds.muted),
                ),
              ),
            );
          }

          final materials = products
              .map((p) => p.material.trim())
              .where((material) => material.isNotEmpty)
              .toSet()
              .toList()
            ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));

          final visibleProducts = _filterAndSort(products);

          // If a material was removed or renamed in Firestore, clear its filter.
          if (_selectedMaterial != null &&
              !materials.contains(_selectedMaterial)) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) setState(() => _selectedMaterial = null);
            });
          }

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: TextField(
                  onChanged: (value) => setState(() => _searchText = value),
                  textInputAction: TextInputAction.search,
                  decoration: deskInput(S.t('catalog_search')).copyWith(
                    prefixIcon: const Icon(Icons.search, color: Ds.muted),
                    suffixIcon: _searchText.isEmpty
                        ? null
                        : IconButton(
                            tooltip: S.t('clear_search'),
                            onPressed: () => setState(() => _searchText = ''),
                            icon: const Icon(Icons.close),
                          ),
                  ),
                ),
              ),
              if (materials.isNotEmpty)
                SizedBox(
                  height: 48,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(S.t('all_materials')),
                          selected: _selectedMaterial == null,
                          onSelected: (_) =>
                              setState(() => _selectedMaterial = null),
                          selectedColor: Ds.rulerSoft,
                          labelStyle: const TextStyle(
                            color: Ds.ink,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      for (final material in materials)
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(material),
                            selected: _selectedMaterial == material,
                            onSelected: (_) => setState(() {
                              _selectedMaterial =
                                  _selectedMaterial == material ? null : material;
                            }),
                            selectedColor: Ds.rulerSoft,
                            labelStyle: const TextStyle(
                              color: Ds.ink,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        S.t('catalog_results', {
                          'shown': visibleProducts.length,
                          'total': products.length,
                        }),
                        style: const TextStyle(
                          fontSize: 13,
                          color: Ds.muted,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    SizedBox(
                      width: 190,
                      child: DropdownButtonFormField<String>(
                        value: _sortOrder,
                        isExpanded: true,
                        decoration: deskInput(S.t('sort_by')).copyWith(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 8,
                          ),
                        ),
                        items: [
                          DropdownMenuItem(
                            value: 'default',
                            child: Text(
                              S.t('sort_default'),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          DropdownMenuItem(
                            value: 'price_ascending',
                            child: Text(
                              S.t('price_low_high'),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          DropdownMenuItem(
                            value: 'price_descending',
                            child: Text(
                              S.t('price_high_low'),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                        onChanged: (value) {
                          if (value != null) {
                            setState(() => _sortOrder = value);
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: visibleProducts.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Text(
                            S.t('catalog_no_results'),
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: Ds.muted),
                          ),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                        itemCount: visibleProducts.length,
                        itemBuilder: (context, index) {
                          final product = visibleProducts[index];
                          return ProductCard(
                            product: product,
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) =>
                                      ProductDetailScreen(product: product),
                                ),
                              );
                            },
                            onAdd: () {
                              context.read<CartProvider>().add(
                                    CartItem(
                                      name: product.name,
                                      price: product.basePrice,
                                      productId: product.id,
                                    ),
                                  );
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(S.t('added_to_cart')),
                                ),
                              );
                            },
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}
