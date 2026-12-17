# MiniShop 🛍️

Petite boutique en ligne faite en Flutter dans le cadre de mon TP de développement mobile.
L'app marche sur le web (Chrome) et sur Android.

## Ce que fait l'app

- **Catalogue** : mes produits + des produits récupérés depuis l'API [dummyjson](https://dummyjson.com), avec les prix en dinars (DT).
- **Recherche, filtres et tri** : recherche par nom (sans se soucier des accents), filtres par catégorie, tri par prix ou par note.
- **Fiche produit** : grande photo, description, stock, bouton pour écouter la fiche et bouton pour comparer les prix sur le web.
- **Panier** : quantités, limite de stock, glisser pour supprimer, total et confirmation de commande.
- **Favoris** avec un onglet dédié.
- **Promo -20 %** sur tout le catalogue (ancien prix barré).
- **Assistant vocal** dans la barre de recherche : on peut lui dire « cherche un iPhone », « ouvre le panier », « le moins cher », « mode sombre » ou « cherche sur internet des AirPods ». Il répond à voix haute.
- **Français ou anglais** : un bouton FR | EN change la langue de toute l'application.
- **Mode sombre**, et le panier, les favoris, la langue et le thème sont gardés quand on ferme l'app.
- **Hors ligne** : sans internet, l'app affiche quand même mes produits locaux.

## Organisation du code

```
lib/
  data/        mes produits (en français et en anglais)
  l10n/        traductions FR / EN
  models/      la classe Product
  providers/   catalogue, panier, favoris, thème, langue, assistant vocal
  screens/     accueil, fiche produit, panier, favoris
  services/    appel à l'API
  theme/       couleurs et polices
  utils/       petites fonctions (recherche, commandes vocales, web...)
  widgets/     cartes produit, bannière, boutons...
test/          tests unitaires
```

## Lancer le projet

```
flutter pub get
flutter run -d chrome
```

Pour les tests : `flutter test`

Packages utilisés : provider, http, shared_preferences, speech_to_text, flutter_tts, google_fonts, url_launcher.

— Mariem
