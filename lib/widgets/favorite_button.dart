import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/product.dart';
import '../providers/favorites_provider.dart';
import '../l10n/tr.dart';

// Le cœur lit et change les favoris dans FavoritesProvider
class FavoriteButton extends StatelessWidget {
  final Product product;

  const FavoriteButton({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    final isFav = context.watch<FavoritesProvider>().isFavorite(product);
    return IconButton(
      tooltip: isFav
          ? context.tr('Retirer des favoris', 'Remove from favorites')
          : context.tr('Ajouter aux favoris', 'Add to favorites'),
      visualDensity: VisualDensity.compact,
      style: IconButton.styleFrom(
        backgroundColor:
            Theme.of(context).colorScheme.surface.withValues(alpha: 0.85),
      ),
      icon: AnimatedSwitcher(
        duration: const Duration(milliseconds: 250),
        transitionBuilder: (child, anim) =>
            ScaleTransition(scale: anim, child: child),
        child: Icon(
          isFav ? Icons.favorite : Icons.favorite_border,
          key: ValueKey(isFav),
          color: isFav ? Colors.red : Colors.grey,
        ),
      ),
      onPressed: () => context.read<FavoritesProvider>().toggle(product),
    );
  }
}
