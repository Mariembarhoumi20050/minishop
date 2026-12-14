import 'package:flutter/foundation.dart';
import '../models/product.dart';

class FavoritesProvider extends ChangeNotifier {
  final Set<int> _ids = {};

  bool isFavorite(Product p) => _ids.contains(p.id);

  int get count => _ids.length;

  void toggle(Product p) {
    if (_ids.contains(p.id)) {
      _ids.remove(p.id);
    } else {
      _ids.add(p.id);
    }
    notifyListeners();
  }

  List<Product> favorites(List<Product> all) {
    final List<Product> res = [];
    for (final p in all) {
      if (_ids.contains(p.id)) res.add(p);
    }
    return res;
  }
}
