import '../models/product.dart';

// Les ids commencent à 1001 pour ne jamais être confondus
// avec ceux des produits de l'API (1, 2, 3...).
const String _cdn = 'https://cdn.dummyjson.com/product-images';

final List<Product> products = [
  const Product(
    id: 1001,
    title: 'Smartphone Nova X',
    description: 'Écran 6,5 pouces, 128 Go, triple appareil photo.',
    category: 'smartphones',
    price: 899.00,
    rating: 4.5,
    stock: 12,
    thumbnail: '$_cdn/smartphones/iphone-13-pro/thumbnail.webp',
  ),
  const Product(
    id: 1002,
    title: 'Ordinateur portable Air 14',
    description: 'Ultra-léger, 16 Go de RAM, autonomie de 12 heures.',
    category: 'laptops',
    price: 1299.00,
    rating: 4.7,
    stock: 5,
    thumbnail: '$_cdn/laptops/apple-macbook-pro-14-inch-space-grey/thumbnail.webp',
  ),
  const Product(
    id: 1003,
    title: 'Écouteurs sans fil',
    description: 'Bluetooth, réduction de bruit, 24 h avec le boîtier.',
    category: 'mobile-accessories',
    price: 79.90,
    rating: 4.2,
    stock: 30,
    thumbnail: '$_cdn/mobile-accessories/apple-airpods/thumbnail.webp',
  ),
  const Product(
    id: 1004,
    title: 'Canapé deux places',
    description: 'Tissu gris, structure en bois, très confortable.',
    category: 'furniture',
    price: 649.00,
    // pas de ligne rating : la note vaut null
    stock: 2,
    thumbnail: '$_cdn/furniture/annibale-colombo-sofa/thumbnail.webp',
  ),
  const Product(
    id: 1005,
    title: 'Lampe de chevet',
    description: 'Lumière chaude, variateur tactile.',
    category: 'home-decoration',
    price: 29.90,
    rating: 3.9,
    stock: 0,
    thumbnail: '$_cdn/home-decoration/table-lamp/thumbnail.webp',
  ),
  const Product(
    id: 1006,
    title: 'Café moulu 250 g',
    description: 'Arabica 100 %, torréfaction moyenne.',
    category: 'groceries',
    price: 12.50,
    rating: 4.8,
    stock: 50,
    thumbnail: '$_cdn/groceries/nescafe-coffee/thumbnail.webp',
  ),
  const Product(
    id: 1007,
    title: 'Gourde isotherme',
    description: 'Inox, garde l’eau froide 24 h, 750 ml.',
    category: 'sports-accessories',
    price: 34.90,
    rating: 4.4,
    stock: 18,
    // Photo : Wikimedia Commons, « A Tiger Corp. Stainless Steel Bottle » (TwentytwoAug)
    thumbnail:
        'https://upload.wikimedia.org/wikipedia/commons/thumb/9/98/A_Tiger_Corp._Stainless_Steel_Bottle.jpg/330px-A_Tiger_Corp._Stainless_Steel_Bottle.jpg',
  ),
];
