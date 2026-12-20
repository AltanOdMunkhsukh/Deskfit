import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/profile_provider.dart';
import '../../services/order_service.dart';
import '../../theme.dart';
import '../../widgets/backdrop.dart';
import '../../l10n/strings.dart';
import '../../providers/locale_provider.dart';
import '../../utils/order_status.dart';
import 'package:flutter/services.dart';
import '../../utils/geo.dart';
import '../../widgets/admin_search_field.dart';

class AdminOrdersScreen extends StatefulWidget {
  const AdminOrdersScreen({super.key});
  @override
  State<AdminOrdersScreen> createState() => _AdminOrdersScreenState();
}

class _AdminOrdersScreenState extends State<AdminOrdersScreen> {
  String _query = '';

  static const _statuses = kOrderStatuses;

  Future<void> _changeStatus(BuildContext context, String id, String status) async {
    try {
      await OrderService().updateStatus(id, status);
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(S.t('adm_status_updated'))));
    } catch (e) {
      if (context.mounted) {
        final message = e is StateError
            ? e.message.toString()
            : S.t('adm_status_failed', {'e': e});
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message)),
        );
      }
    }
  }

  String _date(Object? value) {
    if (value is! Timestamp) return S.t('adm_date_pending');
    final d = value.toDate();
    String two(int n) => n.toString().padLeft(2, '0');
    return '${d.year}-${two(d.month)}-${two(d.day)} ${two(d.hour)}:${two(d.minute)}';
  }

  bool _matches(Map<String, dynamic> order) {
    final items = (order['items'] as List? ?? const []).whereType<Map>();
    return adminMatches(_query, [
      order['id'],
      order['userId'],
      order['address'],
      statusLabel(order['status']),
      order['status'],
      money((order['total'] as num?) ?? 0),
      _date(order['createdAt']),
      ...items.map((i) => i['name']),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    context.watch<LocaleProvider>();
    if (!(context.watch<ProfileProvider>().profile?.isAdmin ?? false)) return DeskScaffold(body: Center(child: Text(S.t('adm_no_access'))));
    return DeskScaffold(
      appBar: AppBar(title: Text(S.t('adm_orders_title'))),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: OrderService().watchAll(),
        builder: (context, snapshot) {
          if (snapshot.hasError) return Center(child: Padding(padding: const EdgeInsets.all(20), child: Text(S.t('orders_load_error', {'e': '${snapshot.error}'}), style: const TextStyle(color: Ds.error))));
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          final all = snapshot.data!;
          if (all.isEmpty) return Center(child: Text(S.t('adm_no_orders'), style: const TextStyle(color: Ds.muted)));
          final orders = all.where(_matches).toList();
          return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Padding(padding: const EdgeInsets.fromLTRB(16, 16, 16, 0), child: AdminSearchField(hint: S.t('adm_search_orders'), onChanged: (q) => setState(() => _query = q))),
            if (_query.isNotEmpty) Padding(padding: const EdgeInsets.fromLTRB(16, 8, 16, 0), child: Text(orders.isEmpty ? S.t('adm_no_results') : S.t('adm_results', {'shown': orders.length, 'total': all.length}), style: const TextStyle(color: Ds.muted))),
            Expanded(child: ListView.builder(padding: const EdgeInsets.all(16), itemCount: orders.length, itemBuilder: (context, index) {
            final order = orders[index];
            final id = '${order['id']}';
            final status = _statuses.contains(order['status']) ? order['status'] as String : 'new';
            final items = (order['items'] as List? ?? const []).whereType<Map>().toList();
            return Container(margin: const EdgeInsets.only(bottom: 12), padding: const EdgeInsets.all(16), decoration: deskPanel(), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [Expanded(child: Text(money((order['total'] as num?) ?? 0), style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w900, color: Ds.ink))), Text(_date(order['createdAt']), style: const TextStyle(fontSize: 11, color: Ds.muted))]),
              const SizedBox(height: 6),
              Text(S.t('adm_customer', {'u': '${order['userId'] ?? S.t('status_unknown')}'}), style: const TextStyle(fontSize: 12, color: Ds.muted)),
              if ((order['address'] as String?)?.isNotEmpty ?? false) Text(S.t('address_line', {'a': '${order['address']}'}), style: const TextStyle(fontSize: 13, color: Ds.muted)),
              if (order['geo'] is GeoPoint) _GeoRow(order['geo'] as GeoPoint),
              const Divider(height: 20),
              ...items.map((item) {
                final details = item['details'];
                final detailText = details is Map && details.isNotEmpty ? orderDetailsText(details) : '';
                return Padding(padding: const EdgeInsets.only(bottom: 8), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('${item['name'] ?? S.t('ord_item_default')} ×${item['quantity'] ?? 1}', style: const TextStyle(fontWeight: FontWeight.w700)), if (detailText.isNotEmpty) Text(detailText, style: const TextStyle(fontSize: 12, color: Ds.muted))]));
              }),
              const SizedBox(height: 8),
              Row(children: [Text(S.t('adm_status_label'), style: const TextStyle(fontWeight: FontWeight.w700)), const SizedBox(width: 12), Expanded(child: DropdownButtonFormField<String>(value: status, decoration: deskInput(''), items: _statuses.map((s) => DropdownMenuItem(value: s, child: Text(statusLabel(s)))).toList(), onChanged: (next) { if (next != null && next != status) _changeStatus(context, id, next); }))]),
            ]));
          })),
          ]);
        },
      ),
    );
  }
}

class _GeoRow extends StatelessWidget {
  final GeoPoint point;
  const _GeoRow(this.point);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 2),
        child: Row(children: [
          const Icon(Icons.location_on_outlined, size: 16, color: Ds.muted),
          const SizedBox(width: 4),
          Expanded(
            child: Text(formatCoords(point.latitude, point.longitude),
                style: const TextStyle(fontSize: 13, color: Ds.muted)),
          ),
          TextButton(
            onPressed: () async {
              final messenger = ScaffoldMessenger.of(context);
              await Clipboard.setData(
                  ClipboardData(text: osmLink(point.latitude, point.longitude)));
              messenger.showSnackBar(SnackBar(content: Text(S.t('loc_link_copied'))));
            },
            child: Text(S.t('loc_copy_link')),
          ),
        ]),
      );
}
