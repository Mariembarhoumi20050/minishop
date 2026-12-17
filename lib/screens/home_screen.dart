import 'package:flutter/material.dart';
import '../widgets/product_card.dart';
import '../widgets/promo_banner.dart';
import '../data/products_data.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // La liste des widgets de la Column
    List<Widget> elements = [const PromoBanner(), const SizedBox(height: 16)];
    for (final product in products) {
      elements.add(ProductCard(product: product));
      elements.add(const SizedBox(height: 12));
    }

    return Scaffold(
      backgroundColor: Colors.grey.shade100,   // garde ta couleur du TP 1
      appBar: AppBar(                         // garde ton appBar du TP 1
        title: const Text('MiniShop'),
      ),
      // SingleChildScrollView : permet de faire défiler l'écran
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(children: elements),
      ),
    );
  }
}
