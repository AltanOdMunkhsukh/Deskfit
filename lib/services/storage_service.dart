import 'dart:typed_data';
import 'package:firebase_storage/firebase_storage.dart';

class StorageService {
  final _storage = FirebaseStorage.instance;

  /// Max size allowed by storage.rules for product photos.
  static const maxImageBytes = 5 * 1024 * 1024;

  /// Uploads a product photo and returns its public download URL.
  /// Admin only (enforced by storage.rules).
  Future<String> uploadProductImage(Uint8List bytes, String fileName, {String? contentType}) async {
    final safeName = fileName.replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_');
    final ref = _storage.ref('products/${DateTime.now().millisecondsSinceEpoch}_$safeName');
    await ref.putData(bytes, SettableMetadata(contentType: contentType ?? _guessType(safeName)));
    return ref.getDownloadURL();
  }

  static String _guessType(String name) {
    final n = name.toLowerCase();
    if (n.endsWith('.png')) return 'image/png';
    if (n.endsWith('.webp')) return 'image/webp';
    if (n.endsWith('.gif')) return 'image/gif';
    return 'image/jpeg';
  }
}
