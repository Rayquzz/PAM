import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'features/catalog/catalog_cubit.dart';
import 'features/catalog/catalog_state.dart';
import 'models/product.dart';

class CatalogDetailPage extends StatefulWidget {
  const CatalogDetailPage({required this.product, super.key});
  final Product product;

  @override
  State<CatalogDetailPage> createState() => _CatalogDetailPageState();
}

class _CatalogDetailPageState extends State<CatalogDetailPage> {
  static const ink = Color(0xFF202124);
  static const muted = Color(0xFF7F879B);
  late String? selectedSize;
  late String? selectedColorId;
  int imageIndex = 0;
  bool showDescription = true;
  bool showReviews = true;

  Product get product => widget.product;
  List<String> get gallery => product.galleryAssets.isEmpty
      ? [product.imageAsset]
      : product.galleryAssets;

  @override
  void initState() {
    super.initState();
    selectedSize = product.sizes.contains(product.selectedSize)
        ? product.selectedSize
        : (product.sizes.isEmpty ? null : product.sizes.first);
    selectedColorId =
        product.selectedColorId ??
        (product.colors.isEmpty ? null : product.colors.first.id);
  }

  @override
  Widget build(BuildContext context) {
    final heroHeight = MediaQuery.sizeOf(context).height * .46;
    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F7),
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: SizedBox(
                height: heroHeight,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    ColoredBox(
                      color: const Color(0xFFFFFCFB),
                      child: _ProductImage(
                        source:
                            gallery[imageIndex.clamp(0, gallery.length - 1)],
                      ),
                    ),
                    Positioned(
                      top: 12,
                      left: 18,
                      child: _CircleButton(
                        icon: Icons.arrow_back_ios_new,
                        onTap: () => Navigator.of(context).pop(),
                      ),
                    ),
                    Positioned(
                      top: 12,
                      right: 18,
                      child: BlocBuilder<CatalogCubit, CatalogState>(
                        builder: (context, state) {
                          final favorite = state.favoriteIds.contains(
                            product.id,
                          );
                          return _CircleButton(
                            icon: favorite
                                ? Icons.favorite
                                : Icons.favorite_border,
                            iconColor: favorite ? const Color(0xFFEF6265) : ink,
                            onTap: () => context
                                .read<CatalogCubit>()
                                .toggleFavorite(product.id),
                          );
                        },
                      ),
                    ),
                    if (gallery.length > 1)
                      Positioned(
                        bottom: 14,
                        left: 0,
                        right: 0,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(
                            gallery.length,
                            (index) => GestureDetector(
                              onTap: () => setState(() => imageIndex = index),
                              child: Container(
                                margin: const EdgeInsets.symmetric(
                                  horizontal: 4,
                                ),
                                width: imageIndex == index ? 20 : 7,
                                height: 7,
                                decoration: BoxDecoration(
                                  color: imageIndex == index
                                      ? ink
                                      : const Color(0x66808080),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Container(
                padding: const EdgeInsets.fromLTRB(24, 25, 24, 130),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            product.name,
                            style: const TextStyle(
                              fontFamily: 'ProductSans',
                              fontWeight: FontWeight.w600,
                              fontSize: 22,
                              color: ink,
                            ),
                          ),
                        ),
                        Text(
                          product.formattedPrice,
                          style: const TextStyle(
                            fontFamily: 'ProductSans',
                            fontWeight: FontWeight.bold,
                            fontSize: 23,
                            color: ink,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        const Icon(
                          Icons.star,
                          color: Color(0xFF559184),
                          size: 20,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          product.rating > 0
                              ? product.rating.toStringAsFixed(1) +
                                    ' (' +
                                    product.ratingCount.toString() +
                                    ')'
                              : 'Produs nou',
                          style: const TextStyle(
                            fontFamily: 'ProductSans',
                            color: muted,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 22),
                    const Divider(height: 1, color: Color(0xFFE9EAF0)),
                    if (product.colors.isNotEmpty) ...[
                      const SizedBox(height: 20),
                      const Text(
                        'Culoare',
                        style: TextStyle(
                          fontFamily: 'ProductSans',
                          color: muted,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 12,
                        children: product.colors
                            .map(
                              (color) => Tooltip(
                                message: color.name,
                                child: GestureDetector(
                                  onTap: () => setState(
                                    () => selectedColorId = color.id,
                                  ),
                                  child: Container(
                                    width: 36,
                                    height: 36,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: color.color,
                                      border: Border.all(
                                        color: selectedColorId == color.id
                                            ? const Color(0xFF559184)
                                            : const Color(0xFFE0E0E0),
                                        width: selectedColorId == color.id
                                            ? 3
                                            : 1,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            )
                            .toList(),
                      ),
                    ],
                    if (product.sizes.isNotEmpty) ...[
                      const SizedBox(height: 20),
                      const Text(
                        'Mărime',
                        style: TextStyle(
                          fontFamily: 'ProductSans',
                          color: muted,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 10,
                        children: product.sizes.map((size) {
                          final unavailable = product.unavailableSizes.contains(
                            size,
                          );
                          final selected = selectedSize == size;
                          return ChoiceChip(
                            label: Text(size),
                            selected: selected,
                            onSelected: unavailable
                                ? null
                                : (_) => setState(() => selectedSize = size),
                            selectedColor: ink,
                            backgroundColor: const Color(0xFFF7F7F7),
                            disabledColor: const Color(0xFFF7F7F7),
                            labelStyle: TextStyle(
                              fontFamily: 'ProductSans',
                              color: unavailable
                                  ? const Color(0xFFCCCCCC)
                                  : selected
                                  ? Colors.white
                                  : ink,
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                    const SizedBox(height: 20),
                    const Divider(height: 1, color: Color(0xFFE9EAF0)),
                    _SectionHeading(
                      title: 'Descriere',
                      expanded: showDescription,
                      onTap: () =>
                          setState(() => showDescription = !showDescription),
                    ),
                    if (showDescription)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 20),
                        child: Text(
                          product.description.isEmpty
                              ? 'Un articol versatil, creat pentru confort și stil în fiecare zi.'
                              : product.description,
                          style: const TextStyle(
                            fontFamily: 'ProductSans',
                            height: 1.65,
                            color: Color(0xFF454545),
                            fontSize: 15,
                          ),
                        ),
                      ),
                    const Divider(height: 1, color: Color(0xFFE9EAF0)),
                    _SectionHeading(
                      title: product.reviewCount > 0
                          ? 'Recenzii (' + product.reviewCount.toString() + ')'
                          : 'Recenzii',
                      expanded: showReviews,
                      onTap: () => setState(() => showReviews = !showReviews),
                    ),
                    if (showReviews && product.ratingBreakdown.isNotEmpty)
                      _RatingBreakdown(items: product.ratingBreakdown),
                    if (showReviews && product.reviews.isNotEmpty)
                      ...product.reviews.map(
                        (review) => _ReviewTile(review: review),
                      ),
                    if (showReviews && product.reviews.isEmpty)
                      const Padding(
                        padding: EdgeInsets.only(bottom: 20),
                        child: Text(
                          'Încă nu există recenzii pentru acest produs.',
                          style: TextStyle(
                            fontFamily: 'ProductSans',
                            color: muted,
                          ),
                        ),
                      ),
                    if (showReviews && product.similarProducts.isNotEmpty)
                      _SimilarProducts(products: product.similarProducts),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
          child: SizedBox(
            height: 58,
            child: FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF333333),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    product.name +
                        (selectedSize == null
                            ? ''
                            : ' (' + selectedSize! + ')') +
                        ' adăugat în coș',
                  ),
                ),
              ),
              icon: const Icon(Icons.shopping_bag_outlined),
              label: const Text(
                'Adaugă în coș',
                style: TextStyle(
                  fontFamily: 'ProductSans',
                  fontWeight: FontWeight.bold,
                  fontSize: 17,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ProductImage extends StatelessWidget {
  const _ProductImage({required this.source});
  final String source;

  @override
  Widget build(BuildContext context) => source.startsWith('http')
      ? Image.network(source, fit: BoxFit.contain)
      : Image.asset(source, fit: BoxFit.contain);
}

class _CircleButton extends StatelessWidget {
  const _CircleButton({
    required this.icon,
    required this.onTap,
    this.iconColor = const Color(0xFF202124),
  });
  final IconData icon;
  final VoidCallback onTap;
  final Color iconColor;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white.withValues(alpha: .95),
    shape: const CircleBorder(),
    child: IconButton(
      onPressed: onTap,
      icon: Icon(icon, color: iconColor, size: 21),
    ),
  );
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({
    required this.title,
    required this.expanded,
    required this.onTap,
  });
  final String title;
  final bool expanded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 17),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontFamily: 'ProductSans',
                fontWeight: FontWeight.w600,
                fontSize: 18,
                color: Color(0xFF333333),
              ),
            ),
          ),
          Icon(
            expanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
            color: const Color(0xFF333333),
          ),
        ],
      ),
    ),
  );
}

class _ReviewTile extends StatelessWidget {
  const _ReviewTile({required this.review});
  final ProductReview review;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 18),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            if (review.avatarUrl.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(right: 10),
                child: CircleAvatar(
                  radius: 20,
                  backgroundImage: NetworkImage(review.avatarUrl),
                ),
              ),
            Expanded(
              child: Text(
                review.author,
                style: const TextStyle(
                  fontFamily: 'ProductSans',
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Text(
              review.createdAtLabel,
              style: const TextStyle(
                fontFamily: 'ProductSans',
                color: Color(0xFF7F879B),
                fontSize: 12,
              ),
            ),
          ],
        ),
        const SizedBox(height: 5),
        Row(
          children: List.generate(
            5,
            (index) => Icon(
              index < review.rating.round() ? Icons.star : Icons.star_border,
              color: const Color(0xFF559184),
              size: 16,
            ),
          ),
        ),
        const SizedBox(height: 5),
        Text(
          review.text,
          style: const TextStyle(
            fontFamily: 'ProductSans',
            color: Color(0xFF454545),
            height: 1.5,
          ),
        ),
      ],
    ),
  );
}

class _RatingBreakdown extends StatelessWidget {
  const _RatingBreakdown({required this.items});
  final List<RatingBreakdown> items;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 20),
    child: Column(
      children: items
          .map(
            (item) => Row(
              children: [
                SizedBox(width: 38, child: Text('${item.stars} ★')),
                Expanded(
                  child: LinearProgressIndicator(
                    value: item.percentage / 100,
                    minHeight: 6,
                    borderRadius: BorderRadius.circular(8),
                    color: const Color(0xFF559184),
                    backgroundColor: const Color(0xFFE9EAF0),
                  ),
                ),
                SizedBox(width: 42, child: Text('${item.percentage}%')),
              ],
            ),
          )
          .toList(),
    ),
  );
}

class _SimilarProducts extends StatelessWidget {
  const _SimilarProducts({required this.products});
  final List<Product> products;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const SizedBox(height: 8),
      const Text(
        'Produse similare',
        style: TextStyle(
          fontFamily: 'ProductSans',
          fontWeight: FontWeight.w600,
          fontSize: 18,
        ),
      ),
      const SizedBox(height: 12),
      SizedBox(
        height: 170,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: products.length,
          separatorBuilder: (_, __) => const SizedBox(width: 12),
          itemBuilder: (context, index) {
            final product = products[index];
            return SizedBox(
              width: 125,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.network(
                        product.imageAsset,
                        width: 125,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    product.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(product.formattedPrice),
                ],
              ),
            );
          },
        ),
      ),
      const SizedBox(height: 12),
    ],
  );
}
