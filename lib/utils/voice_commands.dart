import 'text_utils.dart';

// Ce que l'utilisateur a demandé à voix haute
enum VoiceAction {
  search,
  openCart,
  openFavorites,
  openShop,
  darkMode,
  lightMode,
  sortAsc,
  sortDesc,
  sortRating,
  showAll,
}

class VoiceCommand {
  final VoiceAction action;
  final String query; // le produit cherché (pour VoiceAction.search)

  const VoiceCommand(this.action, [this.query = '']);
}

bool _has(String text, List<String> words) => words.any(text.contains);

// Transforme la phrase entendue (français ou anglais) en commande
VoiceCommand parseVoiceCommand(String heard) {
  final t = normalize(heard).trim();

  if (_has(t, ['moins cher', 'prix croissant', 'cheapest', 'low to high', 'lowest price'])) {
    return const VoiceCommand(VoiceAction.sortAsc);
  }
  if (_has(t, ['plus cher', 'prix decroissant', 'most expensive', 'high to low', 'highest price'])) {
    return const VoiceCommand(VoiceAction.sortDesc);
  }
  if (_has(t, ['mieux note', 'meilleure note', 'meilleurs produits', 'best rated', 'top rated', 'best products'])) {
    return const VoiceCommand(VoiceAction.sortRating);
  }
  if (_has(t, ['panier', 'cart', 'basket'])) {
    return const VoiceCommand(VoiceAction.openCart);
  }
  if (_has(t, ['favori', 'favorite', 'favourite'])) {
    return const VoiceCommand(VoiceAction.openFavorites);
  }
  if (_has(t, ['sombre', 'dark mode', 'dark theme', 'night mode'])) {
    return const VoiceCommand(VoiceAction.darkMode);
  }
  if (_has(t, ['mode clair', 'theme clair', 'light mode', 'light theme'])) {
    return const VoiceCommand(VoiceAction.lightMode);
  }
  if (_has(t, ['tous les produits', 'tout voir', 'tout afficher', 'efface', 'show all', 'all products', 'clear'])) {
    return const VoiceCommand(VoiceAction.showAll);
  }
  if (_has(t, ['accueil', 'boutique', 'go home', 'home page', 'the shop'])) {
    return const VoiceCommand(VoiceAction.openShop);
  }

  // Sinon : c'est une recherche. On enlève "je cherche", "find", "un", "the"...
  var q = t;
  const prefixes = [
    'est-ce que vous avez ', 'est ce que vous avez ', 'vous avez ',
    'je cherche ', 'je veux ', 'cherche ', 'recherche ',
    'trouve-moi ', 'trouve moi ', 'trouve ', 'montre-moi ', 'montre moi ', 'montre ',
    'do you have ', 'search for ', 'search ', 'look for ', 'find me ', 'find ',
    'show me ', 'i want ', 'i need ', "i'm looking for ", 'im looking for ',
  ];
  bool changed = true;
  while (changed) {
    changed = false;
    for (final p in prefixes) {
      if (q.startsWith(p)) {
        q = q.substring(p.length);
        changed = true;
      }
    }
  }
  const articles = ['un ', 'une ', 'des ', 'du ', 'de la ', 'le ', 'la ', 'les ', "l'", 'a ', 'an ', 'the ', 'some '];
  for (final a in articles) {
    if (q.startsWith(a)) {
      q = q.substring(a.length);
      break;
    }
  }
  q = q.replaceAll(RegExp(r'[?.!,]'), '').trim();
  return VoiceCommand(VoiceAction.search, q);
}
