import 'package:flutter/material.dart';
import '../models/product.dart';
import 'favorite_button.dart';

// Étape 7 : retourne l'icône qui correspond à la catégorie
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

class ProductCard extends StatelessWidget {
  // Étape 6 : un seul paramètre, un objet Product
  final Product product;

  const ProductCard({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Vignette : la photo du produit (ou l'icône de la catégorie)
          Container(
            width: 70,
            height: 70,
            decoration: BoxDecoration(
              color: Colors.teal.shade50,
              borderRadius: BorderRadius.circular(10),
            ),
            clipBehavior: Clip.antiAlias,
            child: _buildThumbnail(),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Le titre du produit
                Text(
                  product.title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                // Étape 8 : la note à la place de la catégorie
                Text(
                  product.rating == null
                      ? 'Pas encore noté'
                      : '★ ${product.rating}',
                  style: const TextStyle(color: Colors.grey),
                ),
                const SizedBox(height: 4),
                // Le prix formaté
                Text(
                  product.formattedPrice,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.teal,
                  ),
                ),
                const SizedBox(height: 4),
                // Étape 8 : le stock, un seul Text avec deux ternaires
                Text(
                  product.inStock ? 'En stock' : 'Rupture de stock',
                  style: TextStyle(
                    color: product.inStock ? Colors.green : Colors.red,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          const FavoriteButton(),
        ],
      ),
    );
  }

  // Icône de la catégorie : affichée s'il n'y a pas de photo
  // ou si la photo ne se charge pas (pas d'internet, lien cassé...)
  Widget _buildIcon() {
    return Icon(
      iconForCategory(product.category),
      size: 36,
      color: Colors.teal,
    );
  }

  // Photo du produit, chargée depuis internet
  Widget _buildThumbnail() {
    final url = product.thumbnail;
    if (url == null) return _buildIcon();
    return Image.network(
      url,
      // contain : la photo entière tient dans la vignette, sans être coupée
      fit: BoxFit.contain,
      // Pendant le chargement : un petit cercle qui tourne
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
      // En cas d'erreur : on garde l'icône
      errorBuilder: (context, error, stackTrace) => _buildIcon(),
    );
  }
}
