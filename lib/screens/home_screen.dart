import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/product.dart';
import '../providers/cart_provider.dart';
import '../providers/catalog_provider.dart';
import '../providers/favorites_provider.dart';
import '../providers/language_provider.dart';
import '../l10n/tr.dart';
import '../providers/tab_provider.dart';
import '../providers/theme_provider.dart';
import '../providers/voice_provider.dart';
import '../theme/app_theme.dart';
import '../utils/ui_helpers.dart';
import '../utils/voice_commands.dart';
import '../utils/web_helpers.dart';
import '../widgets/product_card.dart';
import '../widgets/product_image.dart';
import '../widgets/promo_banner.dart';
import '../widgets/skeleton_card.dart';
import 'product_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _searchController = TextEditingController();

  // Grille : chaque case fait au plus 230 px de large.
  // 2 colonnes sur téléphone, plus sur un grand écran.
  static const _gridDelegate = SliverGridDelegateWithMaxCrossAxisExtent(
    maxCrossAxisExtent: 230,
    childAspectRatio: 0.64,
    crossAxisSpacing: 14,
    mainAxisSpacing: 14,
  );

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // ---------- Assistant vocal ----------

  void _onMicPressed() {
    final voice = context.read<VoiceAssistant>();
    if (voice.listening) {
      voice.stop();
    } else {
      voice.start(_onVoiceResult);
    }
  }

  // Appelé quand l'assistant a fini d'écouter une phrase
  Future<void> _onVoiceResult(String text) async {
    if (!mounted) return;
    final voice = context.read<VoiceAssistant>();
    final cat = context.read<CatalogProvider>();
    final theme = context.read<ThemeProvider>();
    final tabs = context.read<TabProvider>();
    final cart = context.read<CartProvider>();
    final favs = context.read<FavoritesProvider>();
    final fr = voice.isFrench;

    final cmd = parseVoiceCommand(text);
    voice.setWebQuery(null);
    String reply = '';
    switch (cmd.action) {
      case VoiceAction.webSearch:
        if (cmd.query.isEmpty) {
          reply = fr
              ? 'Que veux-tu chercher sur internet ?'
              : 'What do you want to search on the web?';
          break;
        }
        voice.setWebQuery(cmd.query);
        await openWebSearch(cmd.query);
        reply = fr
            ? 'J’ouvre Google pour « ${cmd.query} ». Si rien ne s’ouvre, appuie sur le bouton Web.'
            : 'Opening Google for “${cmd.query}”. If nothing opens, tap the Web button.';
      case VoiceAction.openCart:
        tabs.go(2);
        final total = cart.totalPrice.toStringAsFixed(2);
        reply = fr
            ? 'J’ouvre ton panier : ${cart.totalCount} article(s), total $total dinars.'
            : 'Opening your cart: ${cart.totalCount} item(s), total $total dinars.';
      case VoiceAction.openFavorites:
        tabs.go(1);
        reply = fr
            ? 'Voici tes favoris : ${favs.count} produit(s).'
            : 'Here are your favorites: ${favs.count} product(s).';
      case VoiceAction.openShop:
        tabs.go(0);
        reply = fr ? 'Retour à la boutique.' : 'Back to the shop.';
      case VoiceAction.darkMode:
        if (!theme.isDark) theme.toggle();
        reply = fr ? 'Mode sombre activé.' : 'Dark mode on.';
      case VoiceAction.lightMode:
        if (theme.isDark) theme.toggle();
        reply = fr ? 'Mode clair activé.' : 'Light mode on.';
      case VoiceAction.sortAsc:
        tabs.go(0);
        cat.setSort(SortMode.priceAsc);
        reply = fr
            ? 'Produits triés du moins cher au plus cher.'
            : 'Products sorted from cheapest to most expensive.';
      case VoiceAction.sortDesc:
        tabs.go(0);
        cat.setSort(SortMode.priceDesc);
        reply = fr
            ? 'Produits triés du plus cher au moins cher.'
            : 'Products sorted from most expensive to cheapest.';
      case VoiceAction.sortRating:
        tabs.go(0);
        cat.setSort(SortMode.rating);
        reply = fr
            ? 'Voici les produits les mieux notés.'
            : 'Here are the best rated products.';
      case VoiceAction.showAll:
        tabs.go(0);
        _searchController.clear();
        cat.setQuery('');
        cat.setCategory(null);
        cat.setSort(SortMode.none);
        reply = fr ? 'Voici tous les produits.' : 'Here are all the products.';
      case VoiceAction.search:
        if (cmd.query.isEmpty) {
          reply = fr
              ? 'Je n’ai pas compris. Dis par exemple : cherche un café.'
              : 'I didn’t get that. Try: find a laptop.';
          break;
        }
        tabs.go(0);
        cat.setCategory(null);
        cat.setQuery(cmd.query);
        _searchController.text = cmd.query;
        voice.setWebQuery(cmd.query); // bouton "Chercher sur le web"
        final n = cat.filtered.length;
        if (n == 0) {
          reply = fr
              ? 'Je n’ai trouvé aucun produit pour « ${cmd.query} ». Tu peux chercher sur le web.'
              : 'I couldn’t find any product for “${cmd.query}”. You can search the web.';
        } else {
          reply = fr
              ? 'J’ai trouvé $n produit(s) pour « ${cmd.query} ».'
              : 'I found $n product(s) for “${cmd.query}”.';
        }
    }
    await voice.say(reply);
  }

  void _openDetail(Product p) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ProductDetailScreen(product: p)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cat = context.watch<CatalogProvider>();
    final voice = context.watch<VoiceAssistant>();
    final shown = cat.filtered;
    final isDark = context.watch<ThemeProvider>().isDark;
    final cs = Theme.of(context).colorScheme;
    final fr = context.isFr; // langue de l'app

    return Scaffold(
      body: SafeArea(
        // RefreshIndicator : tirer la liste vers le bas pour recharger
        child: RefreshIndicator(
          onRefresh: cat.load,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              // ----- En-tête -----
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 16, 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              fr ? 'Bonjour 👋' : 'Hello 👋',
                              style: TextStyle(
                                fontSize: 14,
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                            Text(
                              fr ? 'Trouve ton bonheur' : 'Find what you love',
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                      _RoundButton(
                        icon: isDark
                            ? Icons.light_mode_rounded
                            : Icons.dark_mode_rounded,
                        tooltip: isDark
                            ? (fr ? 'Mode clair' : 'Light mode')
                            : (fr ? 'Mode sombre' : 'Dark mode'),
                        onTap: () => context.read<ThemeProvider>().toggle(),
                      ),
                    ],
                  ),
                ),
              ),

              // ----- Recherche + assistant vocal -----
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  child: Row(
                    children: [
                      Expanded(
                        child: Container(
                          decoration: BoxDecoration(
                            color: AppTheme.cardColor(context),
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: AppTheme.softShadow(context),
                          ),
                          child: TextField(
                            controller: _searchController,
                            onChanged: cat.setQuery,
                            textInputAction: TextInputAction.search,
                            decoration: InputDecoration(
                              hintText: fr
                                  ? 'Rechercher un produit...'
                                  : 'Search a product...',
                              prefixIcon: const Icon(Icons.search_rounded),
                              suffixIcon: cat.query.isEmpty
                                  ? null
                                  : IconButton(
                                      tooltip: fr ? 'Effacer' : 'Clear',
                                      icon: const Icon(Icons.close_rounded),
                                      onPressed: () {
                                        _searchController.clear();
                                        cat.setQuery('');
                                      },
                                    ),
                              border: InputBorder.none,
                              contentPadding:
                                  const EdgeInsets.symmetric(vertical: 15),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      _LangToggle(
                        // FR | EN : change la langue de TOUTE l'app
                        isFrench: fr,
                        onChanged: context.read<LanguageProvider>().setLang,
                      ),
                      const SizedBox(width: 8),
                      _MicButton(
                        listening: voice.listening,
                        onTap: _onMicPressed,
                      ),
                    ],
                  ),
                ),
              ),

              // ----- Bulle de l'assistant -----
              SliverToBoxAdapter(
                child: AnimatedSize(
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.easeOut,
                  child: voice.message == null
                      ? const SizedBox(width: double.infinity)
                      : _AssistantBubble(voice: voice),
                ),
              ),

              const SliverPadding(
                padding: EdgeInsets.fromLTRB(16, 16, 16, 0),
                sliver: SliverToBoxAdapter(child: PromoBanner()),
              ),

              // ----- Catégories -----
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
                  child: Text(
                    fr ? 'Catégories' : 'Categories',
                    style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 48,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    children: [
                      _chip(cat, fr ? 'Tous' : 'All', null, Icons.apps_rounded),
                      for (final c in cat.categories)
                        _chip(cat, pretty(c, fr: fr), c, iconForCategory(c)),
                    ],
                  ),
                ),
              ),

              // ----- Bandeau hors ligne -----
              if (cat.offline)
                SliverToBoxAdapter(
                  child: Container(
                    margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                    padding: const EdgeInsets.fromLTRB(14, 6, 6, 6),
                    decoration: BoxDecoration(
                      color: Colors.orange.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.wifi_off_rounded, size: 18),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(fr
                              ? 'Hors ligne : seulement nos produits'
                              : 'Offline: our products only'),
                        ),
                        TextButton(
                          onPressed: cat.load,
                          child: Text(fr ? 'Réessayer' : 'Retry'),
                        ),
                      ],
                    ),
                  ),
                ),

              // ----- Titre + nombre + tri -----
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 18, 12, 4),
                  child: Row(
                    children: [
                      Text(
                        fr ? 'Nos produits' : 'Our products',
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(width: 8),
                      if (!cat.loading)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: cs.primaryContainer,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            '${shown.length}',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: cs.onPrimaryContainer,
                            ),
                          ),
                        ),
                      const Spacer(),
                      PopupMenuButton<SortMode>(
                        tooltip: fr ? 'Trier' : 'Sort',
                        initialValue: cat.sort,
                        onSelected: cat.setSort,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        itemBuilder: (_) => [
                          PopupMenuItem(
                            value: SortMode.none,
                            child: Text(fr ? 'Par défaut' : 'Default'),
                          ),
                          PopupMenuItem(
                            value: SortMode.priceAsc,
                            child: Text(fr ? 'Prix croissant' : 'Price: low to high'),
                          ),
                          PopupMenuItem(
                            value: SortMode.priceDesc,
                            child: Text(fr ? 'Prix décroissant' : 'Price: high to low'),
                          ),
                          PopupMenuItem(
                            value: SortMode.rating,
                            child: Text(fr ? 'Mieux notés' : 'Top rated'),
                          ),
                        ],
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: AppTheme.cardColor(context),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.tune_rounded, size: 18),
                              const SizedBox(width: 6),
                              Text(fr ? 'Trier' : 'Sort',
                                  style: const TextStyle(fontSize: 13)),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // ----- La grille (ou le chargement, ou "aucun produit") -----
              if (cat.loading)
                SliverPadding(
                  padding: const EdgeInsets.all(16),
                  sliver: SliverGrid(
                    gridDelegate: _gridDelegate,
                    delegate: SliverChildBuilderDelegate(
                      (_, _) => const SkeletonCard(),
                      childCount: 6,
                    ),
                  ),
                )
              else if (shown.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.search_off_rounded,
                            size: 72, color: Colors.grey),
                        const SizedBox(height: 8),
                        Text(
                          fr ? 'Aucun produit trouvé' : 'No products found',
                          style: const TextStyle(fontSize: 17, color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  sliver: SliverGrid(
                    gridDelegate: _gridDelegate,
                    delegate: SliverChildBuilderDelegate(
                      (context, i) {
                        final p = shown[i];
                        return ProductCard(
                          product: p,
                          index: i,
                          onTap: () => _openDetail(p),
                        );
                      },
                      childCount: shown.length,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _chip(CatalogProvider cat, String label, String? value, IconData icon) {
    final selected = cat.category == value;
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        showCheckmark: false,
        avatar: Icon(
          icon,
          size: 18,
          color: selected ? cs.onPrimary : cs.primary,
        ),
        label: Text(label),
        selected: selected,
        onSelected: (_) => cat.setCategory(value),
      ),
    );
  }
}

// Bouton rond (mode sombre)
class _RoundButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  const _RoundButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppTheme.cardColor(context),
      shape: const CircleBorder(),
      child: IconButton(tooltip: tooltip, icon: Icon(icon), onPressed: onTap),
    );
  }
}

