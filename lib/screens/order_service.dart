import 'package:cloud_firestore/cloud_firestore.dart';

import '../providers/cart_provider.dart';
import '../l10n/strings.dart';

class _Line {
  int qty;
  final String name;
  _Line(this.qty, this.name);
}

class OrderService {
  final _db = FirebaseFirestore.instance;

  /// Statuses for which the goods are committed, so stock must be deducted.
  static const _fulfilling = {'confirmed', 'shipped', 'delivered'};

  /// Saves one order. firestore.rules requires userId == the signed-in uid
  /// and status == 'new'.
  Future<void> create(
      String userId, List<CartItem> items, double total, String address,
      {double? lat, double? lng}) {
    return _db.collection('orders').add({
      'userId': userId,
      'items': items.map((i) => i.toMap()).toList(),
      'total': total,
      'address': address,
      if (lat != null && lng != null) 'geo': GeoPoint(lat, lng),
      'status': 'new',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  /// All orders for administrators, sorted client-side to avoid composite indexes.
  Stream<List<Map<String, dynamic>>> watchAll() =>
      _db.collection('orders').snapshots().map((s) {
        final list = s.docs.map((d) => {...d.data(), 'id': d.id}).toList();
        list.sort((a, b) {
          final ta = a['createdAt'] as Timestamp?;
          final tb = b['createdAt'] as Timestamp?;
          if (ta == null) return -1;
          if (tb == null) return 1;
          return tb.compareTo(ta);
        });
        return list;
      });

  /// Catalog items of an order (custom desks and legacy items without a
  /// productId are skipped), grouped by product.
  Map<String, _Line> _stockLines(Object? rawItems) {
    final lines = <String, _Line>{};
    if (rawItems is! List) return lines;
    for (final raw in rawItems) {
      if (raw is! Map) continue;
      final id = raw['productId'];
      if (id is! String || id.trim().isEmpty) continue;
      final q = raw['quantity'];
      final qty = q is num ? q.toInt() : 1;
      if (qty <= 0) continue;
      final name = raw['name'] as String? ?? S.t('ord_item_default');
      final line = lines[id];
      if (line == null) {
        lines[id] = _Line(qty, name);
      } else {
        line.qty += qty;
      }
    }
    return lines;
  }

  /// Changes the order status and keeps stock consistent, in one transaction:
  /// - leaving "new" for confirmed / shipped / delivered deducts stock once
  ///   (it fails if there is not enough stock);
  /// - cancelling an order whose stock was deducted puts the stock back;
  /// - an order whose stock was deducted cannot go back to "new".
  Future<void> updateStatus(String orderId, String status) async {
    final orderRef = _db.collection('orders').doc(orderId);

    await _db.runTransaction((tx) async {
      final snap = await tx.get(orderRef);
      if (!snap.exists) throw StateError(S.t('ord_err_not_found'));

      final data = snap.data() ?? <String, dynamic>{};
      final current = data['status'] as String? ?? 'new';
      final deducted = data['stockDeducted'] == true;

      if (current == status) return;
      if (deducted && status == 'new') {
        throw StateError(S.t('ord_err_back_to_new'));
      }

      final deduct = !deducted && _fulfilling.contains(status);
      final restore = deducted && status == 'cancelled';
      if (!deduct && !restore) {
        tx.update(orderRef, {'status': status});
        return;
      }

      final lines = _stockLines(data['items']);

      // All reads first, then all writes.
      final products = <String, DocumentSnapshot<Map<String, dynamic>>>{};
      for (final id in lines.keys) {
        products[id] = await tx.get(_db.collection('products').doc(id));
      }

      if (deduct) {
        for (final e in lines.entries) {
          final p = products[e.key]!;
          if (!p.exists) {
            throw StateError(
                S.t('ord_err_product_missing', {'name': e.value.name}));
          }
          final stock = p.data()?['stock'];
          final available = stock is num ? stock.toInt() : 0;
          if (available < e.value.qty) {
            throw StateError(S.t('ord_err_stock', {
              'name': e.value.name,
              'have': available,
              'want': e.value.qty,
            }));
          }
        }
        for (final e in lines.entries) {
          final p = products[e.key]!;
          final available = (p.data()!['stock'] as num).toInt();
          tx.update(p.reference, {'stock': available - e.value.qty});
        }
        tx.update(orderRef, {'status': status, 'stockDeducted': true});
      } else {
        for (final e in lines.entries) {
          final p = products[e.key]!;
          if (!p.exists) continue; // product was deleted: nothing to restore
          final stock = p.data()?['stock'];
          final available = stock is num ? stock.toInt() : 0;
          tx.update(p.reference, {'stock': available + e.value.qty});
        }
        tx.update(orderRef, {'status': status, 'stockDeducted': false});
      }
    });
  }

  /// Customer cancels their own order. firestore.rules only allows this while
  /// the order is still "new" and only the status field may change.
  Future<void> cancelMine(String orderId) =>
      _db.collection('orders').doc(orderId).update({'status': 'cancelled'});

  /// The signed-in user's own orders, newest first.
  /// Sorted here (not in the query) so no Firestore composite index is needed.
  Stream<List<Map<String, dynamic>>> watchMine(String userId) => _db
          .collection('orders')
          .where('userId', isEqualTo: userId)
          .snapshots()
          .map((s) {
        final list = s.docs.map((d) => {...d.data(), 'id': d.id}).toList();
        list.sort((a, b) {
          final ta = a['createdAt'] as Timestamp?;
          final tb = b['createdAt'] as Timestamp?;
          if (ta == null) return -1;
          if (tb == null) return 1;
          return tb.compareTo(ta);
        });
        return list;
      });
}
