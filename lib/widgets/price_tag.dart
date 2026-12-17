import 'package:flutter/material.dart';
import '../models/product.dart';

// Nouveau prix (après -20 %) + ancien prix barré
class PriceTag extends StatelessWidget {
  final Product product;
  final double fontSize;

  const PriceTag({super.key, required this.product, this.fontSize = 15});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.end,
      spacing: 6,
      children: [
        Text(
          product.formattedPrice,
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: FontWeight.bold,
            color: cs.primary,
          ),
        ),
        Text(
          product.formattedOldPrice,
          style: TextStyle(
            fontSize: fontSize * 0.75,
            color: cs.onSurfaceVariant,
            decoration: TextDecoration.lineThrough,
          ),
        ),
      ],
    );
  }
}
