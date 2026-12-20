import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../models/product.dart';
import '../../providers/profile_provider.dart';
import '../../services/product_service.dart';
import '../../services/image_store.dart';
import '../../widgets/admin_search_field.dart';
import '../../widgets/product_image.dart';
import '../../theme.dart';
import '../../widgets/backdrop.dart';
import '../../l10n/strings.dart';
import '../../providers/locale_provider.dart';

class AdminProductsScreen extends StatefulWidget {
  const AdminProductsScreen({super.key});
  @override
  State<AdminProductsScreen> createState() => _AdminProductsScreenState();
}

class _AdminProductsScreenState extends State<AdminProductsScreen> {
  String _query = '';

  void _message(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _form(BuildContext context, {Product? product}) async {
    final result = await showDialog<Product>(
      context: context,
      builder: (_) => _ProductFormDialog(product: product),
    );
    if (result == null) return;
    try {
      if (product == null) {
        await ProductService().add(result);
      } else {
        await ProductService().update(result);
      }
      if (context.mounted) _message(context, product == null ? S.t('adm_product_added') : S.t('adm_changes_saved'));
    } catch (e) {
      if (context.mounted) _message(context, S.t('adm_save_failed', {'e': e}));
    }
  }

  Future<void> _delete(BuildContext context, Product product) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(S.t('adm_delete_title')),
        content: Text(S.t('adm_delete_body', {'name': product.name})),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: Text(S.t('adm_cancel'))),
          FilledButton(onPressed: () => Navigator.pop(dialogContext, true), child: Text(S.t('adm_delete'))),
        ],
      ),
    );
    if (yes != true) return;
    try {
      await ProductService().delete(product.id);
      if (context.mounted) _message(context, S.t('adm_product_deleted'));
    } catch (e) {
      if (context.mounted) _message(context, S.t('adm_delete_failed', {'e': e}));
    }
  }

  @override
  Widget build(BuildContext context) {
    context.watch<LocaleProvider>();
    if (!(context.watch<ProfileProvider>().profile?.isAdmin ?? false)) {
      return DeskScaffold(body: Center(child: Text(S.t('adm_no_access'))));
    }
    return DeskScaffold(
      appBar: AppBar(title: Text(S.t('adm_manage_products'))),
      body: StreamBuilder<List<Product>>(
        stream: ProductService().watchAll(),
        builder: (context, snapshot) {
          if (snapshot.hasError) return Center(child: Padding(padding: const EdgeInsets.all(20), child: Text(S.t('adm_products_load_error', {'e': '${snapshot.error}'}), style: const TextStyle(color: Ds.error))));
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          final products = snapshot.data!;
          if (products.isEmpty) return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [Text(S.t('adm_no_products')), const SizedBox(height: 12), FilledButton.icon(onPressed: () => _form(context), icon: const Icon(Icons.add), label: Text(S.t('adm_add_product')))]));
          final shown = products.where((p) => adminMatches(_query, [p.name, p.material, p.description])).toList();
          return ListView(padding: const EdgeInsets.all(16), children: [
            Row(children: [
              Expanded(child: AdminSearchField(hint: S.t('adm_search_products'), onChanged: (q) => setState(() => _query = q))),
              const SizedBox(width: 12),
              // The app theme makes filled buttons full-width; give this one a normal width so it fits beside the search box.
              FilledButton.icon(style: FilledButton.styleFrom(minimumSize: const Size(0, 54)), onPressed: () => _form(context), icon: const Icon(Icons.add), label: Text(S.t('adm_add'))),
            ]),
            const SizedBox(height: 12),
            if (_query.isNotEmpty) Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(shown.isEmpty ? S.t('adm_no_results') : S.t('adm_results', {'shown': shown.length, 'total': products.length}), style: const TextStyle(color: Ds.muted))),
            ...shown.map((p) => Container(margin: const EdgeInsets.only(bottom: 10), padding: const EdgeInsets.all(14), decoration: deskPanel(), child: Row(children: [
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(p.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: Ds.ink)), const SizedBox(height: 4), Text('${p.widthCm} × ${p.depthCm} ${S.t('cm')} · ${p.material}', style: const TextStyle(color: Ds.muted)), Text(S.t('adm_stock_line', {'price': money(p.basePrice), 'n': p.stock}), style: const TextStyle(fontWeight: FontWeight.w700))])),
              IconButton(tooltip: S.t('adm_edit'), onPressed: () => _form(context, product: p), icon: const Icon(Icons.edit_outlined)),
              IconButton(tooltip: S.t('adm_delete'), onPressed: () => _delete(context, p), icon: const Icon(Icons.delete_outline, color: Ds.error)),
            ]))),
          ]);
        },
      ),
    );
  }
}

