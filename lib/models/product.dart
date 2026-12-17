import '../l10n/translations.dart';

class Product {
  // Réduction de la "Offre de la semaine" : 20 %
  static const double promo = 0.20;

  // Les prix de l'API sont en dollars : 1 USD ≈ 3,1 DT (décembre 2026)
  static const double usdToTnd = 3.1;

  final int id;
  final String title; // nom en français
  final String description; // description en français
  final String? titleEn; // nom en anglais (null = même nom)
  final String? descriptionEn; // description en anglais
  final String category;
  final double price; // prix avant la promo, en DT
  final double? rating; // optionnel : null si pas encore noté
  final int stock; // optionnel : 0 par défaut
  final String? thumbnail; // optionnel : lien de la photo

  const Product({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.price,
    this.titleEn,
    this.descriptionEn,
    this.rating,
    this.stock = 0,
    this.thumbnail,
  });

  // Crée un Product à partir du JSON (en anglais) de l'API dummyjson.
  // Le français vient de translations.dart quand on l'a.
  factory Product.fromJson(Map<String, dynamic> json) {
    final id = (json['id'] as num).toInt();
    final titleEn = json['title'] as String;
    final descEn = (json['description'] ?? '') as String;
    final fr = apiFrench[id];
    return Product(
      id: id,
      title: fr?[0] ?? titleEn,
      description: fr?[1] ?? descEn,
      titleEn: titleEn,
      descriptionEn: descEn,
      category: (json['category'] ?? '') as String,
      // dollars -> dinars, arrondi au dinar
      price: ((json['price'] as num).toDouble() * usdToTnd).roundToDouble(),
      rating: (json['rating'] as num?)?.toDouble(),
      stock: (json['stock'] as num?)?.toInt() ?? 0,
      thumbnail: json['thumbnail'] as String?,
    );
  }

  // Le nom et la description dans la langue choisie
  String name(bool fr) => fr ? title : (titleEn ?? title);
  String desc(bool fr) => fr ? description : (descriptionEn ?? description);

  bool get inStock => stock > 0;

  // Prix après la promo de 20 %
  double get finalPrice => price * (1 - promo);

  String get formattedPrice => '${finalPrice.toStringAsFixed(2)} DT';

  // Ancien prix, affiché barré
  String get formattedOldPrice => '${price.toStringAsFixed(2)} DT';
}
