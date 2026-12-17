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
    case 'sports-accessories':
      return Icons.sports_soccer;
    case 'beauty':
      return Icons.face_retouching_natural;
    case 'fragrances':
      return Icons.spa;
    default:
      return Icons.shopping_bag;
  }
}

// La photo du produit dans une case arrondie.
// Si pas de photo (ou pas d'internet) : l'icône de la catégorie.
class ProductImage extends StatelessWidget {
  final Product product;
  final bool hero; // animation Hero vers l'écran détail
  final double iconSize;

  const ProductImage({
    super.key,
    required this.product,
    this.hero = false,
    this.iconSize = 40,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final icon = Center(
      child: Icon(
        iconForCategory(product.category),
        size: iconSize,
        color: cs.primary,
      ),
    );

    final url = product.thumbnail;
    final Widget img = url == null
        ? icon
        : Image.network(
            url,
            // contain : la photo entière tient dans la case, sans être coupée
            fit: BoxFit.contain,
            loadingBuilder: (context, child, progress) {
              if (progress == null) return child;
              return const Center(
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              );
            },
            errorBuilder: (context, error, stackTrace) => icon,
          );

    final box = Container(
      width: double.infinity,
      height: double.infinity,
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
