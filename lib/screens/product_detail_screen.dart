import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../l10n/tr.dart';
import '../models/product.dart';
import '../providers/cart_provider.dart';
import '../providers/voice_provider.dart';
import '../utils/ui_helpers.dart';
import '../utils/web_helpers.dart';
import '../widgets/favorite_button.dart';
import '../widgets/price_tag.dart';
import '../widgets/product_image.dart';
import '../widgets/rating_stars.dart';

// Écran détail : on y arrive avec Navigator.push depuis une carte
class ProductDetailScreen extends StatelessWidget {
  final Product product;

  const ProductDetailScreen({super.key, required this.product});

  // Le texte lu à voix haute par le bouton 🔊
  String _textToRead(bool fr) {
    final price = product.finalPrice.toStringAsFixed(0);
    return fr
        ? '${product.name(fr)}. Prix : $price dinars. ${product.desc(fr)}'
        : '${product.name(fr)}. Price: $price dinars. ${product.desc(fr)}';
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final fr = context.isFr;
    final inCart = context.watch<CartProvider>().quantityOf(product);
    final voice = context.watch<VoiceAssistant>();

    void listen() => voice.readAloud(_textToRead(fr), french: fr);

    return Scaffold(
      appBar: AppBar(
        title: Text(product.name(fr), maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [
          // Bouton 🔊 : lit le nom, le prix et la description
          IconButton(
            tooltip: voice.speaking
                ? (fr ? 'Arrêter la voix' : 'Stop')
                : (fr ? 'Écouter la fiche' : 'Listen'),
            icon: Icon(
              voice.speaking ? Icons.stop_circle_outlined : Icons.volume_up_rounded,
            ),
            onPressed: voice.speaking ? voice.stopSpeaking : listen,
          ),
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
            product.name(fr),
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text(
            pretty(product.category, fr: fr),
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
                      ? (fr
                          ? 'En stock (${product.stock})'
                          : 'In stock (${product.stock})')
                      : (fr ? 'Rupture de stock' : 'Out of stock'),
                ),
              ),
              if (inCart > 0)
                Chip(
                  avatar: const Icon(Icons.shopping_bag_rounded, size: 18),
                  label: Text(fr
                      ? 'Déjà dans le panier : $inCart'
                      : 'Already in cart: $inCart'),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Description',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                ),
              ),
              TextButton.icon(
                icon: Icon(
                  voice.speaking ? Icons.stop_rounded : Icons.volume_up_rounded,
                  size: 18,
                ),
                label: Text(voice.speaking
                    ? 'Stop'
                    : (fr ? 'Écouter' : 'Listen')),
                onPressed: voice.speaking ? voice.stopSpeaking : listen,
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            product.desc(fr),
            style: const TextStyle(fontSize: 15, height: 1.5),
          ),
          const SizedBox(height: 16),
          // Bouton 🌐 : comparer le prix sur Google
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            icon: const Icon(Icons.public_rounded),
            label: Text(fr
                ? 'Comparer les prix sur le web'
                : 'Compare prices on the web'),
            onPressed: () => openWebSearch(
              '${product.name(fr)} ${fr ? 'prix Tunisie' : 'price Tunisia'}',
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
            label: Text(product.inStock
                ? (fr ? 'Ajouter au panier' : 'Add to cart')
                : (fr ? 'Indisponible' : 'Unavailable')),
            onPressed: product.inStock ? () => addToCart(context, product) : null,
          ),
        ),
      ),
    );
  }
}