// Choix de la langue de l'assistant : FR | EN
class _LangToggle extends StatelessWidget {
  final bool isFrench;
  final ValueChanged<String> onChanged;

  const _LangToggle({required this.isFrench, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 50,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppTheme.cardColor(context),
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppTheme.softShadow(context),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _item(context, 'FR', isFrench, () => onChanged('fr')),
          _item(context, 'EN', !isFrench, () => onChanged('en')),
        ],
      ),
    );
  }

  Widget _item(BuildContext context, String text, bool selected, VoidCallback onTap) {
    final cs = Theme.of(context).colorScheme;
    return Tooltip(
      message: text == 'FR' ? 'Français' : 'English',
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 9),
          decoration: BoxDecoration(
            color: selected ? cs.primaryContainer : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            text,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: selected ? cs.onPrimaryContainer : cs.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}

// Bouton micro : vert au repos, rouge avec un halo qui pulse pendant l'écoute
class _MicButton extends StatefulWidget {
  final bool listening;
  final VoidCallback onTap;

  const _MicButton({required this.listening, required this.onTap});

  @override
  State<_MicButton> createState() => _MicButtonState();
}

class _MicButtonState extends State<_MicButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );

  @override
  void didUpdateWidget(covariant _MicButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.listening && !_pulse.isAnimating) {
      _pulse.repeat();
    } else if (!widget.listening && _pulse.isAnimating) {
      _pulse.stop();
      _pulse.reset();
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final color = widget.listening ? Colors.redAccent : cs.primary;
    return SizedBox(
      width: 50,
      height: 50,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          if (widget.listening)
            AnimatedBuilder(
              animation: _pulse,
              builder: (context, _) => Transform.scale(
                scale: 1 + _pulse.value * 0.6,
                child: Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: color.withValues(alpha: 0.35 * (1 - _pulse.value)),
                  ),
                ),
              ),
            ),
          Tooltip(
            message: widget.listening
                ? context.tr('Arrêter', 'Stop')
                : context.tr('Assistant vocal', 'Voice assistant'),
            child: Material(
              color: color,
              shape: const CircleBorder(),
              elevation: 2,
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: widget.onTap,
                child: SizedBox(
                  width: 50,
                  height: 50,
                  child: Icon(
                    widget.listening ? Icons.stop_rounded : Icons.mic_rounded,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// La "discussion" avec l'assistant : ce que tu as dit, sa réponse,
// un bouton 🔊 pour réécouter et un bouton 🌐 pour chercher sur le web
class _AssistantBubble extends StatelessWidget {
  final VoiceAssistant voice;

  const _AssistantBubble({required this.voice});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final fr = voice.isFrench;
    final webQuery = voice.webQuery;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      padding: const EdgeInsets.fromLTRB(14, 10, 6, 12),
      decoration: BoxDecoration(
        color: cs.primaryContainer,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // En-tête : avatar, nom, boutons 🔊 et ✕
          Row(
            children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: cs.primary,
                child: Icon(
                  voice.listening
                      ? Icons.graphic_eq_rounded
                      : Icons.support_agent_rounded,
                  color: cs.onPrimary,
                  size: 18,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  fr ? 'Assistant MiniShop' : 'MiniShop assistant',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: cs.onPrimaryContainer,
                  ),
                ),
              ),
              if (!voice.listening && voice.hasReply)
                IconButton(
                  tooltip: voice.speaking
                      ? (fr ? 'Arrêter la voix' : 'Stop')
                      : (fr ? 'Écouter la réponse' : 'Listen'),
                  visualDensity: VisualDensity.compact,
                  icon: Icon(
                    voice.speaking
                        ? Icons.stop_circle_outlined
                        : Icons.volume_up_rounded,
                    color: cs.onPrimaryContainer,
                  ),
                  onPressed: voice.speaking ? voice.stopSpeaking : voice.speakAgain,
                ),
              if (!voice.listening)
                IconButton(
                  tooltip: fr ? 'Fermer' : 'Close',
                  visualDensity: VisualDensity.compact,
                  icon: Icon(Icons.close_rounded, color: cs.onPrimaryContainer),
                  onPressed: voice.dismiss,
                ),
            ],
          ),
          const SizedBox(height: 8),
          // Ce que l'utilisateur a dit (bulle à droite)
          if (!voice.listening && voice.youSaid != null)
            Align(
              alignment: Alignment.centerRight,
              child: Container(
                margin: const EdgeInsets.only(right: 8, bottom: 6, left: 40),
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: cs.primary,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  voice.youSaid!,
                  style: TextStyle(color: cs.onPrimary, fontSize: 13),
                ),
              ),
            ),
          // La réponse de l'assistant (bulle à gauche)
          Container(
            margin: const EdgeInsets.only(right: 48),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: AppTheme.cardColor(context),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              voice.message ?? '',
              style: const TextStyle(fontSize: 13),
            ),
          ),
          // Bouton 🌐 : ouvre Google dans le navigateur
          if (!voice.listening && webQuery != null)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: TextButton.icon(
                icon: const Icon(Icons.public_rounded, size: 18),
                label: Text(
                  fr
                      ? 'Chercher « $webQuery » sur le web'
                      : 'Search “$webQuery” on the web',
                ),
                style: TextButton.styleFrom(
                  foregroundColor: cs.onPrimaryContainer,
                ),
                onPressed: () => openWebSearch(webQuery),
              ),
            ),
        ],
      ),
    );
  }
}
