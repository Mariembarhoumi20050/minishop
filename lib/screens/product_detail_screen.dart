import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../models/product.dart';
import '../utils/ui_helpers.dart';
import '../widgets/favorite_button.dart';
import '../widgets/product_image.dart';
import '../widgets/rating_stars.dart';

class ProductDetailScreen extends StatelessWidget {
  final Product product;

  const ProductDetailScreen({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 340,
            title: Text(product.title),
            actions: [
              FavoriteButton(product: product),
              const SizedBox(width: 8),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                color: cs.primaryContainer.withValues(alpha: 0.35),
                child: _Gallery(product: product),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.all(20),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                Text(
                  product.title,
                  style: const TextStyle(
                      fontSize: 26, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  pretty(product.category),
                  style: TextStyle(color: cs.onSurfaceVariant),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Text(
                      product.formattedPrice,
                      style: TextStyle(
                        fontSize: 26,
                        color: cs.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Spacer(),
                    RatingStars(rating: product.rating),
                  ],
                ),
                const SizedBox(height: 14),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Chip(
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
                const SizedBox(height: 24),
              ]),
            ),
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
            label: Text(
              product.inStock ? 'Ajouter au panier' : 'Indisponible',
            ),
            onPressed: product.inStock ? () => addToCart(context, product) : null,
          ),
        ),
      ),
    );
  }
}

class _Gallery extends StatefulWidget {
  final Product product;

  const _Gallery({required this.product});

  @override
  State<_Gallery> createState() => _GalleryState();
}

class _GalleryState extends State<_Gallery> {
  int page = 0;

  @override
  Widget build(BuildContext context) {
    final p = widget.product;
    final List<String> imgs = p.images.isNotEmpty
        ? p.images
        : (p.thumbnail != null ? [p.thumbnail!] : <String>[]);

    if (imgs.isEmpty) {
      return Padding(
        padding: const EdgeInsets.only(top: 60, bottom: 20),
        child: ProductImage(product: p),
      );
    }

    final cs = Theme.of(context).colorScheme;
    return Stack(
      children: [
        PageView.builder(
          itemCount: imgs.length,
          onPageChanged: (i) => setState(() => page = i),
          itemBuilder: (_, i) {
            final Widget img = CachedNetworkImage(
              imageUrl: imgs[i],
              fit: BoxFit.contain,
              placeholder: (_, __) =>
                  const Center(child: CircularProgressIndicator()),
              errorWidget: (_, __, ___) =>
                  const Icon(Icons.image_not_supported, size: 48),
            );
            return Padding(
              padding: const EdgeInsets.only(top: 70, bottom: 36),
              child: i == 0 ? Hero(tag: 'product-${p.id}', child: img) : img,
            );
          },
        ),
        if (imgs.length > 1)
          Positioned(
            bottom: 12,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (int i = 0; i < imgs.length; i++)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    width: i == page ? 18 : 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: i == page ? cs.primary : Colors.grey,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}
