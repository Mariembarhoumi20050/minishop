import 'package:flutter/foundation.dart';
import '../data/products_data.dart';
import '../models/product.dart';
import '../services/api_service.dart';

enum SortMode { none, priceAsc, priceDesc, rating }

class CatalogProvider extends ChangeNotifier {
  List<Product> all = [];
  bool loading = true;
  bool offline = false;
  String query = '';
  String? category;
  SortMode sort = SortMode.none;

  CatalogProvider() {
    load();
  }

  Future<void> load() async {
    loading = true;
    offline = false;
    notifyListeners();
    try {
      all = await fetchProducts();
    } catch (_) {
      // Pas de connexion : on utilise les données locales du TP 2
      all = products;
      offline = true;
    }
    loading = false;
    notifyListeners();
  }

  List<String> get categories {
    final List<String> res = [];
    for (final p in all) {
      if (!res.contains(p.category)) res.add(p.category);
    }
    return res;
  }

  void setQuery(String q) {
    query = q;
    notifyListeners();
  }

  void setCategory(String? c) {
    category = c;
    notifyListeners();
  }

  void setSort(SortMode s) {
    sort = s;
    notifyListeners();
  }

  List<Product> get filtered {
    final q = query.trim().toLowerCase();
    final List<Product> res = [];
    for (final p in all) {
      if (category != null && p.category != category) continue;
      if (q.isNotEmpty && !p.title.toLowerCase().contains(q)) continue;
      res.add(p);
    }
    switch (sort) {
      case SortMode.priceAsc:
        res.sort((a, b) => a.price.compareTo(b.price));
        break;
      case SortMode.priceDesc:
        res.sort((a, b) => b.price.compareTo(a.price));
        break;
      case SortMode.rating:
        res.sort((a, b) => (b.rating ?? 0).compareTo(a.rating ?? 0));
        break;
      case SortMode.none:
        break;
    }
    return res;
  }
}
