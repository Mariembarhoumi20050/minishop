import 'package:flutter_test/flutter_test.dart';
import 'package:minishop/data/products_data.dart';
import 'package:minishop/models/product.dart';
import 'package:minishop/providers/cart_provider.dart';
import 'package:minishop/providers/catalog_provider.dart';
import 'package:minishop/providers/favorites_provider.dart';
import 'package:minishop/utils/catalog_utils.dart';

// Lancer les tests : flutter test
void main() {
  const gourde = Product(
    id: 1,
    title: 'Gourde',
    description: '',
    category: 'sport',
    price: 100,
    stock: 2,
  );
  const lampe = Product(
    id: 2,
    title: 'Lampe',
    description: '',
    category: 'maison',
    price: 50,
    stock: 0, // rupture
  );

  group('Product', () {
    test('la promo de 20 % est appliquée', () {
      expect(gourde.finalPrice, 80);
      expect(gourde.formattedPrice, '80.00 DT');
      expect(gourde.formattedOldPrice, '100.00 DT');
    });

    test('fromJson lit le JSON de l’API', () {
      final p = Product.fromJson({
        'id': 5,
        'title': 'Test',
        'price': 9.99,
        'rating': 4,
        'stock': 3,
      });
      expect(p.title, 'Test');
      expect(p.rating, 4.0);
      expect(p.description, '');
      expect(p.inStock, isTrue);
    });
  });

  group('Panier', () {
    test('respecte le stock', () {
      final cart = CartProvider(persist: false);
      expect(cart.add(gourde), isTrue);
      expect(cart.add(gourde), isTrue);
      expect(cart.add(gourde), isFalse); // stock = 2
      expect(cart.totalCount, 2);
      expect(cart.totalPrice, 160); // 2 x 80 DT
    });

    test('refuse un produit en rupture', () {
      final cart = CartProvider(persist: false);
      expect(cart.add(lampe), isFalse);
      expect(cart.isEmpty, isTrue);
    });

    test('diminuer jusqu’à 0 retire le produit', () {
      final cart = CartProvider(persist: false);
      cart.add(gourde);
      cart.decrease(gourde);
      expect(cart.isEmpty, isTrue);
    });
  });

  group('Catalogue', () {
    final catalog = CatalogProvider(autoLoad: false, initial: products);

    test('la recherche filtre par nom', () {
      catalog.setQuery('café');
      expect(catalog.filtered.length, 1);
      expect(catalog.filtered.first.title, 'Café moulu 250 g');
      catalog.setQuery('');
    });

    test('le filtre par catégorie', () {
      catalog.setCategory('furniture');
      expect(catalog.filtered.every((p) => p.category == 'furniture'), isTrue);
      catalog.setCategory(null);
      expect(catalog.filtered.length, products.length);
    });

    test('le tri par prix croissant', () {
      catalog.setSort(SortMode.priceAsc);
      final prices = catalog.filtered.map((p) => p.price).toList();
      for (int i = 1; i < prices.length; i++) {
        expect(prices[i] >= prices[i - 1], isTrue);
      }
      catalog.setSort(SortMode.none);
    });
  });

  group('Favoris', () {
    test('toggle ajoute puis retire', () {
      final favs = FavoritesProvider(persist: false);
      favs.toggle(gourde);
      expect(favs.isFavorite(gourde), isTrue);
      expect(favs.count, 1);
      favs.toggle(gourde);
      expect(favs.isFavorite(gourde), isFalse);
    });
  });

  group('catalog_utils (TP)', () {
    test('cheapest et averagePrice', () {
      expect(cheapest([gourde, lampe])?.title, 'Lampe');
      expect(cheapest([]), isNull);
      expect(averagePrice([gourde, lampe]), 75);
      expect(averagePrice([]), 0);
    });
  });
}
