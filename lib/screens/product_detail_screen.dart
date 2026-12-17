import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/product.dart';
import '../providers/cart_provider.dart';
import '../utils/ui_helpers.dart';
import '../widgets/favorite_button.dart';
import '../widgets/price_tag.dart';
import '../widgets/product_image.dart';
import '../widgets/rating_stars.dart';

// Écran détail : on y arrive avec Navigator.push depuis une carte
class ProductDetailScreen extends StatelessWidget {
  final Product product;

  const ProductDetailScreen({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final inCart = context.watch<CartProvider>().quantityOf(product);

    return Scaffold(
      appBar: AppBar(
        title: Text(product.title, maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [
          FavoriteButton(product: product),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Grande photo (même tag Hero que la carte : elle "vole" jusqu'ici)
          SizedBox(
            height: 280,
            child: ProductImage(product: product, hero: true, iconSize: 96),
          ),
          const SizedBox(height: 20),
          Text(
            product.title,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            pretty(product.category),
            style: TextStyle(color: cs.onSurfaceVariant),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: PriceTag(product: product, fontSize: 24)),
              RatingStars(rating: product.rating, size: 18),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              Chip(
                avatar: Icon(
                  product.inStock ? Icons.check_circle : Icons.cancel,
                  color: product.inStock ? Colors.green : Colors.red,
                  size: 18,
                ),
                label: Text(
                  product.inStock
                      ? 'En stock (${product.stock})'
                      : 'Rupture de stock',
                ),
              ),
              if (inCart > 0)
                Chip(
                  avatar: const Icon(Icons.shopping_cart, size: 18),
                  label: Text('Déjà dans le panier : $inCart'),
                ),
            ],
          ),
          const SizedBox(height: 16),
          const Text(
            'Description',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          Text(
            product.description,
            style: const TextStyle(fontSize: 16, height: 1.4),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton.icon(
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            icon: const Icon(Icons.add_shopping_cart),
            label: Text(product.inStock ? 'Ajouter au panier' : 'Indisponible'),
            onPressed: product.inStock ? () => addToCart(context, product) : null,
          ),
        ),
      ),
    );
  }
}
