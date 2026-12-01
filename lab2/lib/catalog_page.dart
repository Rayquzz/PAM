import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'features/catalog/catalog_cubit.dart';
import 'features/catalog/catalog_state.dart';
import 'domain/entities/catalog_data.dart';
import 'catalog_detail_page.dart';
import 'widgets/product_card.dart';

class CatalogPage extends StatelessWidget {
  const CatalogPage({super.key});
  static const ink = Color(0xFF202124);
  static const muted = Color(0xFF7F879B);

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colors.white,
    appBar: AppBar(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.white,
      elevation: 0,
      centerTitle: true,
      title: const Text(
        'GemStore',
        style: TextStyle(
          fontFamily: 'ProductSans',
          fontWeight: FontWeight.bold,
          fontSize: 24,
          color: ink,
        ),
      ),
      actions: [
        BlocBuilder<CatalogCubit, CatalogState>(
          builder: (context, state) => IconButton(
            tooltip: state.favoritesOnly ? 'Toate produsele' : 'Favorite',
            onPressed: context.read<CatalogCubit>().toggleFavoritesOnly,
            icon: Icon(
              state.favoritesOnly ? Icons.favorite : Icons.favorite_border,
              color: state.favoritesOnly ? const Color(0xFFEF6265) : ink,
            ),
          ),
        ),
        const SizedBox(width: 8),
      ],
    ),
    body: SafeArea(
      top: false,
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Descoperă colecția',
                    style: TextStyle(
                      fontFamily: 'ProductSans',
                      fontSize: 27,
                      fontWeight: FontWeight.bold,
                      color: ink,
                    ),
                  ),
                  const SizedBox(height: 16),
                  BlocBuilder<CatalogCubit, CatalogState>(
                    builder: (context, state) => state.catalogData == null
                        ? const SizedBox.shrink()
                        : _FeedSections(data: state.catalogData!),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    onChanged: context.read<CatalogCubit>().search,
                    decoration: InputDecoration(
                      hintText: 'Caută produse',
                      prefixIcon: const Icon(Icons.search, color: muted),
                      filled: true,
                      fillColor: const Color(0xFFF7F7F7),
                      contentPadding: const EdgeInsets.symmetric(vertical: 14),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 13),
                  BlocBuilder<CatalogCubit, CatalogState>(
                    builder: (context, state) => SizedBox(
                      height: 42,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: state.categories.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 8),
                        itemBuilder: (context, index) {
                          final category = state.categories[index];
                          final selected = state.selectedCategory == category;
                          return ChoiceChip(
                            label: Text(category),
                            selected: selected,
                            onSelected: (_) => context
                                .read<CatalogCubit>()
                                .selectCategory(category),
                            selectedColor: ink,
                            backgroundColor: const Color(0xFFF7F7F7),
                            side: BorderSide.none,
                            labelStyle: TextStyle(
                              fontFamily: 'ProductSans',
                              color: selected ? Colors.white : ink,
                              fontWeight: FontWeight.w600,
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  BlocBuilder<CatalogCubit, CatalogState>(
                    builder: (context, state) => Row(
                      children: [
                        Text(
                          state.favoritesOnly ? 'Favorite' : 'Produse',
                          style: const TextStyle(
                            fontFamily: 'ProductSans',
                            color: muted,
                            fontSize: 15,
                          ),
                        ),
                        const Spacer(),
                        DropdownButtonHideUnderline(
                          child: DropdownButton<ProductSort>(
                            value: state.sort,
                            borderRadius: BorderRadius.circular(12),
                            icon: const Icon(
                              Icons.keyboard_arrow_down,
                              size: 20,
                            ),
                            style: const TextStyle(
                              fontFamily: 'ProductSans',
                              color: ink,
                              fontSize: 14,
                            ),
                            onChanged: (value) {
                              if (value != null)
                                context.read<CatalogCubit>().selectSort(value);
                            },
                            items: const [
                              DropdownMenuItem(
                                value: ProductSort.recommended,
                                child: Text('Recomandate'),
                              ),
                              DropdownMenuItem(
                                value: ProductSort.priceLowToHigh,
                                child: Text('Preț crescător'),
                              ),
                              DropdownMenuItem(
                                value: ProductSort.priceHighToLow,
                                child: Text('Preț descrescător'),
                              ),
                              DropdownMenuItem(
                                value: ProductSort.name,
                                child: Text('Denumire'),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: BlocBuilder<CatalogCubit, CatalogState>(
              builder: (context, state) => _CatalogContent(state: state),
            ),
          ),
        ],
      ),
    ),
  );
}

class _CatalogContent extends StatelessWidget {
  const _CatalogContent({required this.state});
  final CatalogState state;

  @override
  Widget build(BuildContext context) {
    switch (state.status) {
      case CatalogStatus.loading:
        return const Center(
          child: CircularProgressIndicator(color: Color(0xFF559184)),
        );
      case CatalogStatus.error:
        return _MessageState(
          icon: Icons.cloud_off_outlined,
          title: 'A apărut o problemă',
          subtitle: state.errorMessage ?? 'Datele nu au putut fi încărcate.',
          action: FilledButton(
            onPressed: context.read<CatalogCubit>().load,
            child: const Text('Încearcă din nou'),
          ),
        );
      case CatalogStatus.empty:
        return _MessageState(
          icon: Icons.search_off,
          title: state.favoritesOnly
              ? 'Nu ai produse favorite'
              : 'Niciun produs găsit',
          subtitle: 'Încearcă altă căutare sau schimbă filtrele.',
          action: state.favoritesOnly
              ? TextButton(
                  onPressed: context.read<CatalogCubit>().toggleFavoritesOnly,
                  child: const Text('Vezi toate produsele'),
                )
              : null,
        );
      case CatalogStatus.success:
        return GridView.builder(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 16,
            mainAxisSpacing: 18,
            childAspectRatio: .59,
          ),
          itemCount: state.visibleProducts.length,
          itemBuilder: (context, index) {
            final product = state.visibleProducts[index];
            return ProductCard(
              product: product,
              isFavorite: state.favoriteIds.contains(product.id),
              onFavoriteTap: () =>
                  context.read<CatalogCubit>().toggleFavorite(product.id),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => BlocProvider.value(
                    value: context.read<CatalogCubit>(),
                    child: CatalogDetailPage(product: product),
                  ),
                ),
              ),
            );
          },
        );
    }
  }
}

class _MessageState extends StatelessWidget {
  const _MessageState({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.action,
  });
  final IconData icon;
  final String title, subtitle;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 52, color: const Color(0xFF7F879B)),
          const SizedBox(height: 14),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'ProductSans',
              fontWeight: FontWeight.bold,
              fontSize: 20,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'ProductSans',
              color: Color(0xFF7F879B),
            ),
          ),
          if (action != null) ...[const SizedBox(height: 14), action!],
        ],
      ),
    ),
  );
}

