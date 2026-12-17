import 'package:flutter/material.dart';
import '../models/product.dart';
import '../utils/ui_helpers.dart';
import 'favorite_button.dart';
import 'price_tag.dart';
import 'product_image.dart';
import 'rating_stars.dart';

// Une case de la grille : photo, nom, note, prix, cœur et bouton panier
class ProductCard extends StatelessWidget {
  final Product product;
  final VoidCallback onTap;
  final int index; // sert à décaler l'animation d'apparition

  const ProductCard({
    super.key,
    required this.product,
    required this.onTap,
    this.index = 0,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    // Animation d'apparition : la case monte en devenant visible
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 300 + (index % 8) * 60),
      curve: Curves.easeOutCubic,
      builder: (context, v, child) => Opacity(
        opacity: v,
        child: Transform.translate(offset: Offset(0, 20 * (1 - v)), child: child),
      ),
      child: Card(
        clipBehavior: Clip.antiAlias,
        margin: EdgeInsets.zero,
        elevation: 1,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: ProductImage(product: product, hero: true),
                      ),
                      Positioned(
                        top: 2,
                        right: 2,
                        child: FavoriteButton(product: product),
                      ),
                      Positioned(
                        left: 6,
                        top: 6,
                        child: _badge('-20 %', Colors.orange.shade700),
                      ),
                      if (!product.inStock)
                        Positioned(
                          left: 6,
                          bottom: 6,
                          child: _badge('Rupture', Colors.red),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  product.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(
                  pretty(product.category),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
                ),
                const SizedBox(height: 4),
                RatingStars(rating: product.rating),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Expanded(child: PriceTag(product: product)),
                    IconButton.filled(
                      visualDensity: VisualDensity.compact,
                      iconSize: 18,
                      tooltip: 'Ajouter au panier',
                      icon: const Icon(Icons.add_shopping_cart),
                      onPressed: product.inStock
                          ? () => addToCart(context, product)
                          : null,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _badge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
