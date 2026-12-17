import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';
import '../utils/ui_helpers.dart';
import '../widgets/product_image.dart';
import '../l10n/tr.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    final items = cart.items;
    final cs = Theme.of(context).colorScheme;
    final fr = context.isFr;

    return Scaffold(
      appBar: AppBar(
        title: Text(fr ? 'Mon panier' : 'My cart'),
        actions: [
          if (!cart.isEmpty)
            IconButton(
              tooltip: fr ? 'Vider le panier' : 'Empty the cart',
              icon: const Icon(Icons.delete_outline),
              onPressed: () async {
                final ok = await confirm(
                  context,
                  fr ? 'Vider le panier ?' : 'Empty the cart?',
                  fr
                      ? 'Tous les articles seront retirés.'
                      : 'All items will be removed.',
                );
                if (ok) cart.clear();
              },
            ),
        ],
      ),
      body: cart.isEmpty
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.shopping_cart_outlined,
                      size: 80, color: Colors.grey),
                  const SizedBox(height: 12),
                  Text(
                    fr ? 'Ton panier est vide' : 'Your cart is empty',
                    style: const TextStyle(fontSize: 18, color: Colors.grey),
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
                              content: Text(fr
                                  ? '${p.name(fr)} retiré du panier'
                                  : '${p.name(fr)} removed from cart'),
                              duration: const Duration(seconds: 3),
                              persist: false,
                              action: SnackBarAction(
                                label: fr ? 'Annuler' : 'Undo',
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
                              p.name(fr),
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
                                  tooltip: fr ? 'Moins' : 'Less',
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
                                  tooltip: fr ? 'Plus' : 'More',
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
                              Text(fr
                                  ? '${cart.totalCount} article(s)'
                                  : '${cart.totalCount} item(s)'),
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
                              fr
                                  ? 'Confirmer la commande ?'
                                  : 'Confirm your order?',
                              fr
                                  ? 'Total à payer : $total DT'
                                  : 'Total to pay: $total DT',
                            );
                            if (!ok || !context.mounted) return;
                            cart.clear();
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                behavior: SnackBarBehavior.floating,
                                content: Text(fr
                                    ? 'Commande validée, merci !'
                                    : 'Order confirmed, thank you!'),
                              ),
                            );
                          },
                          child: Text(fr ? 'Commander' : 'Checkout'),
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
