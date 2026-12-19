import 'package:flutter/foundation.dart';

class CartItem {
  final String name;
  final double price;
  final String? productId; // null for custom desks and older cart items
  final Map<String, dynamic> details; // size, material, colour for custom orders
  int quantity;

  CartItem({
    required this.name,
    required this.price,
    this.productId,
    this.details = const {},
    this.quantity = 1,
  });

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

  void add(CartItem item) {
    _items.add(item);
    notifyListeners();
  }

  void incrementAt(int index) {
    if (index < 0 || index >= _items.length) return;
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
