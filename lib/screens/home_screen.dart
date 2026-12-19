import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';
import '../providers/profile_provider.dart';
import '../services/auth_service.dart';
import '../theme.dart';
import '../widgets/carousel.dart';
import '../widgets/desk_sketch.dart';
import 'cart_screen.dart';
import 'catalog_screen.dart';
import 'orders_screen.dart';
import 'recommend_screen.dart';
import 'admin/admin_home_screen.dart';
import 'profile_screen.dart';
import '../l10n/strings.dart';
import '../providers/locale_provider.dart';
import '../widgets/lang_toggle.dart';
import 'customizer_screen.dart';

const _glass = Color(0x2EFFFFFF);
const _glassLine = Color(0x33FFFFFF);

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void _open(BuildContext context, Widget screen) =>
      Navigator.push(context, MaterialPageRoute(builder: (_) => screen));

  @override
  Widget build(BuildContext context) {
    context.watch<LocaleProvider>();
    final profile = context.watch<ProfileProvider>().profile;
    final cart = context.watch<CartProvider>();
    final name = profile?.name ?? '';
    return Scaffold(
      backgroundColor: Ds.ink,
      body: Stack(children: [
        const Positioned.fill(child: BackgroundCarousel()),
        SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
            children: [
              Row(children: [
                const SizedBox(width: 4),
                const Text('DeskFit',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.5)),
                const Spacer(),
                const LangToggle(),
                const SizedBox(width: 4),
                IconButton(
                  tooltip: S.t('profile_title'),
                  color: Colors.white,
                  icon: const Icon(Icons.account_circle_outlined),
                  onPressed: () => _open(context, const ProfileScreen()),
                ),
                IconButton(
                  tooltip: S.t('cart'),
                  color: Colors.white,
                  icon: Badge(
                    label: Text('${cart.items.length}'),
                    isLabelVisible: cart.items.isNotEmpty,
                    child: const Icon(Icons.shopping_cart_outlined),
                  ),
                  onPressed: () => _open(context, const CartScreen()),
                ),
                IconButton(
                  tooltip: S.t('logout'),
                  color: Colors.white,
                  icon: const Icon(Icons.logout),
                  onPressed: () {
                    context.read<ProfileProvider>().clear();
                    AuthService().logout();
                  },
                ),
              ]),
              const SizedBox(height: 36),
              Padding(
                padding: const EdgeInsets.only(left: 4),
                child: Text(S.t('hello'),
                    style:
                        const TextStyle(color: Colors.white70, fontSize: 18)),
              ),
              Padding(
                padding: const EdgeInsets.only(left: 4, right: 60),
                child: Text(name.isEmpty ? S.t('friend') : name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 42,
                        height: 1.03,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -1.5)),
              ),
              const SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.only(left: 4),
                child: Text(S.t('home_sub'),
                    style:
                        const TextStyle(color: Colors.white70, fontSize: 15)),
              ),
              const SizedBox(height: 56),
              Material(
                color: Ds.ruler,
                borderRadius: BorderRadius.circular(24),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => _open(context, const RecommendScreen()),
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Row(children: [
                      Expanded(
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(S.t('find_my_desk'),
                                  style: TextStyle(
                                      color: Ds.ink,
                                      fontSize: 23,
                                      height: 1.1,
                                      fontWeight: FontWeight.w900,
                                      letterSpacing: -0.5)),
                              const SizedBox(height: 6),
                              Text(S.t('find_my_desk_sub'),
                                  style: TextStyle(
                                      color: Ds.ink,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w500)),
                              const SizedBox(height: 16),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 9),
                                decoration: BoxDecoration(
                                    color: Ds.ink,
                                    borderRadius: BorderRadius.circular(30)),
                                child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(S.t('start'),
                                          style: const TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.w800)),
                                      const SizedBox(width: 8),
                                      const Icon(Icons.arrow_forward,
                                          color: Colors.white, size: 16),
                                    ]),
                              ),
                            ]),
                      ),
                      const SizedBox(width: 8),
                      const DeskSketch(
                        widthCm: 140,
                        heightCm: 74,
                        size: 104,
                        topColor: Colors.white,
                        legColor: Ds.ink,
                      ),
                    ]),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(children: [
                Expanded(
                    child: _Tile(
                  icon: Icons.grid_view_rounded,
                  label: S.t('catalog'),
                  sub: S.t('all_desks'),
                  onTap: () => _open(context, const CatalogScreen()),
                )),
                const SizedBox(width: 12),
                Expanded(
                    child: _Tile(
                  icon: Icons.receipt_long_rounded,
                  label: S.t('orders_tile'),
                  sub: S.t('my_history'),
                  onTap: () => _open(context, const OrdersScreen()),
                )),
              ]),
              const SizedBox(height: 12),
              _Tile(
                icon: Icons.tune_rounded,
                label: S.t('cz_tile'),
                sub: S.t('cz_tile_sub'),
                onTap: () => _open(context, const CustomizerScreen()),
              ),
              const SizedBox(height: 12),
              Material(
                color: _glass,
                clipBehavior: Clip.antiAlias,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                    side: const BorderSide(color: _glassLine)),
                child: InkWell(
                  onTap: () => _open(context, const CartScreen()),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: const BoxDecoration(
                            color: Ds.ruler, shape: BoxShape.circle),
                        child: const Icon(Icons.shopping_cart_rounded,
                            color: Ds.ink, size: 20),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                            cart.items.isEmpty
                                ? S.t('cart_empty_short')
                                : S.t('cart_n_items',
                                    {'n': cart.items.length}),
                            style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: Colors.white)),
                      ),
                      if (cart.items.isNotEmpty)
                        Text(money(cart.total),
                            style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w900,
                                color: Colors.white)),
                    ]),
                  ),
                ),
              ),
              if (profile?.isAdmin ?? false) ...[
                const SizedBox(height: 16),
                Material(
                  color: _glass,
                  clipBehavior: Clip.antiAlias,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                    side: const BorderSide(color: _glassLine),
                  ),
                  child: InkWell(
                    onTap: () => _open(context, const AdminHomeScreen()),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(children: [
                        const Icon(Icons.admin_panel_settings_outlined, color: Ds.ruler, size: 28),
                        SizedBox(width: 12),
                        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(S.t('adm_title'), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 16)),
                          SizedBox(height: 3),
                          Text(S.t('adm_home_tile_sub'), style: const TextStyle(color: Colors.white70, fontSize: 12)),
                        ])),
                        Icon(Icons.chevron_right, color: Colors.white),
                      ]),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ]),
    );
  }
}

class _Tile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String sub;
  final VoidCallback onTap;
  const _Tile(
      {required this.icon,
      required this.label,
      required this.sub,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: _glass,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: _glassLine)),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                  color: Ds.ruler, borderRadius: BorderRadius.circular(12)),
              child: Icon(icon, color: Ds.ink, size: 22),
            ),
            const SizedBox(height: 18),
            Text(label,
                style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                    letterSpacing: -0.3)),
            const SizedBox(height: 2),
            Text(sub,
                style: const TextStyle(fontSize: 12, color: Colors.white70)),
          ]),
        ),
      ),
    );
  }
}
