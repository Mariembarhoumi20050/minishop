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

void addToCart(BuildContext context, Product p) {
  final cart = context.read<CartProvider>();
  final ok = cart.add(p);
  final m = ScaffoldMessenger.of(context);
  m.hideCurrentSnackBar();
  m.showSnackBar(
    SnackBar(
      behavior: SnackBarBehavior.floating,
      duration: const Duration(seconds: 2),
      content: Text(ok ? '${p.title} ajouté au panier' : 'Stock maximum atteint'),
      action: ok
          ? SnackBarAction(label: 'Annuler', onPressed: () => cart.decrease(p))
          : null,
    ),
  );
}
