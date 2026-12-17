import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/product.dart';
import '../providers/cart_provider.dart';
import '../providers/catalog_provider.dart';
import '../providers/favorites_provider.dart';
import '../providers/tab_provider.dart';
import '../providers/theme_provider.dart';
import '../providers/voice_provider.dart';
import '../theme/app_theme.dart';
import '../utils/ui_helpers.dart';
import '../utils/voice_commands.dart';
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
    String reply = '';
    switch (cmd.action) {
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
        final n = cat.filtered.length;
        if (n == 0) {
          reply = fr
              ? 'Je n’ai trouvé aucun produit pour « ${cmd.query} ».'
              : 'I couldn’t find any product for “${cmd.query}”.';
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
                              'Bonjour 👋',
                              style: TextStyle(
                                fontSize: 14,
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                            const Text(
                              'Trouve ton bonheur',
                              style: TextStyle(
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
                        tooltip: isDark ? 'Mode clair' : 'Mode sombre',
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
                              hintText: 'Rechercher un produit...',
                              prefixIcon: const Icon(Icons.search_rounded),
                              suffixIcon: cat.query.isEmpty
                                  ? null
                                  : IconButton(
                                      tooltip: 'Effacer',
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
                        isFrench: voice.isFrench,
                        onChanged: voice.setLang,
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
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(20, 20, 20, 8),
                  child: Text(
                    'Catégories',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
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
                      _chip(cat, 'Tous', null, Icons.apps_rounded),
                      for (final c in cat.categories)
                        _chip(cat, pretty(c), c, iconForCategory(c)),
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
                        const Expanded(
                          child: Text('Hors ligne : seulement nos produits'),
                        ),
                        TextButton(
                          onPressed: cat.load,
                          child: const Text('Réessayer'),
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
                      const Text(
                        'Nos produits',
                        style: TextStyle(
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
                        tooltip: 'Trier',
                        initialValue: cat.sort,
                        onSelected: cat.setSort,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        itemBuilder: (_) => const [
                          PopupMenuItem(
                            value: SortMode.none,
                            child: Text('Par défaut'),
                          ),
                          PopupMenuItem(
                            value: SortMode.priceAsc,
                            child: Text('Prix croissant'),
                          ),
                          PopupMenuItem(
                            value: SortMode.priceDesc,
                            child: Text('Prix décroissant'),
                          ),
                          PopupMenuItem(
                            value: SortMode.rating,
                            child: Text('Mieux notés'),
                          ),
                        ],
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: AppTheme.cardColor(context),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.tune_rounded, size: 18),
                              SizedBox(width: 6),
                              Text('Trier', style: TextStyle(fontSize: 13)),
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
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: Padding(
                    padding: EdgeInsets.all(32),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.search_off_rounded,
                            size: 72, color: Colors.grey),
                        SizedBox(height: 8),
                        Text(
                          'Aucun produit trouvé',
                          style: TextStyle(fontSize: 17, color: Colors.grey),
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
      message: text == 'FR' ? 'Assistant en français' : 'Assistant in English',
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
            message: widget.listening ? 'Arrêter' : 'Assistant vocal',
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

// Bulle qui affiche ce que l'assistant entend et répond
class _AssistantBubble extends StatelessWidget {
  final VoiceAssistant voice;

  const _AssistantBubble({required this.voice});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      padding: const EdgeInsets.fromLTRB(14, 12, 6, 12),
      decoration: BoxDecoration(
        color: cs.primaryContainer,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: cs.primary,
            child: Icon(
              voice.listening
                  ? Icons.graphic_eq_rounded
                  : Icons.support_agent_rounded,
              color: cs.onPrimary,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  voice.isFrench ? 'Assistant MiniShop' : 'MiniShop assistant',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: cs.onPrimaryContainer,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  voice.message ?? '',
                  style: TextStyle(color: cs.onPrimaryContainer),
                ),
              ],
            ),
          ),
          if (!voice.listening)
            IconButton(
              tooltip: 'Fermer',
              visualDensity: VisualDensity.compact,
              icon: Icon(Icons.close_rounded, color: cs.onPrimaryContainer),
              onPressed: voice.dismiss,
            ),
        ],
      ),
    );
  }
}
