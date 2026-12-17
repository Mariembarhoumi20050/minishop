import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/product.dart';
import '../providers/cart_provider.dart';

// "home-decoration" devient "Home decoration"
String pretty(String s) {
  if (s.isEmpty) return s;
  final t = s.replaceAll('-', ' ');
  return t[0].toUpperCase() + t.substring(1);
}

// Ajoute au panier et affiche un message en bas (avec "Annuler")
void addToCart(BuildContext context, Product p) {
  final cart = context.read<CartProvider>();
  final ok = cart.add(p);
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
            ? '${p.title} ajouté au panier'
            : (p.inStock ? 'Stock maximum atteint' : 'Produit en rupture de stock'),
      ),
      action: ok
          ? SnackBarAction(label: 'Annuler', onPressed: () => cart.decrease(p))
          : null,
    ),
  );
}

// Boîte de confirmation Oui / Non. Retourne true si l'utilisateur confirme.
Future<bool> confirm(BuildContext context, String title, String message) async {
  final res = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Non'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: const Text('Oui'),
        ),
      ],
    ),
  );
  return res ?? false;
}
