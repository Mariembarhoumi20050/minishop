import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../models/product.dart';

// Retourne l'icône qui correspond à la catégorie
IconData iconForCategory(String category) {
  switch (category) {
    case 'smartphones':
      return Icons.smartphone;
    case 'laptops':
      return Icons.laptop;
    case 'mobile-accessories':
      return Icons.headphones;
    case 'furniture':
      return Icons.chair;
    case 'home-decoration':
      return Icons.light;
    case 'groceries':
      return Icons.local_grocery_store;
    default:
      return Icons.shopping_bag;
  }
}

class ProductImage extends StatelessWidget {
  final Product product;
  final bool hero;

  const ProductImage({super.key, required this.product, this.hero = true});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final fallback = Center(
      child: Icon(
        iconForCategory(product.category),
        size: 48,
        color: cs.primary,
      ),
    );
    final url = product.thumbnail;
    final Widget img = url == null
        ? fallback
        : CachedNetworkImage(
            imageUrl: url,
            fit: BoxFit.contain,
            placeholder: (_, __) => const Center(
              child: SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
            errorWidget: (_, __, ___) => fallback,
          );

    final box = Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: cs.primaryContainer.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(12),
      ),
      clipBehavior: Clip.antiAlias,
      child: img,
    );
    if (!hero) return box;
    return Hero(tag: 'product-${product.id}', child: box);
  }
}
