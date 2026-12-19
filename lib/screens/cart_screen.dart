import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/strings.dart';
import '../providers/cart_provider.dart';
import '../providers/locale_provider.dart';
import '../services/order_service.dart';
import '../theme.dart';
import '../widgets/backdrop.dart';
import '../utils/order_status.dart';
import '../providers/profile_provider.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  bool _busy = false;
  final _address = TextEditingController();

  bool _addressFilled = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Pre-fill the delivery address from the saved profile location.
    final loc = context.read<ProfileProvider>().profile?.location ?? '';
    if (!_addressFilled && loc.isNotEmpty) {
      _address.text = loc;
      _addressFilled = true;
    }
  }

  @override
  void dispose() {
    _address.dispose();
    super.dispose();
  }

  Future<void> _checkout() async {
    final cart = context.read<CartProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    final address = _address.text.trim();
    if (address.isEmpty) {
      messenger.showSnackBar(
        SnackBar(content: Text(S.t('address_required'))),
      );
      return;
    }

    setState(() => _busy = true);
    try {
      final prof = context.read<ProfileProvider>().profile;
      await OrderService().create(uid, cart.items, cart.total, address,
          lat: prof?.locationLat, lng: prof?.locationLng);
      cart.clear();
      _address.clear();
      messenger.showSnackBar(
        SnackBar(content: Text(S.t('order_ok'))),
      );
      navigator.pop();
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text(S.t('order_fail', {'e': e}))),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    context.watch<LocaleProvider>();
    final cart = context.watch<CartProvider>();

    return DeskScaffold(
      appBar: AppBar(title: Text(S.t('cart'))),
      body: cart.items.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  S.t('cart_empty'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Ds.muted),
                ),
              ),
            )
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: cart.items.length,
                    itemBuilder: (context, i) {
                      final item = cart.items[i];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
                        decoration: deskPanel(),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.name,
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    money(item.price),
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: Ds.muted,
                                    ),
                                  ),
                                  if (item.details.isNotEmpty)
                                    Padding(
                                      padding: const EdgeInsets.only(top: 3),
                                      child: Text(orderDetailsText(item.details),
                                          style: const TextStyle(
                                              fontSize: 12, color: Ds.muted)),
                                    ),
                                  const SizedBox(height: 8),
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      _QuantityButton(
                                        tooltip: S.t('decrease_quantity'),
                                        icon: Icons.remove,
                                        onPressed: item.quantity > 1
                                            ? () => context
                                                .read<CartProvider>()
                                                .decrementAt(i)
                                            : null,
                                      ),
                                      Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                        ),
                                        child: Text(
                                          '${item.quantity}',
                                          style: const TextStyle(
                                            fontSize: 15,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                      ),
                                      _QuantityButton(
                                        tooltip: S.t('increase_quantity'),
                                        icon: Icons.add,
                                        onPressed: () => context
                                            .read<CartProvider>()
                                            .incrementAt(i),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              tooltip: S.t('remove'),
                              icon: const Icon(Icons.delete_outline),
                              onPressed: () =>
                                  context.read<CartProvider>().removeAt(i),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                Container(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    border: Border(top: BorderSide(color: Ds.line)),
                  ),
                  child: SafeArea(
                    top: false,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                S.t('total'),
                                style: const TextStyle(
                                  fontSize: 15,
                                  color: Ds.muted,
                                ),
                              ),
                            ),
                            Text(
                              money(cart.total),
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _address,
                          maxLines: 2,
                          decoration: deskInput(S.t('address')),
                        ),
                        const SizedBox(height: 12),
                        FilledButton(
                          onPressed: _busy ? null : _checkout,
                          child: _busy
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Ds.ink,
                                  ),
                                )
                              : Text(S.t('place_order')),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

class _QuantityButton extends StatelessWidget {
  final String tooltip;
  final IconData icon;
  final VoidCallback? onPressed;

  const _QuantityButton({
    required this.tooltip,
    required this.icon,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 34,
      height: 34,
      child: IconButton(
        tooltip: tooltip,
        onPressed: onPressed,
        padding: EdgeInsets.zero,
        visualDensity: VisualDensity.compact,
        style: IconButton.styleFrom(
          foregroundColor: Ds.ink,
          backgroundColor: Ds.woodSoft,
          disabledForegroundColor: Ds.muted.withValues(alpha: 0.45),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(9),
          ),
        ),
        icon: Icon(icon, size: 18),
      ),
    );
  }
}
