import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/product.dart';

// Les favoris de toute l'app, au même endroit (avant : chaque cœur gardait
// son état tout seul et l'oubliait).
class FavoritesProvider extends ChangeNotifier {
  static const _key = 'favorites';

  final bool persist;
  final Set<int> _ids = {};

  FavoritesProvider({this.persist = true}) {
    if (persist) _readSaved();
  }

  bool isFavorite(Product p) => _ids.contains(p.id);

  int get count => _ids.length;

  void toggle(Product p) {
    if (_ids.contains(p.id)) {
      _ids.remove(p.id);
    } else {
      _ids.add(p.id);
    }
    notifyListeners();
    _save();
  }

  // Les produits favoris, dans l'ordre du catalogue
  List<Product> favorites(List<Product> all) {
    final List<Product> res = [];
    for (final p in all) {
      if (_ids.contains(p.id)) res.add(p);
    }
    return res;
  }

  Future<void> _readSaved() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final list = prefs.getStringList(_key) ?? [];
      _ids.addAll(list.map(int.parse));
      notifyListeners();
    } catch (e) {
      debugPrint('Favoris non relus : $e');
    }
  }

  Future<void> _save() async {
    if (!persist) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_key, _ids.map((id) => '$id').toList());
    } catch (e) {
      debugPrint('Favoris non sauvegardés : $e');
    }
  }
}
