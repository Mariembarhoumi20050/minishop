class Product {
  final int id;
  final String title;
  final String description;
  final String category;
  final double price;
  final double? rating;
  final int stock;
  final String? thumbnail;

  const Product({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.price,
    this.rating,     // optionnel : null si absent
    this.stock = 0,  // optionnel : 0 par défaut
    this.thumbnail,  // optionnel : null si absent
  });

  bool get inStock => stock > 0;
  

  String get formattedPrice => '${price.toStringAsFixed(2)} DT';
}