// Traductions des catégories et des produits de l'API (qui n'existent qu'en anglais)

// Nom d'une catégorie dans la langue choisie
String categoryLabel(String category, bool fr) {
  const labels = {
    'smartphones': ['Smartphones', 'Smartphones'],
    'laptops': ['Ordinateurs', 'Laptops'],
    'mobile-accessories': ['Accessoires mobiles', 'Mobile accessories'],
    'furniture': ['Meubles', 'Furniture'],
    'home-decoration': ['Décoration', 'Home decoration'],
    'groceries': ['Épicerie', 'Groceries'],
    'sports-accessories': ['Sport', 'Sports accessories'],
    'beauty': ['Beauté', 'Beauty'],
    'fragrances': ['Parfums', 'Fragrances'],
    'kitchen-accessories': ['Cuisine', 'Kitchen accessories'],
  };
  final l = labels[category];
  if (l != null) return fr ? l[0] : l[1];
  // Catégorie inconnue : "home-decoration" devient "Home decoration"
  if (category.isEmpty) return category;
  final t = category.replaceAll('-', ' ');
  return t[0].toUpperCase() + t.substring(1);
}

// Nom et description en français des 30 premiers produits de dummyjson (id -> [nom, description])
const Map<int, List<String>> apiFrench = {
  1: ['Mascara Essence Lash Princess', 'Mascara volume et longueur, longue tenue, non testé sur les animaux.'],
  2: ['Palette de fards à paupières avec miroir', 'Palette de fards polyvalente avec miroir intégré, pratique à emporter.'],
  3: ['Poudre libre matifiante', 'Poudre translucide et légère qui fixe le maquillage et matifie la peau.'],
  4: ['Rouge à lèvres rouge', 'Rouge à lèvres crémeux, très pigmenté, longue tenue.'],
  5: ['Vernis à ongles rouge', 'Vernis rouge brillant à séchage rapide, effet salon.'],
  6: ['Calvin Klein CK One', 'Parfum unisexe frais et léger, pour tous les jours.'],
  7: ['Chanel Coco Noir Eau de Parfum', 'Parfum élégant et mystérieux pour le soir : pamplemousse, rose et santal.'],
  8: ['Dior J’adore', 'Parfum floral luxueux : ylang-ylang, rose et jasmin.'],
  9: ['Dolce & Gabbana Dolce Shine Eau de Parfum', 'Parfum fruité et pétillant : mangue, jasmin et bois blonds.'],
  10: ['Gucci Bloom Eau de Parfum', 'Parfum floral moderne : tubéreuse, jasmin et chèvrefeuille de Rangoon.'],
  11: ['Lit Annibale Colombo', 'Cadre de lit luxueux et élégant, matériaux haut de gamme.'],
  12: ['Canapé Annibale Colombo', 'Canapé raffiné et confortable, revêtement haut de gamme.'],
  13: ['Table de chevet en merisier africain', 'Table de chevet élégante en merisier africain, avec rangement.'],
  14: ['Chaise de conférence Knoll Saarinen', 'Chaise de bureau moderne et ergonomique au design intemporel.'],
  15: ['Vasque en bois avec miroir', 'Plan vasque original en bois avec son miroir assorti.'],
  16: ['Pommes', 'Pommes fraîches et croquantes, à croquer ou à cuisiner.'],
  17: ['Steak de bœuf', 'Steak de bœuf de qualité, à griller ou à poêler.'],
  18: ['Croquettes pour chat', 'Nourriture complète et équilibrée pour chats.'],
  19: ['Poulet', 'Viande de poulet fraîche et tendre pour de nombreux plats.'],
  20: ['Huile de cuisson', 'Huile tout usage pour frire, sauter et cuisiner.'],
  21: ['Concombre', 'Concombres frais et croquants pour salades et en-cas.'],
  22: ['Croquettes pour chien', 'Nourriture équilibrée pour chiens.'],
  23: ['Œufs', 'Œufs frais pour la pâtisserie, la cuisine ou le petit-déjeuner.'],
  24: ['Darne de poisson', 'Darne de poisson de qualité, à griller, au four ou à la poêle.'],
  25: ['Poivron vert', 'Poivron vert frais pour la couleur et le goût.'],
  26: ['Piment vert', 'Piment vert fort pour relever vos plats.'],
  27: ['Pot de miel', 'Miel pur et naturel pour sucrer ou napper.'],
  28: ['Glace', 'Glace onctueuse, plusieurs parfums.'],
  29: ['Jus de fruits', 'Jus de fruits rafraîchissant, riche en vitamines.'],
  30: ['Kiwis', 'Kiwis riches en vitamines, à croquer ou en dessert.'],
};