class _ProductFormDialog extends StatefulWidget {
  final Product? product;
  const _ProductFormDialog({this.product});
  @override
  State<_ProductFormDialog> createState() => _ProductFormDialogState();
}

class _ProductFormDialogState extends State<_ProductFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final Map<String, TextEditingController> _c;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final p = widget.product;
    _c = {
      'name': TextEditingController(text: p?.name ?? ''),
      'description': TextEditingController(text: p?.description ?? ''),
      'width': TextEditingController(text: p?.widthCm.toString() ?? ''),
      'depth': TextEditingController(text: p?.depthCm.toString() ?? ''),
      'minHeight': TextEditingController(text: p?.minHeightCm.toString() ?? ''),
      'maxHeight': TextEditingController(text: p?.maxHeightCm.toString() ?? ''),
      'material': TextEditingController(text: p?.material ?? ''),
      'price': TextEditingController(text: p?.basePrice.toString() ?? ''),
      'images': TextEditingController(text: p?.imageUrls.where((u) => !ImageStore.isStored(u)).join('\n') ?? ''),
      'stock': TextEditingController(text: p?.stock.toString() ?? '0'),
    };
    _stored = [...?p?.imageUrls.where(ImageStore.isStored)];
    _c['images']!.addListener(_onImagesChanged);
  }

  bool _uploading = false;
  /// Photos uploaded into Firestore (`fsimg:` refs); pasted URLs stay in the text field.
  late List<String> _stored;

  void _onImagesChanged() => setState(() {});

  List<String> get _imageUrls => [..._stored, ..._pastedUrls];

  List<String> get _pastedUrls => _c['images']!.text.split('\n').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();

  void _removeImage(String ref) {
    if (ImageStore.isStored(ref)) {
      setState(() => _stored.remove(ref));
    } else {
      _c['images']!.text = (_pastedUrls..remove(ref)).join('\n');
    }
  }

  void _toast(String message) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));

  Future<void> _pickAndUpload() async {
    final List<XFile> files;
    try {
      files = await ImagePicker().pickMultiImage(maxWidth: 1200, maxHeight: 1200, imageQuality: 70);
    } catch (e) {
      _toast(S.t('adm_upload_failed', {'e': e}));
      return;
    }
    if (files.isEmpty || !mounted) return;
    setState(() => _uploading = true);
    final store = ImageStore();
    for (final file in files) {
      try {
        final bytes = await file.readAsBytes();
        if (bytes.length > ImageStore.maxBytes) {
          if (mounted) _toast(S.t('adm_upload_too_big', {'name': file.name}));
          continue;
        }
        final ref = await store.save(bytes, contentType: file.mimeType);
        if (!mounted) return;
        setState(() => _stored.add(ref));
      } catch (e) {
        if (mounted) _toast(S.t('adm_upload_failed', {'e': e}));
      }
    }
    if (mounted) setState(() => _uploading = false);
  }

  Widget _photos() {
    final urls = _imageUrls;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        if (urls.isNotEmpty)
          SizedBox(
            height: 84,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: urls.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, i) => Stack(children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: ProductImage(urls[i], width: 84, height: 84,
                      fallback: Container(width: 84, height: 84, color: Ds.muted.withValues(alpha: 0.15), child: const Icon(Icons.broken_image_outlined, color: Ds.muted))),
                ),
                Positioned(
                  top: 2,
                  right: 2,
                  child: Material(
                    color: Colors.black54,
                    shape: const CircleBorder(),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: _uploading ? null : () => _removeImage(urls[i]),
                      child: Padding(padding: const EdgeInsets.all(3), child: Tooltip(message: S.t('remove'), child: const Icon(Icons.close, size: 16, color: Colors.white))),
                    ),
                  ),
                ),
              ]),
            ),
          ),
        const SizedBox(height: 8),
        Row(children: [
          OutlinedButton.icon(
            onPressed: _uploading || _saving ? null : _pickAndUpload,
            icon: _uploading ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.add_photo_alternate_outlined),
            label: Text(_uploading ? S.t('adm_uploading') : S.t('adm_upload_photos')),
          ),
          const SizedBox(width: 10),
          Expanded(child: Text(S.t('adm_photos_hint'), style: const TextStyle(fontSize: 12, color: Ds.muted))),
        ]),
      ]),
    );
  }

  @override
  void dispose() { _c['images']!.removeListener(_onImagesChanged); for (final c in _c.values) { c.dispose(); } super.dispose(); }

  String? _required(String? v) => v == null || v.trim().isEmpty ? S.t('adm_required') : null;
  String? _number(String? v, {bool integer = false}) {
    if (v == null || v.trim().isEmpty) return S.t('adm_enter_value');
    final n = integer ? int.tryParse(v.trim()) : double.tryParse(v.trim());
    if (n == null || n < 0) return S.t('adm_num_invalid');
    return null;
  }

  Widget _field(String key, String label, {int lines = 1, bool numeric = false, bool integer = false, bool optional = false}) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: TextFormField(controller: _c[key], maxLines: lines, keyboardType: numeric ? const TextInputType.numberWithOptions(decimal: true) : TextInputType.text, decoration: deskInput(label), validator: numeric ? (v) => _number(v, integer: integer) : (optional ? null : _required)),
  );

  void _submit() {
    if (_uploading) return;
    if (!_formKey.currentState!.validate()) return;
    final width = double.parse(_c['width']!.text.trim());
    final depth = double.parse(_c['depth']!.text.trim());
    final minH = double.parse(_c['minHeight']!.text.trim());
    final maxH = double.parse(_c['maxHeight']!.text.trim());
    if (maxH < minH) { ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(S.t('adm_max_lt_min')))); return; }
    final urls = _imageUrls;
    final p = Product(id: widget.product?.id ?? '', name: _c['name']!.text.trim(), description: _c['description']!.text.trim(), widthCm: width, depthCm: depth, minHeightCm: minH, maxHeightCm: maxH, material: _c['material']!.text.trim(), basePrice: double.parse(_c['price']!.text.trim()), imageUrls: urls, stock: int.parse(_c['stock']!.text.trim()));
    Navigator.pop(context, p);
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.product == null ? S.t('adm_new_product') : S.t('adm_edit_product')),
    content: SizedBox(width: 480, child: SingleChildScrollView(child: Form(key: _formKey, child: Column(mainAxisSize: MainAxisSize.min, children: [
      _field('name', S.t('name')), _field('description', S.t('f_desc'), lines: 3),
      _field('width', S.t('f_width'), numeric: true), _field('depth', S.t('f_depth'), numeric: true),
      _field('minHeight', S.t('f_min_h'), numeric: true), _field('maxHeight', S.t('f_max_h'), numeric: true),
      _field('material', S.t('f_material')), _field('price', S.t('adm_price_field'), numeric: true), _field('stock', S.t('f_stock'), numeric: true, integer: true),
      _photos(),
      _field('images', S.t('f_images'), lines: 3, optional: true),
    ])))),
    actions: [TextButton(onPressed: _saving ? null : () => Navigator.pop(context), child: Text(S.t('adm_cancel'))), FilledButton(onPressed: _saving || _uploading ? null : _submit, child: Text(S.t('adm_save')))],
  );
}
