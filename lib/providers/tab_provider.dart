import 'package:flutter/foundation.dart';

// L'onglet affiché en bas (0 = Boutique, 1 = Favoris, 2 = Panier).
// Dans un provider pour que l'assistant vocal puisse changer d'onglet.
class TabProvider extends ChangeNotifier {
  int _index = 0;

  int get index => _index;

  void go(int i) {
    if (i == _index) return;
    _index = i;
    notifyListeners();
  }
}
