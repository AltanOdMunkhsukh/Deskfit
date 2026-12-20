import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../services/image_store.dart';

/// Shows a product photo from either an https:// URL or a photo stored in
/// Firestore (`fsimg:<id>`). Falls back to [fallback] on any error.
class ProductImage extends StatelessWidget {
  final String source;
  final double? width;
  final double? height;
  final BoxFit fit;
  final Widget fallback;

  const ProductImage(this.source, {super.key, this.width, this.height, this.fit = BoxFit.cover, required this.fallback});

  @override
  Widget build(BuildContext context) {
    if (!ImageStore.isStored(source)) {
      return Image.network(source, width: width, height: height, fit: fit, errorBuilder: (_, __, ___) => fallback);
    }
    return FutureBuilder<Uint8List?>(
      future: ImageStore().load(source),
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return SizedBox(width: width, height: height, child: const Center(child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))));
        }
        final bytes = snap.data;
        if (snap.hasError || bytes == null) return fallback;
        return Image.memory(bytes, width: width, height: height, fit: fit, gaplessPlayback: true, errorBuilder: (_, __, ___) => fallback);
      },
    );
  }
}
