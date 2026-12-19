import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/pricing.dart';
import '../models/product.dart';

class ProductService {
  final _db = FirebaseFirestore.instance;

  Future<List<Product>> getAll() async {
    final snap = await _db.collection('products').get();
    return snap.docs.map(Product.fromDoc).toList();
  }

  Stream<List<Product>> watchAll() => _db
      .collection('products')
      .snapshots()
      .map((s) => s.docs.map(Product.fromDoc).toList());

  Future<Pricing> getPricing() async =>
      Pricing.fromDoc(await _db.collection('customOptions').doc('pricing').get());

  // Admin only (enforced by firestore.rules).
  Future<void> add(Product p) => _db.collection('products').add(p.toMap());
  Future<void> update(Product p) =>
      _db.collection('products').doc(p.id).update(p.toMap());
  Future<void> delete(String id) => _db.collection('products').doc(id).delete();
}
