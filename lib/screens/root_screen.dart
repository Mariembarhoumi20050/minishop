import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';
import '../providers/favorites_provider.dart';
import '../providers/tab_provider.dart';
import 'cart_screen.dart';
import 'favorites_screen.dart';
import 'home_screen.dart';
import '../l10n/tr.dart';

// L'écran principal : 3 onglets en bas (Boutique, Favoris, Panier)
class RootScreen extends StatelessWidget {
  const RootScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // L'onglet est dans TabProvider : l'assistant vocal peut aussi le changer
    final index = context.watch<TabProvider>().index;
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
        onDestinationSelected: context.read<TabProvider>().go,
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.storefront_outlined),
            selectedIcon: const Icon(Icons.storefront_rounded),
            label: context.tr('Boutique', 'Shop'),
          ),
          NavigationDestination(
            icon: Badge(
              label: Text('$favCount'),
              isLabelVisible: favCount > 0,
              child: const Icon(Icons.favorite_border_rounded),
            ),
            selectedIcon: Badge(
              label: Text('$favCount'),
              isLabelVisible: favCount > 0,
              child: const Icon(Icons.favorite_rounded),
            ),
            label: context.tr('Favoris', 'Favorites'),
          ),
          NavigationDestination(
            icon: Badge(
              label: Text('$cartCount'),
              isLabelVisible: cartCount > 0,
              child: const Icon(Icons.shopping_bag_outlined),
            ),
            selectedIcon: Badge(
              label: Text('$cartCount'),
              isLabelVisible: cartCount > 0,
              child: const Icon(Icons.shopping_bag_rounded),
            ),
            label: context.tr('Panier', 'Cart'),
          ),
        ],
      ),
    );
  }
}
