import 'package:flutter/foundation.dart';
import '../data/products_data.dart';
import '../models/product.dart';
import '../services/api_service.dart';
import '../utils/catalog_utils.dart' as utils;
import '../utils/text_utils.dart';

enum SortMode { none, priceAsc, priceDesc, rating }

// Garde la liste des produits, la recherche, la catégorie et le tri.
class CatalogProvider extends ChangeNotifier {
  List<Product> _all = [];
  bool _loading = false;
  bool _offline = false;
  String _query = '';
  String? _category; // null = toutes les catégories
  SortMode _sort = SortMode.none;

  CatalogProvider({bool autoLoad = true, List<Product>? initial}) {
    if (initial != null) _all = initial;
    if (autoLoad) load();
  }

  // Getters : on lit les valeurs, mais on ne peut pas les changer de l'extérieur
  List<Product> get all => _all;
  bool get loading => _loading;
  bool get offline => _offline;
  String get query => _query;
  String? get category => _category;
  SortMode get sort => _sort;

  // Nos produits locaux d'abord, puis ceux de l'API.
  // Sans internet : seulement les produits locaux + bandeau "Hors ligne".
  Future<void> load() async {
    _loading = true;
    _offline = false;
    notifyListeners();
    try {
      final fromApi = await fetchProducts();
      _all = [...products, ...fromApi];
    } catch (e) {
      debugPrint('Catalogue hors ligne : $e');
      _all = products;
      _offline = true;
    }
    _loading = false;
    notifyListeners();
  }

  // On réutilise la fonction du TP (catalog_utils.dart)
  List<String> get categories => utils.categories(_all);

  void setQuery(String q) {
    _query = q;
    notifyListeners();
  }

  void setCategory(String? c) {
    _category = c;
    notifyListeners();
  }

  void setSort(SortMode s) {
    _sort = s;
    notifyListeners();
  }

  Product? byId(int id) {
    for (final p in _all) {
      if (p.id == id) return p;
    }
    return null;
  }

  // La liste affichée : filtrée par catégorie + recherche, puis triée
  List<Product> get filtered {
    // normalize : sans accents ni majuscules ("cafe" trouve "Café")
    final q = normalize(_query.trim());
    final List<Product> res = [];
    for (final p in _all) {
      if (_category != null && p.category != _category) continue;
      if (q.isNotEmpty &&
          !normalize(p.title).contains(q) &&
          !normalize(p.titleEn ?? '').contains(q) &&
          !normalize(p.category).contains(q) &&
          !normalize(p.description).contains(q) &&
          !normalize(p.descriptionEn ?? '').contains(q)) {
        continue;
      }
      res.add(p);
    }
    switch (_sort) {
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