class _FeedSections extends StatelessWidget {
  const _FeedSections({required this.data});
  final CatalogData data;

  @override
  Widget build(BuildContext context) {
    final promos = <CatalogPromo>[
      data.heroBanner,
      data.newCollection,
      ...data.topCollections,
      ...data.categoryPromos,
    ].where((promo) => promo.imageUrl.isNotEmpty).toList();
    return SizedBox(
      height: 170,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: promos.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (_, index) => SizedBox(
          width: 280,
          child: _PromoCard(promo: promos[index], height: 170),
        ),
      ),
    );
  }
}

class _PromoCard extends StatelessWidget {
  const _PromoCard({required this.promo, required this.height});
  final CatalogPromo promo;
  final double height;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(16),
    child: SizedBox(
      height: height,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.network(
            promo.imageUrl,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) =>
                const ColoredBox(color: Color(0xFFEFEFEF)),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.transparent,
                  Colors.black.withValues(alpha: .65),
                ],
              ),
            ),
          ),
          Positioned(
            left: 16,
            right: 16,
            bottom: 12,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (promo.label.isNotEmpty)
                  Text(
                    promo.label,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontFamily: 'ProductSans',
                      fontSize: 12,
                    ),
                  ),
                Text(
                  promo.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontFamily: 'ProductSans',
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
