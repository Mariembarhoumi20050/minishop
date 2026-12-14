import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/product.dart';

Future<List<Product>> fetchProducts() async {
  final res = await http
      .get(Uri.parse('https://dummyjson.com/products?limit=40'))
      .timeout(const Duration(seconds: 12));
  if (res.statusCode != 200) {
    throw Exception('Erreur ${res.statusCode}');
  }
  final data = jsonDecode(res.body) as Map<String, dynamic>;
  final list = data['products'] as List;
  return list
      .map((e) => Product.fromJson(e as Map<String, dynamic>))
      .toList();
}
