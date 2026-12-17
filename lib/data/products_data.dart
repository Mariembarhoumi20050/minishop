import '../models/product.dart';

// Nos produits, avec de vrais noms et des prix proches de ceux
// des boutiques tunisiennes (décembre 2026). Prix AVANT la promo -20 %.
// Les ids commencent à 1001 pour ne jamais être confondus
// avec ceux des produits de l'API (1, 2, 3...).
const String _cdn = 'https://cdn.dummyjson.com/product-images';

final List<Product> products = [
  const Product(
    id: 1001,
    titleEn: 'Apple iPhone 13 Pro 128 GB',
    descriptionEn: '6.1" Super Retina XDR ProMotion display, A15 Bionic chip, triple 12 MP camera, 128 GB. Sierra Blue.',
    title: 'Apple iPhone 13 Pro 128 Go',
    description:
        'Écran 6,1" Super Retina XDR ProMotion, puce A15 Bionic, triple appareil photo 12 MP, 128 Go. Coloris bleu alpin.',
    category: 'smartphones',
    price: 4199.00,
    rating: 4.6,
    stock: 12,
    thumbnail: '$_cdn/smartphones/iphone-13-pro/thumbnail.webp',
  ),
  const Product(
    id: 1002,
    titleEn: 'Apple MacBook Pro 14" M5',
    descriptionEn: 'Apple M5 chip, 14.2" Liquid Retina XDR display, 16 GB unified memory, 512 GB SSD. Space Gray.',
    title: 'Apple MacBook Pro 14" M5',
    description:
        'Puce Apple M5, écran Liquid Retina XDR 14,2", 16 Go de mémoire unifiée, SSD 512 Go. Coloris gris sidéral.',
    category: 'laptops',
    price: 6749.00,
    rating: 4.8,
    stock: 5,
    thumbnail: '$_cdn/laptops/apple-macbook-pro-14-inch-space-grey/thumbnail.webp',
  ),
  const Product(
    id: 1003,
    titleEn: 'Apple AirPods (3rd generation)',
    descriptionEn: 'Spatial audio, sweat and water resistant, up to 30 hours of listening with the charging case.',
    title: 'Apple AirPods (3e génération)',
    description:
        'Audio spatial, résistants à l’eau et à la transpiration, jusqu’à 30 h d’écoute avec le boîtier de charge.',
    category: 'mobile-accessories',
    price: 799.00,
    rating: 4.5,
    stock: 30,
    thumbnail: '$_cdn/mobile-accessories/apple-airpods/thumbnail.webp',
  ),
  const Product(
    id: 1004,
    titleEn: 'Annibale Colombo 2-Seater Sofa',
    descriptionEn: 'Italian sofa in off-white fabric, solid wood frame, removable cushion covers.',
    title: 'Canapé Annibale Colombo 2 places',
    description:
        'Canapé italien en tissu blanc cassé, structure en bois massif, coussins déhoussables.',
    category: 'furniture',
    price: 2490.00,
    // pas de ligne rating : la note vaut null
    stock: 2,
    thumbnail: '$_cdn/furniture/annibale-colombo-sofa/thumbnail.webp',
  ),
  const Product(
    id: 1005,
    titleEn: 'Classic Brass Bedside Lamp',
    descriptionEn: 'Brass base, fabric lampshade, E27 bulb (not included).',
    title: 'Lampe de chevet classique en laiton',
    description: 'Pied en laiton, abat-jour en tissu, ampoule E27 (non fournie).',
    category: 'home-decoration',
    price: 129.00,
    rating: 3.9,
    stock: 0,
    thumbnail: '$_cdn/home-decoration/table-lamp/thumbnail.webp',
  ),
  const Product(
    id: 1006,
    titleEn: 'Nescafé Classic 200 g',
    descriptionEn: '100% pure instant coffee, rich taste, 200 g glass jar.',
    title: 'Nescafé Classic 200 g',
    description: 'Café soluble 100 % pur, goût intense, bocal en verre de 200 g.',
    category: 'groceries',
    price: 24.50,
    rating: 4.7,
    stock: 50,
    thumbnail: '$_cdn/groceries/nescafe-coffee/thumbnail.webp',
  ),
  const Product(
    id: 1007,
    titleEn: 'Tiger Insulated Bottle 500 ml',
    descriptionEn: 'Double-wall stainless steel, keeps drinks hot or cold for hours, one-hand opening.',
    title: 'Gourde isotherme Tiger 500 ml',
    description:
        'Acier inoxydable à double paroi, garde les boissons chaudes ou froides pendant des heures, ouverture d’une main.',
    category: 'sports-accessories',
    price: 119.00,
    rating: 4.4,
    stock: 18,
    // Photo : Wikimedia Commons, « A Tiger Corp. Stainless Steel Bottle » (TwentytwoAug)
    thumbnail:
        'https://upload.wikimedia.org/wikipedia/commons/thumb/9/98/A_Tiger_Corp._Stainless_Steel_Bottle.jpg/330px-A_Tiger_Corp._Stainless_Steel_Bottle.jpg',
  ),
];
