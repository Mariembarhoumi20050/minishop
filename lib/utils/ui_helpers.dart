import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/product.dart';
import '../providers/cart_provider.dart';
import '../l10n/tr.dart';
import '../l10n/translations.dart';

// Nom de la catégorie dans la langue de l'app ("home-decoration" -> "Décoration")
String pretty(String s, {bool fr = true}) => categoryLabel(s, fr);

// Ajoute au panier et affiche un message en bas (avec "Annuler")
void addToCart(BuildContext context, Product p) {
  final cart = context.read<CartProvider>();
  final ok = cart.add(p);
  final fr = context.isFrNow;
  final name = p.name(fr);
  final messenger = ScaffoldMessenger.of(context);
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(
    SnackBar(
      behavior: SnackBarBehavior.floating,
      duration: const Duration(seconds: 2),
      // persist: false -> le message disparaît seul, même avec le bouton Annuler
      persist: false,
      content: Text(
        ok
            ? (fr ? '$name ajouté au panier' : '$name added to cart')
            : (p.inStock
                ? (fr ? 'Stock maximum atteint' : 'Maximum stock reached')
                : (fr ? 'Produit en rupture de stock' : 'Out of stock')),
      ),
      action: ok
          ? SnackBarAction(label: fr ? 'Annuler' : 'Undo', onPressed: () => cart.decrease(p))
          : null,
    ),
  );
}

// Boîte de confirmation Oui / Non. Retourne true si l'utilisateur confirme.
Future<bool> confirm(BuildContext context, String title, String message) async {
  final fr = context.isFrNow;
  final res = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: Text(fr ? 'Non' : 'No'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(fr ? 'Oui' : 'Yes'),
        ),
      ],
    ),
  );
  return res ?? false;
}
