import 'text_utils.dart';

// Ce que l'utilisateur a demandé à voix haute
enum VoiceAction {
  search,
  webSearch, // chercher sur internet (Google)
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

  // "cherche sur internet ..." / "search the web for ..." -> Google
  const webMarkers = [
    'sur internet', 'sur le web', 'sur google', 'dans google',
    'on the internet', 'on the web', 'the web for', 'online for', 'on google',
  ];
  if (_has(t, webMarkers) || t.startsWith('google ')) {
    var q = t;
    for (final m in [...webMarkers, 'google ']) {
      q = q.replaceAll(m, ' ');
    }
    return VoiceCommand(VoiceAction.webSearch, _cleanQuery(q));
  }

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

  // Sinon : c'est une recherche dans la boutique
  return VoiceCommand(VoiceAction.search, _cleanQuery(t));
}

// Enlève "je cherche", "find", "un", "the"... pour garder le nom du produit
String _cleanQuery(String text) {
  var q = text.replaceAll(RegExp(r'\s+'), ' ').trim();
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
  return q.replaceAll(RegExp(r'[?.!,]'), '').trim();
}
