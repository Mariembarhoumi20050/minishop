import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/cart_provider.dart';
import 'providers/catalog_provider.dart';
import 'providers/favorites_provider.dart';
import 'providers/language_provider.dart';
import 'providers/tab_provider.dart';
import 'providers/theme_provider.dart';
import 'providers/voice_provider.dart';
import 'screens/root_screen.dart';
import 'theme/app_theme.dart';
import 'widgets/app_background.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // MultiProvider : rend les "providers" disponibles dans toute l'app
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => CatalogProvider()),
        // Le panier a besoin du catalogue pour retrouver les produits sauvegardés
        ChangeNotifierProxyProvider<CatalogProvider, CartProvider>(
          create: (_) => CartProvider(),
          update: (_, catalog, cart) => cart!..syncCatalog(catalog.all),
        ),
        ChangeNotifierProvider(create: (_) => FavoritesProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => TabProvider()),
        ChangeNotifierProvider(create: (_) => LanguageProvider()),
        // L'assistant vocal parle la langue de l'app
        ChangeNotifierProxyProvider<LanguageProvider, VoiceAssistant>(
          create: (_) => VoiceAssistant(),
          update: (_, language, voice) => voice!..syncLang(language.lang),
        ),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, theme, _) => MaterialApp(
          title: 'MiniShop',
          debugShowCheckedModeBanner: false,
          themeMode: theme.mode,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          // Le fond dégradé, derrière toutes les pages
          builder: (context, child) => AppBackground(child: child!),
          home: const RootScreen(),
        ),
      ),
    );
  }
}
