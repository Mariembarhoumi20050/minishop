import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/catalog_provider.dart';
import '../providers/theme_provider.dart';
import '../utils/ui_helpers.dart';
import '../widgets/product_card.dart';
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

  // Grille : chaque case fait au plus 240 px de large.
  // 2 colonnes sur téléphone, plus sur un grand écran.
  static const _gridDelegate = SliverGridDelegateWithMaxCrossAxisExtent(
    maxCrossAxisExtent: 240,
    childAspectRatio: 0.6,
    crossAxisSpacing: 12,
    mainAxisSpacing: 12,
  );

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cat = context.watch<CatalogProvider>();
    final shown = cat.filtered;
    final isDark = context.watch<ThemeProvider>().isDark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('MiniShop'),
        actions: [
          IconButton(
            tooltip: isDark ? 'Mode clair' : 'Mode sombre',
            icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
            onPressed: () => context.read<ThemeProvider>().toggle(),
          ),
        ],
      ),
      // RefreshIndicator : tirer la liste vers le bas pour recharger
      body: RefreshIndicator(
        onRefresh: cat.load,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            const SliverPadding(
              padding: EdgeInsets.fromLTRB(16, 8, 16, 0),
              sliver: SliverToBoxAdapter(child: PromoBanner()),
            ),

            // ----- Recherche -----
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                child: SearchBar(
                  controller: _searchController,
                  hintText: 'Rechercher un produit...',
                  leading: const Icon(Icons.search),
                  elevation: const WidgetStatePropertyAll(1),
                  onChanged: cat.setQuery,
                  trailing: [
                    if (cat.query.isNotEmpty)
                      IconButton(
                        tooltip: 'Effacer',
                        icon: const Icon(Icons.close),
                        onPressed: () {
                          _searchController.clear();
                          cat.setQuery('');
                        },
                      ),
                  ],
                ),
              ),
            ),

            // ----- Filtres par catégorie -----
            SliverToBoxAdapter(
              child: SizedBox(
                height: 52,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  children: [
                    _chip(cat, 'Tous', null),
                    for (final c in cat.categories) _chip(cat, pretty(c), c),
                  ],
                ),
              ),
            ),

            // ----- Bandeau hors ligne -----
            if (cat.offline)
              SliverToBoxAdapter(
                child: Container(
                  margin: const EdgeInsets.fromLTRB(16, 4, 16, 4),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.orange.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.wifi_off, size: 18),
                      const SizedBox(width: 8),
                      const Expanded(
                        child: Text('Hors ligne : seulement nos produits locaux'),
                      ),
                      TextButton(
                        onPressed: cat.load,
                        child: const Text('Réessayer'),
                      ),
                    ],
                  ),
                ),
              ),

            // ----- Nombre de produits + tri -----
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 8, 0),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        cat.loading
                            ? 'Chargement...'
                            : '${shown.length} produit(s)',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                    PopupMenuButton<SortMode>(
                      tooltip: 'Trier',
                      icon: const Icon(Icons.sort),
                      initialValue: cat.sort,
                      onSelected: cat.setSort,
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
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.search_off, size: 72, color: Colors.grey),
                      SizedBox(height: 8),
                      Text(
                        'Aucun produit trouvé',
                        style: TextStyle(fontSize: 18, color: Colors.grey),
                      ),
                    ],
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.all(16),
                sliver: SliverGrid(
                  gridDelegate: _gridDelegate,
                  delegate: SliverChildBuilderDelegate(
                    (context, i) {
                      final p = shown[i];
                      return ProductCard(
                        product: p,
                        index: i,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ProductDetailScreen(product: p),
                          ),
                        ),
                      );
                    },
                    childCount: shown.length,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _chip(CatalogProvider cat, String label, String? value) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: cat.category == value,
        onSelected: (_) => cat.setCategory(value),
      ),
    );
  }
}
