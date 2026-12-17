import 'package:flutter/material.dart';
import '../l10n/tr.dart';

// 5 étoiles, avec des demi-étoiles (4.5 -> 4 étoiles et demie)
class RatingStars extends StatelessWidget {
  final double? rating;
  final double size;

  const RatingStars({super.key, required this.rating, this.size = 15});

  @override
  Widget build(BuildContext context) {
    final r = rating;
    if (r == null) {
      return Text(
        context.tr('Pas encore noté', 'Not rated yet'),
        style: TextStyle(
          color: Theme.of(context).colorScheme.onSurfaceVariant,
          fontSize: 12,
        ),
      );
    }
    final List<Widget> stars = [];
    for (int i = 0; i < 5; i++) {
      IconData icon;
      if (r >= i + 1) {
        icon = Icons.star_rounded; // étoile pleine
      } else if (r >= i + 0.5) {
        icon = Icons.star_half_rounded; // demi-étoile
      } else {
        icon = Icons.star_border_rounded; // étoile vide
      }
      stars.add(Icon(icon, size: size, color: Colors.amber));
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ...stars,
        const SizedBox(width: 4),
        Text(r.toStringAsFixed(1), style: const TextStyle(fontSize: 12)),
      ],
    );
  }
}
