import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/product.dart';

// Une ligne du panier : un produit + sa quantité
class CartItem {
  final Product product;
  int quantity;

  CartItem(this.product, this.quantity);

  double get subtotal => product.finalPrice * quantity;
}

class CartProvider extends ChangeNotifier {
  static const _key = 'cart';

  final bool persist; // false dans les tests : pas de sauvegarde
  final Map<int, CartItem> _items = {};

  // Panier sauvegardé (id -> quantité), en attente que les produits soient chargés
  Map<int, int> _saved = {};
  List<Product> _catalog = [];

  CartProvider({this.persist = true}) {
    if (persist) _readSaved();
  }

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

  int quantityOf(Product p) => _items[p.id]?.quantity ?? 0;

  // Retourne false si le produit est en rupture ou si le stock max est atteint
  bool add(Product p) {
    if (!p.inStock) return false;
    final existing = _items[p.id];
    if (existing == null) {
      _items[p.id] = CartItem(p, 1);
    } else if (existing.quantity < p.stock) {
      existing.quantity++;
    } else {
      return false;
    }
    _changed();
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
    _changed();
  }

  void remove(Product p) {
    _items.remove(p.id);
    _changed();
  }

  void clear() {
    _items.clear();
    _saved.clear();
    _changed();
  }

  void _changed() {
    notifyListeners();
    _save();
  }

  // ---------- Sauvegarde (shared_preferences) ----------

  // Appelé par main.dart à chaque fois que le catalogue change
  void syncCatalog(List<Product> all) {
    _catalog = all;
    _tryRestore();
  }

  Future<void> _readSaved() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final text = prefs.getString(_key);
      if (text == null) return;
      final map = jsonDecode(text) as Map<String, dynamic>;
      _saved = map.map((k, v) => MapEntry(int.parse(k), (v as num).toInt()));
      _tryRestore();
    } catch (e) {
      debugPrint('Panier non relu : $e');
    }
  }

  // Remet dans le panier les produits sauvegardés, quand on les connaît
  void _tryRestore() {
    if (_saved.isEmpty || _catalog.isEmpty) return;
    bool changed = false;
    for (final entry in _saved.entries.toList()) {
      Product? p;
      for (final x in _catalog) {
        if (x.id == entry.key) p = x;
      }
      if (p == null || !p.inStock || _items.containsKey(p.id)) continue;
      final qty = entry.value < p.stock ? entry.value : p.stock;
      _items[p.id] = CartItem(p, qty);
      _saved.remove(entry.key);
      changed = true;
    }
    // On prévient les écrans un peu plus tard (pas pendant une construction)
    if (changed) scheduleMicrotask(notifyListeners);
  }

  Future<void> _save() async {
    if (!persist) return;
    try {
      final map = <String, int>{
        for (final e in _saved.entries) '${e.key}': e.value,
        for (final item in _items.values) '${item.product.id}': item.quantity,
      };
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_key, jsonEncode(map));
    } catch (e) {
      debugPrint('Panier non sauvegardé : $e');
    }
  }
}
