import 'package:cloud_firestore/cloud_firestore.dart';
import '../widgets/backdrop.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../services/order_service.dart';
import '../theme.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  late final Stream<List<Map<String, dynamic>>> _stream = OrderService()
      .watchMine(FirebaseAuth.instance.currentUser?.uid ?? '');

  String _status(Object? s) => s == 'new' ? 'Шинэ' : '${s ?? ''}';

  @override
  Widget build(BuildContext context) {
    return DeskScaffold(
      appBar: AppBar(title: const Text('Миний захиалгууд')),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: _stream,
        builder: (context, snap) {
          if (snap.hasError) {
            return Center(
                child: Text('Захиалгыг уншиж чадсангүй: ${snap.error}',
                    style: const TextStyle(color: Ds.error)));
          }
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final orders = snap.data!;
          if (orders.isEmpty) {
            return const Center(
                child: Padding(
              padding: EdgeInsets.all(24),
              child: Text('Захиалга одоогоор алга. Сагснаасаа захиалга өгнө үү.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Ds.muted)),
            ));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: orders.length,
            itemBuilder: (context, i) {
              final o = orders[i];
              final items = (o['items'] as List? ?? [])
                  .map((e) => '${e['name']} ×${e['quantity']}')
                  .join(', ');
              final ts = o['createdAt'] as Timestamp?;
              final date = ts == null
                  ? 'Илгээж байна...'
                  : ts.toDate().toString().substring(0, 16);
              final total = (o['total'] as num? ?? 0);
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(16),
                decoration: deskPanel(),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        Expanded(
                          child: Text(money(total),
                              style: const TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.w800)),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                              color: Ds.rulerSoft,
                              borderRadius: BorderRadius.circular(6)),
                          child: Text(_status(o['status']),
                              style: const TextStyle(
                                  fontSize: 12, fontWeight: FontWeight.w700)),
                        ),
                      ]),
                      const SizedBox(height: 6),
                      Text(items, style: const TextStyle(fontSize: 14)),
                      const SizedBox(height: 4),
                      Text(date,
                          style:
                              const TextStyle(fontSize: 12, color: Ds.muted)),
                    ]),
              );
            },
          );
        },
      ),
    );
  }
}
