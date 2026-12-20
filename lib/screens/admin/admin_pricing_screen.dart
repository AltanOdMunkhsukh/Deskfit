import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/pricing.dart';
import '../../providers/profile_provider.dart';
import '../../services/product_service.dart';
import '../../theme.dart';
import '../../widgets/backdrop.dart';
import '../../l10n/strings.dart';
import '../../providers/locale_provider.dart';
import '../../widgets/admin_search_field.dart';

class AdminPricingScreen extends StatefulWidget {
  const AdminPricingScreen({super.key});
  @override
  State<AdminPricingScreen> createState() => _AdminPricingScreenState();
}

class _AdminPricingScreenState extends State<AdminPricingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _baseWidth = TextEditingController();
  final _baseDepth = TextEditingController();
  final _perWidth = TextEditingController();
  final _perDepth = TextEditingController();
  final _color = TextEditingController();
  final Map<String, TextEditingController> _materials = {};
  bool _loaded = false;
  bool _saving = false;
  String? _loadError;
  String _query = '';

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    try {
      final p = await ProductService().getPricing();
      if (!mounted) return;
      _baseWidth.text = p.baseWidth.toString(); _baseDepth.text = p.baseDepth.toString();
      _perWidth.text = p.perCmWidth.toString(); _perDepth.text = p.perCmDepth.toString(); _color.text = p.colorSurcharge.toString();
      for (final e in p.materialPrices.entries) { _materials[e.key] = TextEditingController(text: e.value.toString()); }
      setState(() { _loaded = true; });
    } catch (e) { if (mounted) setState(() { _loadError = '$e'; _loaded = true; }); }
  }

  @override
  void dispose() {
    _baseWidth.dispose(); _baseDepth.dispose(); _perWidth.dispose(); _perDepth.dispose(); _color.dispose();
    for (final c in _materials.values) { c.dispose(); }
    super.dispose();
  }

  String? _validNumber(String? value) {
    final n = double.tryParse((value ?? '').trim());
    if (n == null || n < 0) return S.t('adm_num_invalid');
    return null;
  }

  Widget _numberField(TextEditingController c, String label) => Padding(padding: const EdgeInsets.only(bottom: 10), child: TextFormField(controller: c, keyboardType: const TextInputType.numberWithOptions(decimal: true), validator: _validNumber, decoration: deskInput(label)));

  void _addMaterial() {
    final name = TextEditingController();
    final price = TextEditingController(text: '0');
    showDialog<void>(context: context, builder: (dialogContext) => AlertDialog(title: Text(S.t('adm_add_material')), content: Column(mainAxisSize: MainAxisSize.min, children: [TextField(controller: name, decoration: deskInput(S.t('adm_material_name'))), const SizedBox(height: 10), TextField(controller: price, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: deskInput(S.t('adm_price_field')))]), actions: [TextButton(onPressed: () => Navigator.pop(dialogContext), child: Text(S.t('adm_cancel'))), FilledButton(onPressed: () { final n = name.text.trim(); final v = double.tryParse(price.text.trim()); if (n.isEmpty || v == null || v < 0 || _materials.containsKey(n)) { ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(S.t('adm_material_invalid')))); return; } setState(() { _materials[n] = TextEditingController(text: v.toString()); }); Navigator.pop(dialogContext); }, child: Text(S.t('adm_add')))]));
  }

  Future<void> _renameMaterial(String oldName) async {
    final c = TextEditingController(text: oldName);
    final next = await showDialog<String>(context: context, builder: (dialogContext) => AlertDialog(title: Text(S.t('adm_rename_material')), content: TextField(controller: c, decoration: deskInput(S.t('adm_new_name'))), actions: [TextButton(onPressed: () => Navigator.pop(dialogContext), child: Text(S.t('adm_cancel'))), FilledButton(onPressed: () => Navigator.pop(dialogContext, c.text.trim()), child: Text(S.t('adm_save')))]));
    if (next == null || next.isEmpty || next == oldName) return;
    if (_materials.containsKey(next)) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(S.t('adm_material_exists')))); return; }
    setState(() { _materials[next] = _materials.remove(oldName)!; });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() { _saving = true; });
    try {
      final p = Pricing(baseWidth: double.parse(_baseWidth.text), baseDepth: double.parse(_baseDepth.text), perCmWidth: double.parse(_perWidth.text), perCmDepth: double.parse(_perDepth.text), colorSurcharge: double.parse(_color.text), materialPrices: _materials.map((k, v) => MapEntry(k, double.parse(v.text.trim()))));
      await ProductService().savePricing(p);
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(S.t('adm_pricing_saved'))));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(S.t('adm_save_failed', {'e': e}))));
    } finally { if (mounted) setState(() { _saving = false; }); }
  }

  @override
  Widget build(BuildContext context) {
    context.watch<LocaleProvider>();
    if (!(context.watch<ProfileProvider>().profile?.isAdmin ?? false)) return DeskScaffold(body: Center(child: Text(S.t('adm_no_access'))));
    return DeskScaffold(appBar: AppBar(title: Text(S.t('adm_pricing'))), body: !_loaded ? const Center(child: CircularProgressIndicator()) : _loadError != null ? Center(child: Padding(padding: const EdgeInsets.all(20), child: Text(S.t('adm_pricing_load_error', {'e': _loadError ?? ''}), style: const TextStyle(color: Ds.error)))) : Form(key: _formKey, child: ListView(padding: const EdgeInsets.all(16), children: [
      Container(padding: const EdgeInsets.all(16), decoration: deskPanel(), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(S.t('adm_price_rules'), style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: Ds.ink)), const SizedBox(height: 12), _numberField(_baseWidth, S.t('adm_base_w')), _numberField(_baseDepth, S.t('adm_base_d')), _numberField(_perWidth, S.t('adm_per_w')), _numberField(_perDepth, S.t('adm_per_d')), _numberField(_color, S.t('adm_color')) ])),
      const SizedBox(height: 14),
      Container(padding: const EdgeInsets.all(16), decoration: deskPanel(), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Row(children: [Expanded(child: Text(S.t('adm_materials'), style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: Ds.ink))), IconButton(onPressed: _addMaterial, icon: const Icon(Icons.add_circle_outline))]), const SizedBox(height: 8), if (_materials.isNotEmpty) Padding(padding: const EdgeInsets.only(bottom: 10), child: AdminSearchField(hint: S.t('adm_search_materials'), onChanged: (q) => setState(() => _query = q))), if (_materials.isEmpty) Text(S.t('adm_no_materials'), style: const TextStyle(color: Ds.muted)), if (_materials.isNotEmpty && !_materials.keys.any((k) => adminMatches(_query, [k]))) Text(S.t('adm_no_results'), style: const TextStyle(color: Ds.muted)), ..._materials.entries.map((e) => Visibility(key: ValueKey(e.key), visible: adminMatches(_query, [e.key]), maintainState: true, child: Padding(padding: const EdgeInsets.only(bottom: 8), child: Row(children: [Expanded(flex: 3, child: Text(e.key, style: const TextStyle(fontWeight: FontWeight.w700))), Expanded(flex: 3, child: TextFormField(controller: e.value, keyboardType: const TextInputType.numberWithOptions(decimal: true), validator: _validNumber, decoration: deskInput(S.t('adm_price_field')))), IconButton(tooltip: S.t('adm_rename'), onPressed: () => _renameMaterial(e.key), icon: const Icon(Icons.edit_outlined)), IconButton(tooltip: S.t('adm_delete'), onPressed: () { setState(() { _materials.remove(e.key)?.dispose(); }); }, icon: const Icon(Icons.delete_outline, color: Ds.error))]))))])),
      const SizedBox(height: 16), FilledButton(onPressed: _saving ? null : _save, child: Text(_saving ? S.t('adm_saving') : S.t('adm_save_changes'))),
    ])),);
  }
}
