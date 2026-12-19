import 'package:flutter/foundation.dart';

class CartItem {
  final String name;
  final double price;
  final String? productId; // null for custom desks and older cart items
  final int? stockLimit; // max quantity available; null = no limit
  final Map<String, dynamic>
      details; // size, material, colour for custom orders
  int quantity;

  CartItem({
    required this.name,
    required this.price,
    this.productId,
    this.stockLimit,
    this.details = const {},
    this.quantity = 1,
  });

  bool get canIncrease => stockLimit == null || quantity < stockLimit!;

  Map<String, dynamic> toMap() => {
        'name': name,
        'price': price,
        'quantity': quantity,
        'details': details,
        if (productId != null && productId!.isNotEmpty) 'productId': productId,
      };
}

class CartProvider extends ChangeNotifier {
  final List<CartItem> _items = [];

  List<CartItem> get items => List.unmodifiable(_items);

  double get total =>
      _items.fold(0, (sum, item) => sum + item.price * item.quantity);

  /// Adds an item. The same catalog product is merged into one line.
  /// Returns false when nothing was added because stock is used up.
  bool add(CartItem item) {
    final limit = item.stockLimit;
    if (limit != null && limit <= 0) return false;

    final id = item.productId;
    if (id != null && id.isNotEmpty) {
      final i = _items.indexWhere((e) => e.productId == id);
      if (i >= 0) {
        final existing = _items[i];
        if (!existing.canIncrease) return false;
        existing.quantity++;
        notifyListeners();
        return true;
      }
    }
    _items.add(item);
    notifyListeners();
    return true;
  }

  void incrementAt(int index) {
    if (index < 0 || index >= _items.length) return;
    if (!_items[index].canIncrease) return;
    _items[index].quantity++;
    notifyListeners();
  }

  void decrementAt(int index) {
    if (index < 0 || index >= _items.length) return;

    // Quantity cannot go below one. Use removeAt() to remove an item.
    if (_items[index].quantity <= 1) return;

    _items[index].quantity--;
    notifyListeners();
  }

  void removeAt(int index) {
    if (index < 0 || index >= _items.length) return;
    _items.removeAt(index);
    notifyListeners();
  }

  void clear() {
    _items.clear();
    notifyListeners();
  }
}
