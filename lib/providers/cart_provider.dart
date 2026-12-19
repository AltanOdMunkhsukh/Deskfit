import 'package:flutter/foundation.dart';

class CartItem {
  final String name;
  final double price;
  final Map<String, dynamic> details; // size, material, colour for custom orders
  int quantity;
  CartItem({
    required this.name,
    required this.price,
    this.details = const {},
    this.quantity = 1,
  });

  Map<String, dynamic> toMap() =>
      {'name': name, 'price': price, 'quantity': quantity, 'details': details};
}

class CartProvider extends ChangeNotifier {
  final List<CartItem> _items = [];
  List<CartItem> get items => List.unmodifiable(_items);
  double get total =>
      _items.fold(0, (sum, i) => sum + i.price * i.quantity);

  void add(CartItem item) {
    _items.add(item);
    notifyListeners();
  }

  void removeAt(int index) {
    _items.removeAt(index);
    notifyListeners();
  }

  void clear() {
    _items.clear();
    notifyListeners();
  }
}
