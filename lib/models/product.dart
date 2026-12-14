class Product {
  final int id;
  final String title;
  final String description;
  final String category;
  final double price;
  final double? rating;
  final int stock;
  final String? thumbnail;
  final List<String> images;

  const Product({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.price,
    this.rating,
    this.stock = 0,
    this.thumbnail,
    this.images = const [],
  });

  factory Product.fromJson(Map<String, dynamic> j) {
    return Product(
      id: (j['id'] as num).toInt(),
      title: j['title'] as String,
      description: (j['description'] ?? '') as String,
      category: (j['category'] ?? '') as String,
      price: (j['price'] as num).toDouble(),
      rating: (j['rating'] as num?)?.toDouble(),
      stock: (j['stock'] as num?)?.toInt() ?? 0,
      thumbnail: j['thumbnail'] as String?,
      images: List<String>.from(j['images'] ?? const []),
    );
  }

  bool get inStock => stock > 0;

  String get formattedPrice => '${price.toStringAsFixed(2)} DT';
}
