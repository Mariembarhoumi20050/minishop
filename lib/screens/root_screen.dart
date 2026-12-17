import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';
import '../providers/favorites_provider.dart';
import 'cart_screen.dart';
import 'favorites_screen.dart';
import 'home_screen.dart';

// L'écran principal : 3 onglets en bas (Boutique, Favoris, Panier)
class RootScreen extends StatefulWidget {
  const RootScreen({super.key});

  @override
  State<RootScreen> createState() => _RootScreenState();
}

class _RootScreenState extends State<RootScreen> {
  int index = 0;

  @override
  Widget build(BuildContext context) {
    final favCount = context.watch<FavoritesProvider>().count;
    final cartCount = context.watch<CartProvider>().totalCount;

    return Scaffold(
      // IndexedStack : garde les 3 écrans en mémoire (la recherche n'est pas perdue)
      body: IndexedStack(
        index: index,
        children: [
          // HeroMode : seules les photos de l'onglet visible font l'animation Hero
          HeroMode(enabled: index == 0, child: const HomeScreen()),
          HeroMode(enabled: index == 1, child: const FavoritesScreen()),
          HeroMode(enabled: index == 2, child: const CartScreen()),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (i) => setState(() => index = i),
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.storefront_outlined),
            selectedIcon: Icon(Icons.storefront),
            label: 'Boutique',
          ),
          NavigationDestination(
            icon: Badge(
              label: Text('$favCount'),
              isLabelVisible: favCount > 0,
              child: const Icon(Icons.favorite_border),
            ),
            selectedIcon: Badge(
              label: Text('$favCount'),
              isLabelVisible: favCount > 0,
              child: const Icon(Icons.favorite),
            ),
            label: 'Favoris',
          ),
          NavigationDestination(
            icon: Badge(
              label: Text('$cartCount'),
              isLabelVisible: cartCount > 0,
              child: const Icon(Icons.shopping_cart_outlined),
            ),
            selectedIcon: Badge(
              label: Text('$cartCount'),
              isLabelVisible: cartCount > 0,
              child: const Icon(Icons.shopping_cart),
            ),
            label: 'Panier',
          ),
        ],
      ),
    );
  }
}
