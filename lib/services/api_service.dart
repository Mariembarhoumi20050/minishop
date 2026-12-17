import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/product.dart';

// Télécharge les produits de l'API dummyjson.
// Lance une erreur si internet ne répond pas (le catalogue l'attrape).
Future<List<Product>> fetchProducts() async {
  final response = await http
      .get(Uri.parse('https://dummyjson.com/products?limit=30'))
      .timeout(const Duration(seconds: 10));

  if (response.statusCode != 200) {
    throw Exception('Erreur serveur : ${response.statusCode}');
  }

  final data = jsonDecode(response.body) as Map<String, dynamic>;
  final list = data['products'] as List;
  return list
      .map((e) => Product.fromJson(e as Map<String, dynamic>))
      .toList();
}
