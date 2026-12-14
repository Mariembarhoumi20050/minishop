import 'package:flutter/foundation.dart';
import '../models/product.dart';

class CartItem {
  final Product product;
  int quantity;

  CartItem(this.product, this.quantity);

  double get subtotal => product.price * quantity;
}

class CartProvider extends ChangeNotifier {
  final Map<int, CartItem> _items = {};

  List<CartItem> get items => _items.values.toList();

  bool get isEmpty => _items.isEmpty;

  int get totalCount {
    int total = 0;
    for (final item in _items.values) {
      total += item.quantity;
    }
    return total;
  }

  double get totalPrice {
    double total = 0;
    for (final item in _items.values) {
      total += item.subtotal;
    }
    return total;
  }

  // Retourne false si le stock maximum est atteint
  bool add(Product p) {
    final existing = _items[p.id];
    if (existing == null) {
      _items[p.id] = CartItem(p, 1);
    } else if (existing.quantity < p.stock) {
      existing.quantity++;
    } else {
      return false;
    }
    notifyListeners();
    return true;
  }

  void decrease(Product p) {
    final existing = _items[p.id];
    if (existing == null) return;
    if (existing.quantity > 1) {
      existing.quantity--;
    } else {
      _items.remove(p.id);
    }
    notifyListeners();
  }

  void remove(Product p) {
    _items.remove(p.id);
    notifyListeners();
  }

  void clear() {
    _items.clear();
    notifyListeners();
  }
}
