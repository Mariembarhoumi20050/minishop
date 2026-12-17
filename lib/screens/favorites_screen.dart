import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/catalog_provider.dart';
import '../providers/favorites_provider.dart';
import '../widgets/favorite_button.dart';
import '../widgets/price_tag.dart';
import '../widgets/product_image.dart';
import 'product_detail_screen.dart';
import '../l10n/tr.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final all = context.watch<CatalogProvider>().all;
    final favs = context.watch<FavoritesProvider>().favorites(all);
    final fr = context.isFr;

    return Scaffold(
      appBar: AppBar(title: Text(fr ? 'Mes favoris' : 'My favorites')),
      body: favs.isEmpty
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.favorite_border, size: 80, color: Colors.grey),
                  const SizedBox(height: 12),
                  Text(
                    fr ? 'Aucun favori pour le moment' : 'No favorites yet',
                    style: const TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    fr ? 'Appuie sur le cœur d’un produit' : 'Tap the heart on a product',
                    style: const TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: favs.length,
              itemBuilder: (context, index) {
                final p = favs[index];
                return Card(
                  child: ListTile(
                    leading: SizedBox(
                      width: 56,
                      height: 56,
                      child: ProductImage(product: p, iconSize: 28),
                    ),
                    title: Text(
                      p.name(fr),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: PriceTag(product: p, fontSize: 14),
                    trailing: FavoriteButton(product: p),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ProductDetailScreen(product: p),
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
