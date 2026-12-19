import 'package:firebase_auth/firebase_auth.dart';
import '../widgets/backdrop.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';
import '../services/order_service.dart';
import '../theme.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  bool _busy = false;

  Future<void> _checkout() async {
    final cart = context.read<CartProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    setState(() => _busy = true);
    try {
      await OrderService().create(uid, cart.items, cart.total);
      cart.clear();
      messenger.showSnackBar(
          const SnackBar(content: Text('Захиалга амжилттай бүртгэгдлээ')));
      navigator.pop();
    } catch (e) {
      messenger.showSnackBar(
          SnackBar(content: Text('Захиалга илгээж чадсангүй: $e')));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    return DeskScaffold(
      appBar: AppBar(title: const Text('Сагс')),
      body: cart.items.isEmpty
          ? const Center(
              child: Padding(
              padding: EdgeInsets.all(24),
              child: Text('Сагс хоосон байна. Каталогоос ширээ нэмнэ үү.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Ds.muted)),
            ))
          : Column(children: [
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: cart.items.length,
                  itemBuilder: (context, i) {
                    final item = cart.items[i];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
                      decoration: deskPanel(),
                      child: Row(children: [
                        Expanded(
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(item.name,
                                    style: const TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700)),
                                const SizedBox(height: 2),
                                Text('${money(item.price)} × ${item.quantity}',
                                    style: const TextStyle(
                                        fontSize: 13, color: Ds.muted)),
                              ]),
                        ),
                        IconButton(
                          tooltip: 'Хасах',
                          icon: const Icon(Icons.delete_outline),
                          onPressed: () =>
                              context.read<CartProvider>().removeAt(i),
                        ),
                      ]),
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
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Row(children: [
                      const Expanded(
                          child: Text('Нийт дүн',
                              style: TextStyle(fontSize: 15, color: Ds.muted))),
                      Text(money(cart.total),
                          style: const TextStyle(
                              fontSize: 22, fontWeight: FontWeight.w800)),
                    ]),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: _busy ? null : _checkout,
                      child: _busy
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2, color: Ds.ink))
                          : const Text('Захиалга өгөх'),
                    ),
                  ]),
                ),
              ),
            ]),
    );
  }
}
