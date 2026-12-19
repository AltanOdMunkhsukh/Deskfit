import 'package:cloud_firestore/cloud_firestore.dart';
import '../providers/cart_provider.dart';

class OrderService {
  final _db = FirebaseFirestore.instance;

  /// Saves one order. firestore.rules requires userId == the signed-in uid.
  Future<void> create(String userId, List<CartItem> items, double total) {
    return _db.collection('orders').add({
      'userId': userId,
      'items': items.map((i) => i.toMap()).toList(),
      'total': total,
      'status': 'new',
      'createdAt': FieldValue.serverTimestamp(),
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
          if (ta == null) return -1; // just created, timestamp still pending
          if (tb == null) return 1;
          return tb.compareTo(ta);
        });
        return list;
      });
}
