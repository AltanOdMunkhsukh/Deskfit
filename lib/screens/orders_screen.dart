import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/order_service.dart';
import '../theme.dart';
import '../l10n/strings.dart';
import '../providers/locale_provider.dart';
import '../widgets/backdrop.dart';
import '../utils/order_status.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});
  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  late final Stream<List<Map<String, dynamic>>> _stream = OrderService().watchMine(FirebaseAuth.instance.currentUser?.uid ?? '');

  String _status(Object? value) => statusLabel(value);

  String _date(Timestamp? ts) {
    if (ts == null) return S.t('sending');
    final d = ts.toDate();
    String two(int n) => n.toString().padLeft(2, '0');
    return '${d.year}-${two(d.month)}-${two(d.day)} ${two(d.hour)}:${two(d.minute)}';
  }

  String _details(Object? value) => orderDetailsText(value);

  @override
  Widget build(BuildContext context) {
    context.watch<LocaleProvider>();
    return DeskScaffold(
      appBar: AppBar(title: Text(S.t('my_orders'))),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: _stream,
        builder: (context, snap) {
          if (snap.hasError) return Center(child: Padding(padding: const EdgeInsets.all(20), child: Text(S.t('orders_load_error', {'e': '${snap.error}'}), style: const TextStyle(color: Ds.error))));
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          final orders = snap.data!;
          if (orders.isEmpty) return Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(S.t('orders_empty'), textAlign: TextAlign.center, style: const TextStyle(color: Ds.muted))));
          return ListView.builder(padding: const EdgeInsets.all(16), itemCount: orders.length, itemBuilder: (context, i) {
            final order = orders[i];
            final items = (order['items'] as List? ?? const []).whereType<Map>().toList();
            final ts = order['createdAt'] as Timestamp?;
            final total = (order['total'] as num?) ?? 0;
            return Container(margin: const EdgeInsets.only(bottom: 10), padding: const EdgeInsets.all(16), decoration: deskPanel(), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [Expanded(child: Text(money(total), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: Ds.ink))), Container(padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4), decoration: BoxDecoration(color: Ds.rulerSoft, borderRadius: BorderRadius.circular(7)), child: Text(_status(order['status']), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Ds.ink)))]),
              const SizedBox(height: 10),
              ...items.map((item) {
                final detail = _details(item['details']);
                return Padding(padding: const EdgeInsets.only(bottom: 8), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('${item['name'] ?? S.t('ord_item_default')} ×${item['quantity'] ?? 1}', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)), if (detail.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 3), child: Text(detail, style: const TextStyle(fontSize: 12, color: Ds.muted)))]));
              }),
              if ((order['address'] as String?)?.isNotEmpty ?? false) ...[const SizedBox(height: 2), Text(S.t('address_line', {'a': '${order['address']}'}), style: const TextStyle(fontSize: 13, color: Ds.muted))],
              const SizedBox(height: 5),
              Text(_date(ts), style: const TextStyle(fontSize: 12, color: Ds.muted)),
            ]));
          });
        },
      ),
    );
  }
}
