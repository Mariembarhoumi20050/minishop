import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/catalog_provider.dart';
import '../providers/theme_provider.dart';
import '../utils/ui_helpers.dart';
import '../widgets/product_tile.dart';
import '../widgets/skeleton_tile.dart';
import 'product_detail_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static const _gridDelegate = SliverGridDelegateWithMaxCrossAxisExtent(
    maxCrossAxisExtent: 240,
    childAspectRatio: 0.62,
    crossAxisSpacing: 12,
    mainAxisSpacing: 12,
  );

  @override
  Widget build(BuildContext context) {
    final cat = context.watch<CatalogProvider>();
    final shown = cat.filtered;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: cat.load,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverAppBar(
              pinned: true,
              expandedHeight: 130,
              backgroundColor: const Color(0xFF00695C),
              foregroundColor: Colors.white,
              actions: [
                IconButton(
                  tooltip: 'Changer de thème',
                  icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
                  onPressed: () => context.read<ThemeProvider>().toggle(),
                ),
              ],
              flexibleSpace: FlexibleSpaceBar(
                titlePadding:
                    const EdgeInsetsDirectional.only(start: 16, bottom: 14),
                title: const Text(
                  'MiniShop',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                background: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFF00695C), Color(0xFF26A69A)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: Stack(
                    children: [
                      Positioned(
                        right: -30,
                        top: -30,
                        child: CircleAvatar(
                          radius: 80,
                          backgroundColor: Colors.white.withValues(alpha: 0.08),
                        ),
                      ),
                      Positioned(
                        right: 60,
                        bottom: -40,
                        child: CircleAvatar(
                          radius: 50,
                          backgroundColor: Colors.white.withValues(alpha: 0.08),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: SearchBar(
                  hintText: 'Rechercher un produit...',
                  leading: const Icon(Icons.search),
                  elevation: const WidgetStatePropertyAll(1),
                  onChanged: cat.setQuery,
                ),
              ),
            ),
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
                        child: Text('Hors ligne : catalogue local affiché'),
                      ),
                      TextButton(
                        onPressed: cat.load,
                        child: const Text('Réessayer'),
                      ),
                    ],
                  ),
                ),
              ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 8, 4),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        cat.loading ? 'Chargement...' : '${shown.length} produits',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                    PopupMenuButton<SortMode>(
                      tooltip: 'Trier',
                      icon: const Icon(Icons.sort),
                      onSelected: cat.setSort,
                      itemBuilder: (_) => const [
                        PopupMenuItem(
                            value: SortMode.none, child: Text('Par défaut')),
                        PopupMenuItem(
                            value: SortMode.priceAsc,
                            child: Text('Prix croissant')),
                        PopupMenuItem(
                            value: SortMode.priceDesc,
                            child: Text('Prix décroissant')),
                        PopupMenuItem(
                            value: SortMode.rating,
                            child: Text('Mieux notés')),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            if (cat.loading)
              SliverPadding(
                padding: const EdgeInsets.all(16),
                sliver: SliverGrid(
                  gridDelegate: _gridDelegate,
                  delegate: SliverChildBuilderDelegate(
                    (_, __) => const SkeletonTile(),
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
                      Text('Aucun produit trouvé',
                          style: TextStyle(fontSize: 18, color: Colors.grey)),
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
                      return ProductTile(
                        product: p,
                        index: i,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ProductDetailScreen(product: p),
                            ),
                          );
                        },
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
