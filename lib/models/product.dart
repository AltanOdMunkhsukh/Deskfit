import 'package:cloud_firestore/cloud_firestore.dart';

class Product {
  final String id;
  final String name;
  final String description;
  final double widthCm;
  final double depthCm;
  final double minHeightCm;
  final double maxHeightCm;
  final String material;
  final double basePrice;
  final List<String> imageUrls;
  final int stock;

  const Product({
    required this.id,
    required this.name,
    required this.description,
    required this.widthCm,
    required this.depthCm,
    required this.minHeightCm,
    required this.maxHeightCm,
    required this.material,
    required this.basePrice,
    this.imageUrls = const [],
    this.stock = 0,
  });

  factory Product.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    return Product(
      id: doc.id,
      name: d['name'] ?? '',
      description: d['description'] ?? '',
      widthCm: (d['widthCm'] ?? 0).toDouble(),
      depthCm: (d['depthCm'] ?? 0).toDouble(),
      minHeightCm: (d['minHeightCm'] ?? 0).toDouble(),
      maxHeightCm: (d['maxHeightCm'] ?? 0).toDouble(),
      material: d['material'] ?? '',
      basePrice: (d['basePrice'] ?? 0).toDouble(),
      imageUrls: List<String>.from(d['imageUrls'] ?? const []),
      stock: (d['stock'] ?? 0).toInt(),
    );
  }

  Map<String, dynamic> toMap() => {
        'name': name,
        'description': description,
        'widthCm': widthCm,
        'depthCm': depthCm,
        'minHeightCm': minHeightCm,
        'maxHeightCm': maxHeightCm,
        'material': material,
        'basePrice': basePrice,
        'imageUrls': imageUrls,
        'stock': stock,
      };
}
