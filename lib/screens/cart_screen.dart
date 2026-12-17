import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';
import '../utils/ui_helpers.dart';
import '../widgets/product_image.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    final items = cart.items;
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mon panier'),
        actions: [
          if (!cart.isEmpty)
            IconButton(
              tooltip: 'Vider le panier',
              icon: const Icon(Icons.delete_outline),
              onPressed: () async {
                final ok = await confirm(
                  context,
                  'Vider le panier ?',
                  'Tous les articles seront retirés.',
                );
                if (ok) cart.clear();
              },
            ),
        ],
      ),
      body: cart.isEmpty
          ? const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.shopping_cart_outlined, size: 80, color: Colors.grey),
                  SizedBox(height: 12),
                  Text(
                    'Ton panier est vide',
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                ],
              ),
            )
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: items.length,
                    itemBuilder: (context, index) {
                      final item = items[index];
                      final p = item.product;
                      // Dismissible : glisser vers la gauche pour supprimer
                      return Dismissible(
                        key: ValueKey(p.id),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 20),
                          margin: const EdgeInsets.symmetric(vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.red,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.delete, color: Colors.white),
                        ),
                        onDismissed: (_) {
                          final qty = item.quantity;
                          cart.remove(p);
                          final messenger = ScaffoldMessenger.of(context);
                          messenger.hideCurrentSnackBar();
                          messenger.showSnackBar(
                            SnackBar(
                              behavior: SnackBarBehavior.floating,
                              content: Text('${p.title} retiré du panier'),
                              duration: const Duration(seconds: 3),
                              persist: false,
                              action: SnackBarAction(
                                label: 'Annuler',
                                onPressed: () {
                                  for (int i = 0; i < qty; i++) {
                                    cart.add(p);
                                  }
                                },
                              ),
                            ),
                          );
                        },
                        child: Card(
                          child: ListTile(
                            leading: SizedBox(
                              width: 56,
                              height: 56,
                              child: ProductImage(product: p, iconSize: 28),
                            ),
                            title: Text(
                              p.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            subtitle: Text(
                              '${item.subtotal.toStringAsFixed(2)} DT',
                              style: TextStyle(
                                color: cs.primary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  tooltip: 'Moins',
                                  icon: const Icon(Icons.remove_circle_outline),
                                  onPressed: () => cart.decrease(p),
                                ),
                                Text(
                                  '${item.quantity}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'Plus',
                                  icon: const Icon(Icons.add_circle_outline),
                                  // addToCart affiche "Stock maximum atteint" si besoin
                                  onPressed: () => addToCart(context, p),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),

                // ----- Total + bouton Commander -----
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: cs.surfaceContainerHighest,
                    borderRadius:
                        const BorderRadius.vertical(top: Radius.circular(20)),
                  ),
                  child: SafeArea(
                    top: false,
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('${cart.totalCount} article(s)'),
                              Text(
                                '${cart.totalPrice.toStringAsFixed(2)} DT',
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                  color: cs.primary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        FilledButton(
                          onPressed: () async {
                            final total = cart.totalPrice.toStringAsFixed(2);
                            final ok = await confirm(
                              context,
                              'Confirmer la commande ?',
                              'Total à payer : $total DT',
                            );
                            if (!ok || !context.mounted) return;
                            cart.clear();
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                behavior: SnackBarBehavior.floating,
                                content: Text('Commande validée, merci !'),
                              ),
                            );
                          },
                          child: const Text('Commander'),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
