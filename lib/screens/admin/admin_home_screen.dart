import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../l10n/strings.dart';
import '../../providers/locale_provider.dart';
import '../../theme.dart';
import '../../widgets/backdrop.dart';
import 'admin_orders_screen.dart';
import 'admin_pricing_screen.dart';
import 'admin_products_screen.dart';

class AdminHomeScreen extends StatelessWidget {
  const AdminHomeScreen({super.key});

  void _open(BuildContext context, Widget page) => Navigator.push(context, MaterialPageRoute(builder: (_) => page));

  @override
  Widget build(BuildContext context) {
    context.watch<LocaleProvider>();
    return DeskScaffold(
      appBar: AppBar(title: Text(S.t('adm_title'))),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Text(S.t('adm_home_title'), style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, letterSpacing: -0.7, color: Ds.ink)),
        const SizedBox(height: 8),
        Text(S.t('adm_home_sub'), style: const TextStyle(color: Ds.muted)),
        const SizedBox(height: 20),
        _AdminTile(icon: Icons.inventory_2_outlined, title: S.t('adm_products'), subtitle: S.t('adm_products_sub'), onTap: () => _open(context, const AdminProductsScreen())),
        _AdminTile(icon: Icons.receipt_long_outlined, title: S.t('adm_orders'), subtitle: S.t('adm_orders_sub'), onTap: () => _open(context, const AdminOrdersScreen())),
        _AdminTile(icon: Icons.price_change_outlined, title: S.t('adm_pricing'), subtitle: S.t('adm_pricing_sub'), onTap: () => _open(context, const AdminPricingScreen())),
      ]),
    );
  }
}

class _AdminTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  const _AdminTile({required this.icon, required this.title, required this.subtitle, required this.onTap});
  @override
  Widget build(BuildContext context) => Container(margin: const EdgeInsets.only(bottom: 12), decoration: deskPanel(), child: ListTile(contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10), leading: Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: Ds.rulerSoft, borderRadius: BorderRadius.circular(12)), child: Icon(icon, color: Ds.ink)), title: Text(title, style: const TextStyle(fontWeight: FontWeight.w900, color: Ds.ink)), subtitle: Text(subtitle, style: const TextStyle(color: Ds.muted)), trailing: const Icon(Icons.chevron_right, color: Ds.ink), onTap: onTap));
}
