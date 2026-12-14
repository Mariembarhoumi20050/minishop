import 'package:flutter/material.dart';

class RatingStars extends StatelessWidget {
  final double? rating;

  const RatingStars({super.key, required this.rating});

  @override
  Widget build(BuildContext context) {
    if (rating == null) {
      return Text(
        'Pas encore noté',
        style: TextStyle(color: Colors.grey[600], fontSize: 12),
      );
    }
    final int full = rating!.floor();
    final List<Widget> stars = [];
    for (int i = 0; i < 5; i++) {
      stars.add(
        Icon(
          i < full ? Icons.star_rounded : Icons.star_border_rounded,
          size: 15,
          color: Colors.amber,
        ),
      );
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ...stars,
        const SizedBox(width: 4),
        Text(rating!.toStringAsFixed(1), style: const TextStyle(fontSize: 12)),
      ],
    );
  }
}
