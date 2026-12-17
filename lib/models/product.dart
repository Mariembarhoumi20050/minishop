class Product {
  // Réduction de la "Offre de la semaine" : 20 %
  static const double promo = 0.20;

  final int id;
  final String title;
  final String description;
  final String category;
  final double price; // prix avant la promo
  final double? rating; // optionnel : null si pas encore noté
  final int stock; // optionnel : 0 par défaut
  final String? thumbnail; // optionnel : lien de la photo

  const Product({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.price,
    this.rating,
    this.stock = 0,
    this.thumbnail,
  });

  // Crée un Product à partir du JSON renvoyé par l'API dummyjson
  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: (json['id'] as num).toInt(),
      title: json['title'] as String,
      description: (json['description'] ?? '') as String,
      category: (json['category'] ?? '') as String,
      price: (json['price'] as num).toDouble(),
      rating: (json['rating'] as num?)?.toDouble(),
      stock: (json['stock'] as num?)?.toInt() ?? 0,
      thumbnail: json['thumbnail'] as String?,
    );
  }

  bool get inStock => stock > 0;

  // Prix après la promo de 20 %
  double get finalPrice => price * (1 - promo);

  String get formattedPrice => '${finalPrice.toStringAsFixed(2)} DT';

  // Ancien prix, affiché barré
  String get formattedOldPrice => '${price.toStringAsFixed(2)} DT';
}
