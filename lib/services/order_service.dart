import 'package:cloud_firestore/cloud_firestore.dart';

import '../providers/cart_provider.dart';
import '../l10n/strings.dart';

class OrderService {
  final _db = FirebaseFirestore.instance;

  /// Saves one order. firestore.rules requires userId == the signed-in uid.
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

  /// Changes status. When a new order is first confirmed, ready-made product
  /// stock is deducted in the same transaction as the status update.
  /// Custom items and legacy order items without productId are skipped.
  Future<void> updateStatus(String orderId, String status) async {
    final orderRef = _db.collection('orders').doc(orderId);

    await _db.runTransaction((transaction) async {
      final orderSnapshot = await transaction.get(orderRef);
      if (!orderSnapshot.exists) {
        throw StateError(S.t('ord_err_not_found'));
      }

      final orderData = orderSnapshot.data() ?? <String, dynamic>{};
      final currentStatus = orderData['status'] as String? ?? 'new';
      final stockAlreadyDeducted = orderData['stockDeducted'] == true;

      final shouldDeductStock = currentStatus == 'new' &&
          status == 'confirmed' &&
          !stockAlreadyDeducted;

      if (shouldDeductStock) {
        final rawItems = orderData['items'];
        final quantitiesByProduct = <String, int>{};
        final namesByProduct = <String, String>{};

        if (rawItems is List) {
          for (final rawItem in rawItems) {
            if (rawItem is! Map) continue;

            final productId = rawItem['productId'];
            if (productId is! String || productId.trim().isEmpty) {
              // Custom desks and orders created before productId was added.
              continue;
            }

            final rawQuantity = rawItem['quantity'];
            final quantity =
                rawQuantity is num ? rawQuantity.toInt() : 1;
            if (quantity <= 0) continue;

            quantitiesByProduct.update(
              productId,
              (existing) => existing + quantity,
              ifAbsent: () => quantity,
            );
            namesByProduct[productId] =
                rawItem['name'] as String? ?? S.t('ord_item_default');
          }
        }

        // Complete every read before performing any writes in the transaction.
        final productSnapshots =
            <String, DocumentSnapshot<Map<String, dynamic>>>{};
        for (final productId in quantitiesByProduct.keys) {
          final productRef = _db.collection('products').doc(productId);
          productSnapshots[productId] = await transaction.get(productRef);
        }

        for (final entry in quantitiesByProduct.entries) {
          final productSnapshot = productSnapshots[entry.key]!;
          if (!productSnapshot.exists) {
            throw StateError(S.t('ord_err_product_missing',
                {'name': namesByProduct[entry.key] ?? ''}));
          }

          final productData =
              productSnapshot.data() ?? <String, dynamic>{};
          final stockValue = productData['stock'];
          final available = stockValue is num ? stockValue.toInt() : 0;

          if (available < entry.value) {
            throw StateError(S.t('ord_err_stock', {
              'name': namesByProduct[entry.key] ?? '',
              'have': available,
              'want': entry.value,
            }));
          }
        }

        for (final entry in quantitiesByProduct.entries) {
          final productRef = _db.collection('products').doc(entry.key);
          final productData = productSnapshots[entry.key]!.data()!;
          final available = (productData['stock'] as num).toInt();

          transaction.update(productRef, {
            'stock': available - entry.value,
          });
        }

        transaction.update(orderRef, {
          'status': status,
          'stockDeducted': true,
        });
      } else {
        transaction.update(orderRef, {'status': status});
      }
    });
  }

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
