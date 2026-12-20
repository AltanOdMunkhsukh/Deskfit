import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';

/// Stores product photos inside Firestore (collection `productImages`) so the
/// app works on the free Spark plan without Firebase Storage.
///
/// A stored photo is referenced from `Product.imageUrls` as `fsimg:<docId>`,
/// next to ordinary https:// URLs.
class ImageStore {
  static const prefix = 'fsimg:';

  /// Firestore documents are capped at 1 MiB; keep a margin for metadata.
  static const maxBytes = 900 * 1024;

  static final _cache = <String, Future<Uint8List?>>{};

  final _col = FirebaseFirestore.instance.collection('productImages');

  static bool isStored(String ref) => ref.startsWith(prefix);

  /// Saves the photo and returns its reference. Admin only (firestore.rules).
  Future<String> save(Uint8List bytes, {String? contentType}) async {
    final doc = await _col.add({
      'data': Blob(bytes),
      'contentType': contentType ?? 'image/jpeg',
      'createdAt': FieldValue.serverTimestamp(),
    });
    final ref = '$prefix${doc.id}';
    _cache[ref] = Future.value(bytes);
    return ref;
  }

  /// Loads a stored photo's bytes (cached for the app session).
  Future<Uint8List?> load(String ref) => _cache.putIfAbsent(ref, () async {
        final snap = await _col.doc(ref.substring(prefix.length)).get();
        final data = snap.data()?['data'];
        return data is Blob ? data.bytes : null;
      });
}
